import SwiftUI
import UIKit

// UIKit lifecycle so the status bar can switch between light (photo and dark bar) and dark (white screens).
@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Sauce.register()
        Haptics.warm()
        return true
    }

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    var floatWindow: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = ShakeWindow(windowScene: windowScene)
        let host = StatusBarHost(rootView: AnyView(RootView().font(.sauce(size: 17)).sauceLines()))
        StatusBarHost.current = host
        window.rootViewController = host
        window.tintColor = UIColor(Theme.brand)
        window.makeKeyAndVisible()
        self.window = window

        // The iteration switcher floats in its own window above everything, sheets included (below the keyboard).
        let float = FloatWindow(windowScene: windowScene)
        float.windowLevel = .normal + 10
        let floatVC = FloatController()
        FloatController.current = floatVC
        float.rootViewController = floatVC
        float.pill = floatVC.pill
        float.isHidden = false
        floatWindow = float

    }
}

final class StatusBarHost: UIHostingController<AnyView> {
    static weak var current: StatusBarHost?

    var lightContent = true {
        didSet {
            guard oldValue != lightContent else { return }
            UIView.animate(withDuration: 0.25) {
                self.setNeedsStatusBarAppearanceUpdate()
                FloatController.current?.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { lightContent ? .lightContent : .darkContent }
    // Keep the status bar colour here, not in the navigation stack inside, so white text shows over photos and the red header.
    override var childForStatusBarStyle: UIViewController? { nil }
}

// MARK: - Navigation

enum Route: Hashable {
    case enquire
    case stay(edit: Bool)
    case passport(edit: Bool)
    case studies(edit: Bool)
    case emergency(edit: Bool)
    case guarantor(edit: Bool)
    case review
    case booked
}

@Observable
final class Nav {
    var path: [Route] = []
    var session = UUID()

    // Steps 1–5 run inside one sheet over the property page (District-style), not as pushed screens.
    var sheetStep: Int? = nil
    var sheetForward = true
    var continueTick = 0
    var sheetLoading = false
    /// Set when a row on Check and pay opens a step: that step's button reads Save and goes back to Check and pay.
    var editingFromReview = false

    static let sheetSpring = Animation.spring(response: 0.46, dampingFraction: 0.9)

    /// v19 runs the whole bookform (room sheet to Booked) in one flow over the property page.
    var isV19: Bool { Look.shared.direction.isSheet }
    /// v19: the step page shown under the room sheet (the last one they were on), and the furthest step reached.
    var v19Base = 2
    var v19Reached = 1
    /// Steps they've finished with Continue. They stay green when the bookform is closed and opened again.
    var v19Done: Set<Int> = []
    @ObservationIgnored weak var booking: Booking?
    /// Saved, and still complete. Clearing a field afterwards takes the green away again.
    var done: Set<Int> {
        guard let booking else { return v19Done }
        return v19Done.filter {
            // "My emergency contact" as guarantor is only as complete as that contact is. It follows what was saved there,
            // not every letter while they type, or it would blink.
            if $0 == 5 && booking.guarantorChoice == 0 {
                // One long page: they have made their choice. The contact itself is asked for in its own section.
                if Look.shared.direction == .folds { return booking.guarantorPicked }
                return tried.contains(4) ? LiveRules.misses(4, booking).isEmpty : v19Done.contains(4)
            }
            return LiveRules.misses($0, booking).isEmpty
        }
    }
    /// One long page: a finished section is about to close by itself, and it leads on to the next one.
    @ObservationIgnored var closing = false
    @ObservationIgnored var led = false
    func finishSection(_ step: Int) {
        led = true
        guard sheetStep != step else { push(.review); return }
        // They filled it in without it being the one they were on.
        adopt(step)
        DispatchQueue.main.async { DispatchQueue.main.async { [weak self] in self?.push(.review) } }
    }
    /// Steps where Save found something missing. They show what it is until it is right, as today's form does.
    var tried: Set<Int> = []
    /// Nothing missing on this step? Otherwise every field that is wrong says so and the page goes to the first of them.
    func check(_ step: Int, guide: FormGuide?) -> Bool {
        guard let booking, let first = LiveRules.misses(step, booking).first else { tried.remove(step); return true }
        tried.insert(step)
        guide?.wrong(at: first.key)
        Haptics.error()
        return false
    }
    /// The first form that still needs something, if any.
    var unfinished: Int? { (2...5).first { !done.contains($0) } }
    /// One long page: always on down the page first. What they left open further up comes after the last section.
    func unfinished(after step: Int) -> Int? { ((2...5).filter { $0 > step } + (2...5).filter { $0 < step }).first { !done.contains($0) } }

    func push(_ route: Route) {
        if let saved { saved(); return }
        if isV19, let now = sheetStep, path.isEmpty {
            v19Done.insert(now)
            if now == 5 { booking?.guarantorPicked = true }
            // One page: on to the next section that isn't done yet, wherever they jumped in. With none left, all of it folds.
            if Look.shared.direction == .folds {
                editingFromReview = false
                goSheet(unfinished(after: now) ?? V19.check)
                return
            }
            // Save from a Change on Check and pay goes back to Check and pay; Guarantor's Continue goes to Check your details.
            if editingFromReview || route == .review {
                // They can jump ahead with the steps on top, so whatever they skipped comes before Check your details.
                goSheet(Prototype.requireFields && Look.shared.direction.isFinal ? unfinished ?? 6 : 6)
                // Cleared only once the step has changed, or Save would flash as Continue on its way out.
                DispatchQueue.main.async { [weak self] in self?.editingFromReview = false }
                return
            }
            if let step = route.sheetStep { goSheet(step); return }
        }
        // While the sheet is open over the property page, the next step changes inside it.
        if sheetStep != nil, path.isEmpty, let step = route.sheetStep {
            if editingFromReview {
                editingFromReview = false
                path.append(.review)
                return
            }
            goSheet(step)
            return
        }
        path.append(route)
    }
    /// True when the lead form already took name, email, mobile and reach-you: the bookform starts at step 2
    /// and step 1 stays reachable from the "You" pill and from Check and pay, never asked again.
    var detailsCarried = false
    /// v19: the lead form opens as a sheet over the property page instead of a pushed page.
    var enquirySheet = false
    /// A finished part they are changing, in a sheet over the page they are on (V19Edit.swift).
    var editing: EditDraft?
    /// Just saved there: its row shows a tick for a moment. 0 is their own details.
    var fresh: Int?
    /// Only on the copy the sheet works on: what Save does once nothing is missing.
    @ObservationIgnored var saved: (() -> Void)?
    func enquire(_ direction: Direction) {
        if direction.isSheet { enquirySheet = true } else { push(.enquire) }
    }
    var firstStep: Int { detailsCarried ? 2 : 1 }
    /// True while the bookform opens behind the enquiry sheet: the room step is simply there, nothing slides in.
    var opensInPlace = false
    /// The enquiry pop-up becoming the room page. First the page waits, built but unseen, while the button says
    /// "Enquiry sent"; then the pop-up grows into it.
    enum Growth { case off, waiting, grown }
    var growth = Growth.off
    /// How far the pop-up's top edge has to go to reach the top of the screen.
    var growFrom: CGFloat = 300
    static let sentHold = 0.55
    func growIntoBookform() {
        growth = .waiting
        openSheet(at: 1, inPlace: true)
        // Counted from when the page is ready, so a slower phone never cuts "Enquiry sent" short.
        DispatchQueue.main.async { DispatchQueue.main.asyncAfter(deadline: .now() + Self.sentHold) { [weak self] in
            self?.growth = .grown
            // The clock turns dark once the white has come up behind it.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { StatusBarHost.current?.lightContent = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                // The page covers everything now, so the pop-up behind it goes without a move.
                var still = Transaction()
                still.disablesAnimations = true
                withTransaction(still) {
                    self?.enquirySheet = false
                    self?.growth = .off
                }
            }
        } }
    }
    /// Testing: opens the card sheet as soon as Check your details is up.
    var opensCard = false
    func openSheet(at step: Int = 1, inPlace: Bool = false) {
        opensInPlace = inPlace
        sheetForward = true
        v19Base = min(max(step, 2), 7)
        v19Reached = step
        if step > 2 { v19Done.formUnion(2..<step) }
        if step > 5 { booking?.guarantorPicked = true }
        withAnimation(inPlace ? .easeInOut(duration: 0.24) : .spring(response: 0.52, dampingFraction: 0.88)) { sheetStep = step }
        if inPlace { DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.opensInPlace = false } }
    }
    /// Back from the first step closes the bookform; otherwise one step back.
    func back(from step: Int) {
        if isV19 {
            // Back from the first step brings the room sheet back; from the room sheet it closes the bookform.
            // On the one-page bookform, back from the page brings the room sheet back.
            if step <= 1 { closeSheet() } else if Look.shared.direction == .onePage { goSheet(1) } else { goSheet(step - 1) }
            return
        }
        if step <= firstStep { closeSheet() } else { goSheet(step - 1) }
    }
    func closeSheet() {
        editingFromReview = false
        editing = nil
        withAnimation(.spring(response: 0.42, dampingFraction: 0.92)) { sheetStep = nil }
    }
    func goSheet(_ step: Int) {
        guard step != sheetStep else { return }
        if isV19 { goV19(step); return }
        sheetForward = step > (sheetStep ?? 0)
        if sheetForward { Haptics.soft() } else { Haptics.tap() }
        // Like District: a short skeleton covers the swap while the sheet springs to the next step's height.
        sheetLoading = true
        withAnimation(Self.sheetSpring) { sheetStep = step }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.42) { [weak self] in
            withAnimation(.easeOut(duration: 0.24)) { self?.sheetLoading = false }
        }
    }
    /// v19: no skeleton. The direction is set one frame before the step changes, so the old step slides out the right way.
    func goV19(_ step: Int) {
        let forward = step > (sheetStep ?? 0)
        sheetForward = forward
        if (2...7).contains(step) { v19Base = step }
        v19Reached = max(v19Reached, step)
        if step <= 7 { if forward { Haptics.soft() } else { Haptics.tap() } }
        DispatchQueue.main.async { [weak self] in
            withAnimation(V19.spring) { self?.sheetStep = step }
        }
    }

