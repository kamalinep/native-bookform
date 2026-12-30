import SwiftUI
import UIKit

// MARK: - Visual directions to explore (Figma v14, v15, v17, v19)
//
// One switch picks how the lead form and the bookform look. The fields, steps and
// interactions stay the same in every direction; only the visuals change.
// Switch it from the floating switcher that sits over every screen, or shake the phone anywhere.

enum Direction: String, CaseIterable, Identifiable {
    case pinned = "v14"
    case clipboard = "v15"
    case stayCard = "v17"
    /// The lead form as a clean white sheet over the property page; the bookform one step per page.
    case sheet = "v19"
    /// One step per page like `sheet`, with the fields joined in shared cards (Airbnb style) and the room on its own page.
    case joined = "joined"
    /// The same sheet and bookform, but every bookform step sits on one long scrolling page.
    case onePage = "onepage"
    /// The final design on one page: each finished section folds into a row and the next one opens.
    case folds = "folds"

    var id: String { rawValue }

    /// What the switcher offers: only the two final versions. The rest are retired.
    static let allCases: [Direction] = [.joined, .folds]

    var name: String {
        switch self {
        case .pinned: "Pinned cards"
        case .clipboard: "Clipboard"
        case .stayCard: "Stay card"
        case .sheet: "Clean sheet · steps"
        case .joined: "Step by step"
        case .onePage: "Clean sheet · long page"
        case .folds: "One long page"
        }
    }

    var blurb: String {
        switch self {
        case .pinned: "Blueprint blue. One card per step with a progress badge."
        case .clipboard: "Blueprint blue. The form sits on a clipboard."
        case .stayCard: "Clean white. Your stay in a card with Amber Guarantee."
        case .sheet: "Enquiry in a white sheet, then the bookform one step per page."
        case .joined: "One step per page. The pills on top jump between steps."
        case .onePage: "Enquiry in a white sheet, then the whole bookform on one long page."
        case .folds: "One page. A finished section closes into a line and the next one moves to the top."
        }
    }

    /// The name on the small floating switcher, where a long one would cover the design.
    var short: String {
        switch self {
        case .joined: "Step by step"
        case .folds: "One long page"
        default: name
        }
    }

    /// The final design, step by step or on one page. Both share everything but how the forms are laid out.
    var isFinal: Bool { self == .joined || self == .folds }

    /// The clean-sheet iterations share the enquiry sheet, header, footer and Booked screen.
    var isSheet: Bool { self == .sheet || isFinal || self == .onePage }

    /// Fields share one card split by hairlines, the room is picked on a full page, and the header leads with the room.
    var groupsFields: Bool { isFinal || self == .onePage }

    /// The three blueprint directions draw on blue, so the status bar text is white.
    var onBlue: Bool { self == .pinned || self == .clipboard }
}

@Observable
final class Look {
    /// One shared instance: the app and the floating switcher's own window both read it.
    static let shared = Look()

    var direction: Direction {
        didSet { UserDefaults.standard.set(direction.rawValue, forKey: "lookDirection") }
    }
    var picking = false

    init() {
        let args = ProcessInfo.processInfo.arguments
        // Screenshot shortcut: -direction v15
        if let i = args.firstIndex(of: "-direction"), i + 1 < args.count, let d = Direction(rawValue: args[i + 1]) {
            direction = d
        } else {
            direction = Direction(rawValue: UserDefaults.standard.string(forKey: "lookDirection") ?? "") ?? .joined
            // A phone last left on a retired version opens on the grouped steps.
            if !Direction.allCases.contains(direction) { direction = .joined }
            // The first time this build opens, it opens on the final design.
            if !UserDefaults.standard.bool(forKey: "shownFinalSteps") {
                UserDefaults.standard.set(true, forKey: "shownFinalSteps")
                direction = .joined
                UserDefaults.standard.set(Direction.joined.rawValue, forKey: "lookDirection")
            }
        }
    }
}

// MARK: - Shake to switch

extension Notification.Name {
    static let deviceShook = Notification.Name("deviceShook")
}

/// The app's window: a shake anywhere opens the direction picker.
final class ShakeWindow: UIWindow {
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake { NotificationCenter.default.post(name: .deviceShook, object: nil) }
        super.motionEnded(motion, with: event)
    }
}

// MARK: - Picker

struct DirectionPicker: View {
    @Environment(Look.self) var look
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Explore a direction").font(.sauce(size: 20, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                Text("Same fields and steps, different look. Shake your phone to open this anywhere.")
                    .font(.sauce(size: 14)).foregroundStyle(Theme.v10Grey)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 8) {
                ForEach(Direction.allCases) { d in
                    let on = look.direction == d
                    Button {
                        Haptics.tap()
                        withAnimation(.snappy) { look.direction = d }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { dismiss() }
                    } label: {
                        HStack(spacing: 12) {
                            swatch(d)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.name).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                                Text(d.blurb).font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
                                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 8)
                            V10Radio(on: on)
                        }
                        .padding(12)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(on ? Theme.v10Ink : Theme.v10Tile, lineWidth: on ? 2 : 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .presentationDetents([.height(320)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
    }

    func swatch(_ d: Direction) -> some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(d.onBlue ? LeadTheme.blue : d.isSheet ? Color(hex: 0xD9DCE1) : Color(hex: 0xFBF1E4))
            .frame(width: 40, height: 48)
            .overlay {
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Color.white)
                    .frame(width: d.isSheet ? 36 : 26, height: d.isSheet ? 34 : 30)
                    .offset(y: d.isSheet ? 8 : 3)
            }
    }
}

/// A quiet pill for the property page's top bar: shows the direction, tap to switch.
struct DirectionPill: View {
    @Environment(Look.self) var look