    /// One long page: they scrolled to another open section and go on from there. It becomes the one they are on, and nothing moves.
    @ObservationIgnored var adopted: Int?
    func adopt(_ step: Int) {
        guard step != sheetStep else { return }
        adopted = step
        v19Base = step
        v19Reached = max(v19Reached, step)
        sheetStep = step
    }

    /// From Check and pay: go back to that step in the booking pages, then Save returns to Check and pay.
    func editFromReview(_ step: Int) {
        editingFromReview = true
        if isV19 { goSheet(step); return }
        path = []
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in self?.goSheet(step) }
    }
    func restart() {
        path = []
        sheetStep = nil
        editingFromReview = false
        editing = nil
        fresh = nil
        v19Done = []
        tried = []
        session = UUID()
    }
}

extension Route {
    var sheetStep: Int? {
        switch self {
        case .stay: 1
        case .passport: 2
        case .studies: 3
        case .emergency: 4
        case .guarantor: 5
        default: nil
        }
    }
}

struct RootView: View {
    @State var nav = Nav()
    @State var booking = Booking()
    @State var toast = ToastCenter()
    @State var look = Look.shared

    var body: some View {
        NavigationStack(path: $nav.path) {
            PropertyView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .enquire: LeadFormRouter()
                    case .stay(let edit): StayView(edit: edit)
                    case .passport(let edit): PassportView(edit: edit)
                    case .studies(let edit): StudiesView(edit: edit)
                    case .emergency(let edit): EmergencyView(edit: edit)
                    case .guarantor(let edit): GuarantorView(edit: edit)
                    case .review: ReviewView()
                    case .booked: BookedView()
                    }
                }
        }
        .id(nav.session)
        .onAppear { nav.booking = booking }
        .environment(nav)
        .environment(booking)
        .environment(toast)
        .environment(look)
        .tint(Theme.brand)
        .overlay(alignment: .bottom) { ToastView().environment(toast) }

        .onChange(of: nav.path) { _, _ in updateStatusBar() }
        .onChange(of: look.direction) { old, new in
            if !nav.path.isEmpty { updateStatusBar() }
            if new.isSheet, !old.isSheet, nav.path.last == .enquire {
                nav.path.removeLast()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { nav.enquirySheet = true }
            } else if old.isSheet, !new.isSheet, nav.enquirySheet {
                nav.enquirySheet = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { nav.push(.enquire) }
            }
        }
        // Shake anywhere to switch direction
        .onReceive(NotificationCenter.default.publisher(for: .deviceShook)) { _ in look.picking = true }
        .sheet(isPresented: $look.picking) { DirectionPicker().environment(look) }
        .onChange(of: nav.session) { _, _ in booking = Booking(); nav.booking = booking }
    }
}

extension RootView {
    /// White status bar text over the blue directions and photos, dark over white pages.
    func updateStatusBar() {
        let blue = look.direction.onBlue
        let light: Bool
        switch nav.path.last {
        case .booked?: light = false
        case .review?, .enquire?: light = blue
        default: light = nav.sheetStep != nil ? blue : true
        }
        StatusBarHost.current?.lightContent = light
    }
}

// Keep the native swipe-back gesture working with our custom top bars.
enum SwipeBack {
    static var blocked = false
}

extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1 && !SwipeBack.blocked
    }
}