    var body: some View {
        Button { Haptics.tap(); look.picking = true } label: {
            HStack(spacing: 6) {
                Image(systemName: "paintpalette").font(.system(size: 12, weight: .semibold))
                Text(look.direction.short).font(.sauce(size: 13, weight: .semibold))
                Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(PDP.text)
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(Color.white, in: Capsule())
            .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Floating switcher
//
// A small native control in its own see-through window above the app, so it floats over the property page,
// the lead form, every bookform page and their sheets without moving anything. Tap it to open the list of
// iterations, by name, and tap one to switch in place. Drag it up or down either edge. Left alone, it tucks into the edge as a small tab so it
// never covers the design. Below the keyboard.

/// Takes touches only on the switcher; everything else falls through to the app.
final class FloatWindow: UIWindow {
    weak var pill: UIView?
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard let pill, !pill.isHidden else { return false }
        return pill.frame.insetBy(dx: -8, dy: -8).contains(point)
    }
}

/// Hosts the switcher and passes the app's status bar colour through.
final class FloatController: UIViewController {
    static weak var current: FloatController?
    let pill = IterationSwitcher()
    override var preferredStatusBarStyle: UIStatusBarStyle { StatusBarHost.current?.preferredStatusBarStyle ?? .default }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        view.addSubview(pill)
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        pill.place(in: view.bounds, animated: false)
    }
}

final class IterationSwitcher: UIView {
    private let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let tint = UIView()
    private let chip = UIView()            // white highlight behind the picked iteration
    private let closedLabel = UILabel()
    private let header = UILabel()
    private var rows: [UILabel] = []
    private var open = false
    private var tucked = false
    /// No wider than the 16 side margin, so tucked in it never covers a card, an arrow or a field.
    private let peek: CGFloat = 14
    private var onRight = true
    private var yFraction: CGFloat = 0.74
    private var dragStart: CGPoint = .zero
    private var idle: Timer?

    private let h: CGFloat = 36
    private let rowH: CGFloat = 40
    private let listW: CGFloat = 200
    private let headH: CGFloat = 28

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.22
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 4)

        blur.layer.cornerCurve = .continuous; blur.clipsToBounds = true
        blur.layer.borderWidth = 1; blur.layer.borderColor = UIColor.white.withAlphaComponent(0.16).cgColor
        tint.backgroundColor = UIColor(red: 0.07, green: 0.09, blue: 0.15, alpha: 0.78)
        addSubview(blur); blur.contentView.addSubview(tint)

        chip.backgroundColor = .white
        chip.layer.cornerRadius = 12; chip.layer.cornerCurve = .continuous
        blur.contentView.addSubview(chip)

        closedLabel.font = Sauce.ui(13, .semibold)
        closedLabel.textColor = .white
        blur.contentView.addSubview(closedLabel)

        header.text = "Switch iteration"
        header.font = Sauce.ui(12, .medium)
        header.textColor = UIColor.white.withAlphaComponent(0.6)
        blur.contentView.addSubview(header)

        for d in Direction.allCases {
            let l = UILabel()
            l.text = d.name
            l.font = Sauce.ui(14, .semibold)
            blur.contentView.addSubview(l)
            rows.append(l)
        }

        isAccessibilityElement = true
        accessibilityTraits = .button
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(dragged(_:))))
        refresh()
        track()
        rest(after: 2.5)
    }
    required init?(coder: NSCoder) { fatalError() }

    private var direction: Direction { Look.shared.direction }

    /// Keep the label right if the iteration changes some other way (shake picker).
    private func track() {
        withObservationTracking { _ = Look.shared.direction } onChange: { [weak self] in
            DispatchQueue.main.async { self?.refresh(); self?.track() }
        }
    }

    private func refresh() {
        closedLabel.text = onRight ? "⇄   \(direction.short)" : "\(direction.short)   ⇄"
        closedLabel.textAlignment = onRight ? .left : .right
        accessibilityLabel = "Switch iteration, now \(direction.name)"
        for (i, l) in rows.enumerated() {
            l.textColor = Direction.allCases[i] == direction ? UIColor(red: 0.07, green: 0.09, blue: 0.15, alpha: 1) : UIColor.white.withAlphaComponent(0.88)
        }
        layoutContent()
    }

    private var closedW: CGFloat { ceil(closedLabel.intrinsicContentSize.width) + 26 }
    private var size: CGSize {
        open ? CGSize(width: listW, height: headH + CGFloat(rows.count) * rowH + 8) : CGSize(width: closedW, height: h)
    }

    private func layoutContent() {
        let s = size
        blur.frame = CGRect(origin: .zero, size: s); tint.frame = blur.bounds
        blur.layer.cornerRadius = open ? 18 : h / 2
        layer.cornerRadius = blur.layer.cornerRadius
        closedLabel.frame = blur.bounds.insetBy(dx: 13, dy: 0).offsetBy(dx: tucked && !open ? (onRight ? -9 : 9) : 0, dy: 0)
        closedLabel.alpha = open ? 0 : 1
        header.frame = CGRect(x: 16, y: 8, width: listW - 32, height: headH - 8)
        header.alpha = open ? 1 : 0
        for (i, l) in rows.enumerated() {
            l.frame = CGRect(x: 16, y: headH + CGFloat(i) * rowH + 4, width: listW - 32, height: rowH)
            l.alpha = open ? 1 : 0
        }
        let i = Direction.allCases.firstIndex(of: direction) ?? 0
        chip.frame = CGRect(x: 4, y: headH + CGFloat(i) * rowH + 4, width: listW - 8, height: rowH)
        chip.alpha = open ? 1 : 0
    }

    /// Sit on the chosen edge at the chosen height, clear of the top bar and the bottom buttons.
    func place(in bounds: CGRect, animated: Bool) {
        let s = size
        let y = min(max(bounds.height * yFraction, 100), bounds.height - (open ? s.height + 60 : 180))
        var x = onRight ? bounds.width - s.width - 10 : 10
        if tucked && !open { x = onRight ? bounds.width - peek : peek - s.width }
        let apply = { self.frame = CGRect(x: x, y: y, width: s.width, height: s.height); self.layoutContent() }
        if animated {
            UIView.animate(withDuration: 0.42, delay: 0, usingSpringWithDamping: 0.82, initialSpringVelocity: 0, options: [.allowUserInteraction], animations: apply)
        } else { apply() }
    }

    @objc private func tapped(_ g: UITapGestureRecognizer) {
        wake()
        if !open {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            open = true
            tucked = false
            place(in: superview?.bounds ?? .zero, animated: true)
            rest(after: 6)
            return
        }
        let y = g.location(in: self).y
        guard y >= headH else { return }
        let i = min(max(Int((y - headH - 4) / rowH), 0), Direction.allCases.count - 1)
        let d = Direction.allCases[i]
        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(.snappy(duration: 0.3)) { Look.shared.direction = d }
        refresh()
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.85, initialSpringVelocity: 0, options: [.allowUserInteraction]) {
            self.layoutContent()
        }
        rest(after: 1.6)
    }

    @objc private func dragged(_ g: UIPanGestureRecognizer) {
        guard let sv = superview else { return }
        switch g.state {
        case .began:
            wake(); tucked = false; dragStart = center
        case .changed:
            let t = g.translation(in: sv)
            center = CGPoint(x: dragStart.x + t.x, y: dragStart.y + t.y)
        default:
            onRight = center.x > sv.bounds.width / 2
            refresh()
            yFraction = min(max(frame.minY / sv.bounds.height, 0.1), 0.8)
            place(in: sv.bounds, animated: true)
            rest(after: 2.5)
        }
    }

    private func wake() {
        idle?.invalidate()
        UIView.animate(withDuration: 0.2) { self.alpha = 1 }
    }

    /// Close and fade back after a moment of no touches.
    private func rest(after seconds: TimeInterval) {
        idle?.invalidate()
        // Screenshot runs: -switcherStay keeps it open long enough to drive it by hand.
        let wait = ProcessInfo.processInfo.arguments.contains("-switcherStay") ? seconds * 20 : seconds
        idle = Timer.scheduledTimer(withTimeInterval: wait, repeats: false) { [weak self] _ in
            guard let self else { return }
            self.open = false
            self.tucked = true
            self.place(in: self.superview?.bounds ?? .zero, animated: true)
            UIView.animate(withDuration: 0.4, delay: 0.2, options: [.allowUserInteraction]) { self.alpha = 0.8 }
        }
    }
}
