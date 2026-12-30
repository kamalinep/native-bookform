import SwiftUI
import UIKit

// MARK: - v19 bookform
//
// Matches Figma's v19 section: after Submit on the enquiry sheet, the room sheet rises over the first page.
// Picking a room flies its photo and name up into the header, the sheet slides away, and the steps run
// Details → Study → Emergency → Guarantor → Check → Pay on one white sheet under a stone header,
// with the step pills pinned at the top and the cashback footer pinned at the bottom.
// The pills and the progress line cover the four forms only: both are done at Guarantor, so Check and Pay have neither.
// In the final design the line runs through the pills themselves, in green, and the footer has none.
// Grouped fields (Direction.joined and .onePage): the room is a full page and the fields share cards.
// In the final design (.joined) Check your details is the last page (V19Check.swift): the card is a sheet over it, and
// Pay goes to the tag on the door (V19Tag.swift). In the others, Pay → Confirming → Booked, where the spinner circle rises into the ticket's notch and turns into a tick.
//
// nav.sheetStep: 1 room sheet · 2 Details · 3 Study · 4 Emergency · 5 Guarantor · 6 Check · 7 Payment · 8 Confirming · 9 Booked

private struct V19LookKey: EnvironmentKey { static let defaultValue = false }
private struct V19OnePageKey: EnvironmentKey { static let defaultValue = false }
private struct V19SectionKey: EnvironmentKey { static let defaultValue = false }
private struct V19RowHeightKey: EnvironmentKey { static let defaultValue: CGFloat = V19.fieldHeight }
private struct V19FinalKey: EnvironmentKey { static let defaultValue = false }
private struct V19SoftKey: EnvironmentKey { static let defaultValue = false }
private struct V19EdgeKey: EnvironmentKey { static let defaultValue = false }
private struct V19FoldingKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    /// Grouped fields: they share one card split by hairlines (the one-page bookform and the grouped steps).
    var v19OnePage: Bool {
        get { self[V19OnePageKey.self] }
        set { self[V19OnePageKey.self] = newValue }
    }
    /// One long page: each step draws as a section of it, with no scroll of its own.
    var v19Section: Bool {
        get { self[V19SectionKey.self] }
        set { self[V19SectionKey.self] = newValue }
    }
    /// How tall every input field is, in its own box or in a shared card: 56 everywhere.
    var v19RowHeight: CGFloat {
        get { self[V19RowHeightKey.self] }
        set { self[V19RowHeightKey.self] = newValue }
    }
    /// The final design (Figma "one step per page, joined fields"): numbered steps on a white header, the room card
    /// with its dates on a line, two short cards of contact fields, icons and the Amber Guarantee on Check your details.
    var v19Final: Bool {
        get { self[V19FinalKey.self] }
        set { self[V19FinalKey.self] = newValue }
    }
    /// One page whose sections fold (V19Folds.swift): fields that keep their name on top once filled.
    var v19Folding: Bool {
        get { self[V19FoldingKey.self] }
        set { self[V19FoldingKey.self] = newValue }
    }
    /// The field is alone in its box, so its name rests inside and moves up onto the border.
    var v19Edge: Bool {
        get { self[V19EdgeKey.self] }
        set { self[V19EdgeKey.self] = newValue }
    }
    /// Inside a soft card: the lines between the rows run from edge to edge, in the colour of the border.
    var v19Soft: Bool {
        get { self[V19SoftKey.self] }
        set { self[V19SoftKey.self] = newValue }
    }
}
extension EnvironmentValues {
    /// True inside the v19 bookform: step titles, subtitles and the passport card switch to the v19 look.
    var v19Look: Bool {
        get { self[V19LookKey.self] }
        set { self[V19LookKey.self] = newValue }
    }
}

enum V19 {
    static let ink = Color(hex: 0x1F2A37)
    static let grey = Color(hex: 0x6B7280)
    static let value = Color(hex: 0x4B5563)
    static let muted = Color(hex: 0xA9B0BA)
    static let track = Color(hex: 0xF2F3F5)
    static let border = Color(hex: 0xDDE1E6)
    static let hair = Color(hex: 0xEEF0F3)
    static let softBorder = Color(hex: 0xCDD2DA)
    static let softLine = Color(hex: 0xE5E7EB)
    /// The softest grey: a pill while a finger is on it.
    static let wall = Color(hex: 0xF6F7F9)
    /// The newest version keeps black for text: what's selected is outlined in soft grey, buttons and steps are pale grey.
    static let selected = Color(hex: 0x4B5563)
    /// The field they tapped: clearly on, but softer than anything that's been chosen.
    static let fieldOn = Color(hex: 0x7A8391)
    /// Every input field, everywhere.
    static let fieldHeight: CGFloat = 56
    /// Between two fields, and between a heading and its first field.
    static let fieldGap: CGFloat = 24
    /// Something missing or wrong: the words, and the quieter line round a box.
    static let wrong = Color(hex: 0xB42318)
    static let wrongLine = Color(hex: 0xD9776E)
    static let soft = Color(hex: 0xF3F4F6)
    static let stepText = Color(hex: 0x5F6B7A)
    /// Small text buttons (Edit, Read policy, Price breakdown, Details): the brand colour, never blue.
    static let link = brand
    /// Side padding of a page: 16 in the newest version, 24 in the older ones.
    static func side(_ final: Bool) -> CGFloat { final ? 16 : 24 }
    static let page = Color(hex: 0xF6F6F7)
    /// Behind the status bar and the property's name: the plain grey of Amber's homepage.
    static let top = Color(hex: 0xF9FAFB)
    /// Page, section and sheet titles: text/primary.
    static let heading = Color(hex: 0x111928)
    static let brand = Color(hex: 0xED3A56)
    static let green = Color(hex: 0x0E9F6E)
    static let okGreen = Color(hex: 0x0E9F6E)
    /// feedback/success-subtle: behind green words.
    static let okSoft = Color(hex: 0xDEF7EC)
    static let shadowInk = Color(hex: 0x111827)
    static let trayShadow = Color(hex: 0x0A0F29)
    static let cta = LinearGradient(colors: [Color(hex: 0xE53863), Color(hex: 0xFF5771), Color(hex: 0xE53863)],
                                    startPoint: .leading, endPoint: .trailing)

    /// The step pills. Room isn't one: the room is changed from Edit in the header.
    static let tabs = ["Application", "Study", "Emergency", "Guarantor"]
    /// Room, the four forms, Check and Pay.
    static let steps = 7
    /// Room and the four forms: the progress line is full at Guarantor.
    static let forms = 5
    /// Check your details. In the final design it's the last page: paying is a sheet over it.
    static let check = 6
    static let spring = Animation.spring(response: 0.5, dampingFraction: 0.88)

    /// Short subtitles, as in Figma ("not so much subtext").
    static func subtitle(for title: String) -> String? {
        switch title {
        case "Your application details": "We need these for your tenancy contract."
        case "Your study details": "Takes about 20 seconds."
        case "Your emergency contact": "Usually a parent or guardian."
        case "Your guarantor details": "Someone who’d pay your rent if you couldn’t."
        default: nil
        }
    }

    /// Header text: the old line clears, then the new one rises a few points into place.
    static var lineSwap: AnyTransition {
        .asymmetric(insertion: .offset(y: 8).combined(with: .opacity).animation(.easeOut(duration: 0.3).delay(0.12)),
                    removal: .opacity.animation(.easeOut(duration: 0.12)))
    }

    static var safeTop: CGFloat {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return windows.map(\.safeAreaInsets.top).max() ?? 47
    }

    static var safeBottom: CGFloat {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return windows.map(\.safeAreaInsets.bottom).max() ?? 34
    }

    static let roomDetails = ["deluxe": "Private bathroom · 18 sqm", "bronze": "Entire studio · 15 sqm", "gold": "Private kitchen · 22 sqm"]
}

/// A room on its way from the room sheet up to the header.
// MARK: - Form guide: the page moves to the next field by itself

/// Each step knows its own field order. When a field is done (Return, a picked value, a chosen chip),
/// the step asks the guide to bring the next empty field to the top; text fields also get the keyboard.
/// When a step has nothing left, the one-page bookform scrolls on to the next part.
@Observable
final class FormGuide {
    struct Target: Equatable { let key: String; let tick: Int }
    var target: Target?
    /// The picker they're being guided to; it shows a focus ring.
    var current: String?
    /// The field whose passport line is open. It changes together with the page's own scroll, as one motion:
    /// a line that opens on its own while the page is moving cuts the glide short.
    var noted: String?
    /// "Start on part N": that part's step activates its first empty field.
    var entered: Target?
    @ObservationIgnored var onFinish: ((Int) -> Void)?
    private var tick = 0

    // One long page: the next field opens by itself, see the extension below.
    /// The field they are at. If it was missed, only this one says so in words.
    var at: String?
    /// A field they type in, outlined and about to open.
    var next: String?
    /// The field they are typing in: it says nothing until they leave it.
    var typing: String?
    /// Typed and left, but not right yet.
    var off: Set<String> = []
    /// The section they have just finished: its tick is being drawn next to the heading.
    var ticked: Int?
    /// Fields that have been open, whether or not anything was filled in.
    @ObservationIgnored var seen: Set<String> = []
    /// A finished section they opened again: it stays open until they press the button.
    @ObservationIgnored var again: Int?
    /// A list or a calendar is up, or still on its way down. What opens next waits for it.
    @ObservationIgnored var covered = false
    @ObservationIgnored private var queued: (() -> Void)?
    @ObservationIgnored private var run = 0
    /// How each step puts the cursor in a field or brings its list up.
    @ObservationIgnored var openers: [Int: (String) -> Void] = [:]
    @ObservationIgnored weak var nav: Nav?
    /// The field they left last, and when.
    @ObservationIgnored var left: (key: String, at: Date)?
    /// One long page: how far down the page each field is.
    @ObservationIgnored var spots: [String: CGFloat] = [:]
    /// How much room the red line under a field takes up right now.
    @ObservationIgnored var lines: [String: CGFloat] = [:]
    /// The same for the passport note.
    @ObservationIgnored var notes: [String: CGFloat] = [:]
    /// The fields they type in: while they do, the keys take the lower half of the screen.
    static let typed: Set<String> = ["address", "zip", "city", "course", "medical", "em.name", "em.mobile", "em.email",
                                     "g.name", "g.mobile", "g.email", "you.name", "you.email", "you.mobile"]
    /// Bring a field to their finger without outlining it.
    func bring(_ key: String) {
        tick += 1
        target = Target(key: key, tick: tick)
    }

    /// Bring a field near the top of the screen. Pickers also get the ring.
    /// The field is leaving the page, so its outline leaves with it instead of waiting for the next field.
    private(set) var letGo = false
    func drop() { letGo = true; current = nil; next = nil; at = nil; dropped = .now }
    @ObservationIgnored var dropped = Date.distantPast
    func point(at key: String) {
        letGo = false
        covered = false
        at = key
        next = nil
        seen.insert(key)
        tick += 1
        current = key
        target = Target(key: key, tick: tick)
    }
    /// Save found something missing: the page brings that field into view, a third of the way down.
    private(set) var wrongAt: Target?
    static let wrongAnchor = UnitPoint(x: 0.5, y: 0.3)
    func wrong(at key: String) {
        drop()
        note(nil)
        tick += 1
        wrongAt = Target(key: LiveRules.place[key] ?? key, tick: tick)
    }
    /// Ring a picker without moving the page.
    func ring(_ key: String) { letGo = false; current = key; note(key) }
    func note(_ key: String?) { if noted != key { withAnimation(PassportLine.move) { noted = key } } }
    func finish(section: Int) {
        current = nil
        onFinish?(section)
    }
    func enter(section: Int) {
        tick += 1
        entered = Target(key: "\(section)", tick: tick)
    }
}

// MARK: One long page: one field after the other

/// After an answer the next field opens by itself, and after the last one the section closes by itself. A field they skip stays
/// quiet until the end of its section; then the page goes back to it, opens it, and carries on from there.
extension FormGuide {
    /// Steps: 0 contact details, 2 Details, 3 Study, 4 Emergency, 5 Guarantor.
    static func step(of key: String) -> Int {
        if key.hasPrefix("you.") { return 0 }
        if key.hasPrefix("em.") { return 4 }
        if key.hasPrefix("g.") { return 5 }
        return ["university", "enrolment", "course", "medical"].contains(key) ? 3 : 2
    }
    /// They type in it, so the keys come up. The other ones open a list or a calendar.
    static func types(_ key: String) -> Bool { !key.hasSuffix(".title") && typed.contains(LiveRules.place[key] ?? key) }

    private static func order(_ step: Int, _ b: Booking) -> [String] {
        switch step {
        case 0: ["you.name", "you.email", "you.mobile"]
        case 2: ["dob", "gender", "residence", "nationality", "address", "zip", "city", "state"]
        case 3: ["university", "enrolment", "course"] + (b.medical ? ["medical"] : [])
        case 4: ["em.title", "em.name", "em.relation", "em.dob", "em.mobile", "em.email"]
        default: b.guarantorChoice == 1 ? ["g.title", "g.name", "g.relation", "g.dob", "g.mobile", "g.email"] : []
        }
    }
    private static func empty(_ key: String, _ b: Booking) -> Bool {
        switch key {
        case "you.name": b.fullName.isEmpty
        case "you.email": b.email.isEmpty
        case "you.mobile": b.mobile.isEmpty
        case "dob": b.dob == nil
        case "gender": b.gender.isEmpty
        case "residence": b.residence.isEmpty
        case "nationality": b.nationality.isEmpty
        case "address": b.address.isEmpty
        case "zip": b.zip.isEmpty
        case "city": b.city.isEmpty
        case "state": b.state.isEmpty
        case "university": b.university.isEmpty
        case "enrolment": b.enrolment.isEmpty
        case "course": b.course.isEmpty
        case "medical": b.medicalInfo.isEmpty
        case "em.title": b.emTitle.isEmpty
        case "em.name": b.emName.isEmpty
        case "em.relation": b.relation.isEmpty
        case "em.dob": b.emDob == nil
        case "em.mobile": b.emMobile.isEmpty
        case "em.email": b.emEmail.isEmpty
        case "g.title": b.gTitle.isEmpty
        case "g.name": b.gName.isEmpty
        case "g.relation": b.gRelation.isEmpty
        case "g.dob": b.gDob == nil
        case "g.mobile": b.gMobile.isEmpty
        case "g.email": b.gEmail.isEmpty
        default: false
        }
    }

    /// What a step still needs, in the order it is on the page.
    func missing(_ step: Int) -> [String] {
        guard let b = nav?.booking else { return [] }
        if Prototype.requireFields { return LiveRules.misses(step, b).map(\.key) }
        return Self.order(step, b).filter { $0 != "course" && Self.empty($0, b) }
    }
    /// How far a field is about to move because a red line above it is opening or closing.
    func shift(above key: String) -> CGFloat {
        guard let b = nav?.booking, let nav else { return 0 }
        let step = Self.step(of: key), place = LiveRules.place[key] ?? key
        var sum: CGFloat = 0
        for k in Self.order(step, b) where LiveRules.lined.contains(k) {
            if k == place { break }
            let says = LiveRules.shown(k, on: step, b, nav, self) ?? (k == "em.name" ? LiveRules.shown("em.title", on: step, b, nav, self)
                                                                   : k == "g.name" ? LiveRules.shown("g.title", on: step, b, nav, self) : nil)
            let wants = says == nil ? 0 : V19ErrorLine.height + (k == "em.name" && says == LiveRules.yourself ? Sauce.line(12) : 0)
            sum += wants - (lines[k] ?? 0)
        }
        return sum
    }
    /// They have been in this section already. The gender picked for them doesn't count.
    func begun(_ step: Int) -> Bool {
        guard let b = nav?.booking else { return false }
        return Self.order(step, b).contains { $0 != "gender" && (seen.contains($0) || !Self.empty($0, b)) }
    }
    /// The next one that needs an answer. The course can stay empty, but it is asked for once.
    private func following(_ key: String?, in step: Int) -> (key: String, back: Bool)? {
        guard let b = nav?.booking else { return nil }
        let all = Self.order(step, b), needs = Set(missing(step))
        let left = all.indices.filter { needs.contains(all[$0]) || (all[$0] == "course" && b.course.isEmpty && !seen.contains("course")) }
        let from = key.flatMap { all.firstIndex(of: $0) } ?? -1
        if let i = left.first(where: { $0 > from }) { return (all[i], false) }
        return left.first.map { (all[$0], true) }
    }
    /// Is there another field after this one? The bar above the keys says Next, or Done.
    func goesOn(after key: String) -> Bool { following(key, in: Self.step(of: key)).map { $0.key != key } ?? false }

    /// A little later, unless they do something themselves before then.
    func soon(_ seconds: Double, _ go: @escaping () -> Void) {
        run += 1
        let now = run
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in if let self, now == self.run { go() } }
    }
    /// Whatever was about to happen by itself doesn't any more.
    func halt() { run += 1; queued = nil; nav?.closing = false }
    /// They did something themselves.
    func own() { halt(); if ticked != nil { ticked = nil } }

    private static func hideKeys() { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
    /// Nothing is open or outlined.
    func rest() { Self.hideKeys(); drop(); note(nil) }

    /// The outline goes to a field. `still`: it is on screen already, so the page stays where it is.
    func outline(_ key: String, still: Bool = false) {
        letGo = false
        at = key
        next = Self.types(key) ? key : nil
        current = Self.types(key) ? nil : key
        if !still { tick += 1; target = Target(key: key, tick: tick) }
    }
    /// They tapped a field with a list or a calendar. It comes up above it.
    func tapped(_ key: String) { own(); covered = false; outline(key); seen.insert(key) }

    /// Opens a field, once the list before it is out of the way.
    func show(_ key: String) {
        let go = { [weak self] in
            guard let self else { return }
            seen.insert(key)
            openers[Self.step(of: key)]?(key)
        }
        if covered { queued = go } else { go() }
    }
    func uncovered() { covered = false; let go = queued; queued = nil; go?() }

    /// On to the next one. From one they type to another the keys stay up.
    private func go(to key: String) {
        if Self.types(key), !covered { at = key; show(key); return }
        Self.hideKeys()
        outline(key)
        soon(0.26) { [weak self] in self?.show(key) }
    }
    /// Back to one they missed: the page glides there, holds still for a breath, and opens it.
    func visit(_ key: String) {
        outline(key)
        soon(0.56) { [weak self] in self?.show(key) }
    }

    /// They left a field. If what they typed isn't right, it says why.
    func leave(_ key: String) {
        typing = nil
        left = (key, .now)
        if at == key { at = nil }
        guard let b = nav?.booking, !Self.empty(key, b), missing(Self.step(of: key)).contains(key) else { off.remove(key); return }
        off.insert(key)
    }

    /// A field has its answer.
    func onward(from key: String) {
        guard let nav else { return }
        let step = Self.step(of: key)
        own()
        leave(key)
        if again == step, missing(step).isEmpty { rest(); return }
        guard let to = following(key, in: step) else { finish(step, after: key); return }
        if to.key == key {
            // Nothing else is left, and this one isn't right yet.
            nav.tried.insert(step)
            Self.hideKeys()
            outline(key)
        } else if to.back, !nav.tried.contains(step) {
            rest()
            // Long enough to see the city and state come in.
            soon(key == "zip" ? 0.46 : 0.2) { [weak self] in
                nav.tried.insert(step)
                self?.visit(to.key)
            }
        } else {
            go(to: to.key)
        }
    }
    /// The same, a moment after the last digit. Not if they have taken it out again by then.
    func onward(from key: String, in seconds: Double) {
        soon(seconds) { [weak self] in
            guard let self, !missing(Self.step(of: key)).contains(key) else { return }
            onward(from: key)
        }
    }
    /// Several fields were filled in at once, or they made their choice: on from the first one that is still empty.
    func carryOn(_ step: Int, in seconds: Double) {
        own()
        rest()
        soon(seconds) { [weak self] in
            guard let self else { return }
            if let first = missing(step).first { go(to: first) } else if again != step { finish(step) }
        }
    }

    /// The button.
    func press(_ step: Int) {
        guard let nav else { return }
        own()
        guard let first = missing(step).first else {
            if again == step { nav.finishSection(step) } else { finish(step) }
            return
        }
        // Nothing done here yet: it simply starts.
        guard begun(step) || nav.tried.contains(step) else { go(to: first); return }
        nav.tried.insert(step)
        Haptics.error()
        visit(first)
    }

    /// Everything is in: the tick is drawn next to the heading, then the section closes and the page goes on.
    private func finish(_ step: Int, after key: String? = nil) {
        guard let nav else { return }
        // Their email looks mistyped, and the page is about to ask: it stays open for the answer. The button still goes on.
        if let key, key.hasSuffix(".email"), let b = nav.booking, Validate.suggestion(key == "em.email" ? b.emEmail : b.gEmail) != nil {
            rest()
            return
        }
        nav.closing = true
        // The pincode has just filled in the two under it.
        let looks = key == "zip"
        if looks { bring("city") }
        rest()
        soon(looks ? 0.62 : 0.14) { [weak self] in
            nav.tried.remove(step)
            self?.ticked = step
            self?.soon(0.44) { nav.finishSection(step) }
        }
    }
}

/// Names a field, and on the long page also says where it is, so the page can bring it to their finger.
struct FieldSpot: ViewModifier {
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.v19Folding) var folding
    @Environment(\.v19Editing) var editing
    let key: String
    func body(content: Content) -> some View {
        let on = folding || editing
        content
            .id(key)
            .onGeometryChange(for: CGFloat.self) { on ? $0.frame(in: .named("folds")).minY : 0 } action: { if on { guide?.spots[key] = $0 } }
    }
}

extension View {
    func fieldSpot(_ key: String) -> some View { modifier(FieldSpot(key: key)) }
}

// MARK: - The flow

struct V19BookFlow: View {
    @Environment(Nav.self) var nav
    @Environment(Look.self) var look
    @Environment(Booking.self) var booking
    @State var showTerms = false
    @State var bar = V19Bar()
    @State var picks = RoomPicks()
    @State var passport = PassportRead()
    /// The sheets over Check your details, built once the first page has settled, so opening one only has to move it.
    @State var sheetsReady = false

    var active: Bool { look.direction.isSheet && nav.sheetStep != nil }

    var body: some View {
        let safeTop = V19.safeTop
        ZStack(alignment: .bottom) {
            if active, let step = nav.sheetStep {
                // Opened on the room sheet, the page fades in behind it; opened on a step, it slides up.
                V19Page(step: step, safeTop: safeTop, showTerms: $showTerms, pick: choose)
                    .modifier(GrowIn(fade: .easeOut(duration: 0.26).delay(0.12), rises: true))
                    .accessibilityHidden(bar.sheet != nil)
                    .transition(step == 1 ? .opacity : .move(edge: .bottom))
                    .zIndex(0)

                // Separate fields: the room is a sheet over the page. Grouped fields: it's a page of its own (V19RoomPage).
                if step == 1, look.direction == .sheet {
                    Color.black.opacity(0.36)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture { nav.closeSheet() }
                        .transition(.opacity)
                        .zIndex(1)
                    V19RoomSheet(pick: choose)
                        .transition(.asymmetric(insertion: nav.opensInPlace ? .opacity : .move(edge: .bottom),
                                                removal: .move(edge: .bottom)))
                        .zIndex(2)
                }

                if step <= V19.steps {
                    // One bar for the whole flow. It fades in where it stays, once the page has arrived, and never
                    // travels: the room sheet slides up and down behind it, and so does the keyboard in front of it.
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        footer(step)
                    }
                    .ignoresSafeArea(.keyboard, edges: .bottom)
                    // The payment gateway is someone else's page, so our bar goes.
                    .opacity(bar.paying ? 0 : 1)
                    .animation(bar.paying ? .easeOut(duration: 0.1) : .easeOut(duration: 0.28).delay(0.08), value: bar.paying)
                    .allowsHitTesting(!bar.paying)
                    .accessibilityHidden(bar.paying)
                    // First of all: it's under the button, so the button closing in uncovers the price.
                    .modifier(GrowIn(fade: .easeOut(duration: 0.1)))
                    .transition(.asymmetric(insertion: nav.opensInPlace ? .opacity : .opacity.animation(.easeOut(duration: 0.28).delay(0.34)),
                                            removal: .opacity.animation(.easeOut(duration: 0.16))))
                    .zIndex(3)
                }

                // Grouped fields: the room list, the move-in dates and their dimmed background go over the bar too.
                if step == 1, look.direction.groupsFields {
                    V19RoomOverlays()
                        .modifier(GrowIn(fade: .easeOut(duration: 0.24).delay(0.3)))
                        .transition(.asymmetric(insertion: nav.opensInPlace ? .opacity : .opacity.animation(.easeOut(duration: 0.28).delay(0.34)),
                                                removal: .opacity.animation(.easeOut(duration: 0.12))))
                        .zIndex(4)
                }

                // Final design: the passport sheet rises over Your application details, bar included.
                if look.direction.isFinal, passport.built {
                    V19PassportSheet()
                        .transition(.identity)
                        .zIndex(4.2)
                }

                // Final design: Payment takes its turn after Check your details. The offers rise over both, bar included.
                if look.direction.isFinal, sheetsReady || step == V19.check {
                    V19PayPage()
                        .transition(.identity)
                        .zIndex(4.4)
                    V19OffersPage(safeTop: safeTop)
                        .transition(.identity)
                        .zIndex(4.5)
                    V19AppliedPop()
                        .transition(.identity)
                        .zIndex(5.5)
                }

                // Up from the bar on every step (Price breakdown), and from Check your details.
                if look.direction.isFinal, sheetsReady || step > 1 {
                    V19CheckSheets()
                        .transition(.identity)
                        .zIndex(5)
                }

                if look.direction.isFinal {
                    V19LeavePop()
                        .transition(.identity)
                        .zIndex(5.6)
                }

                if step > V19.steps, look.direction.isFinal {
                    // One scene from Pay to Booked, so it never cuts to another page. It fades in over Payment.
                    V19Tag(safeTop: safeTop)
                        .transition(.opacity)
                        .zIndex(6)
                } else if step > V19.steps {
                    Group {
                        if step == 8 { V19Confirming() } else { V19Booked(safeTop: safeTop) }
                    }
                    .transition(.opacity)
                    .zIndex(3)
                    V19Tick(booked: step == 9)
                        .position(x: UIScreen.main.bounds.width / 2, y: step == 9 ? 188 : 260)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                        .zIndex(4)
                }
            }
        }
        .ignoresSafeArea(.container, edges: .top)
        .coordinateSpace(.named("v19"))
        .environment(\.v19Look, true)
        .environment(\.v19Final, look.direction.isFinal)
        .environment(\.stepInset, V19.side(look.direction.isFinal))
        .environment(bar)
        .environment(picks)
        .environment(passport)
        .onChange(of: look.direction, initial: true) { _, d in picks.ticket = d.isFinal }
        .sheet(isPresented: $showTerms) { TermsSheet() }
        .task(id: active) {
            guard active, !sheetsReady else { return }
            try? await Task.sleep(for: .seconds(nav.growth == .off ? 4.5 : 5.3))
            if !Task.isCancelled { sheetsReady = true }
        }
        .onChange(of: nav.sheetStep) { _, s in
            if s != 2, passport.up { passport.close() }
            bar.you = false
            if s == nil {
                bar.leaving = false
                bar.sheet = nil
                bar.paying = false
                bar.clearOffers()
            } else if s != V19.check, bar.sheet != nil || bar.paying {
                // Paying: the page stays where it is until the door has covered it.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { bar.sheet = nil; bar.paying = false }
            }
            if s == V19.check, nav.opensCard {
                nav.opensCard = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { bar.pay() }
            }
            guard look.direction.isSheet, let s, nav.growth == .off else { return }
            StatusBarHost.current?.lightContent = s == 9 && !look.direction.isFinal
        }
    }

    /// Same bar, same place on every step; only the fill, the price and the button's words change.
    func footer(_ step: Int) -> some View {
        let onePage = look.direction == .onePage
        let you = look.direction == .folds && step == V19.check && bar.you
        // The bar shows where they are now, so it goes back when they go back.
        let fraction = you ? 0.2 : min(1, CGFloat(step > 1 && onePage ? bar.section + 2 : step) / CGFloat(V19.forms))
        let pay = step > 1 && (onePage || step == V19.steps)
        // One long page: the button floats over it and says where it goes. It goes on from the section they are looking at.
        let floats = look.direction == .folds && (you || (2...V19.forms).contains(step))
        let on = floats && !you && (1...4).contains(bar.look) ? bar.look + 1 : step
        let left = you ? nil : nav.unfinished(after: on)
        // Something was missed in the section they are looking at: the button takes them to it, and its arrow says where it is.
        let rest = floats && nav.tried.contains(you ? 0 : on) && !LiveRules.misses(you ? 0 : on, booking).isEmpty
        let label = rest ? "Fill what’s left" : floats ? left.map { V19.tabs[$0 - 2] } ?? "Check your details" : step == 1 ? "Next" : (pay ? "Pay \(booking.dueToday)" : (step == 6 ? "Confirm and pay" : (nav.editingFromReview || look.direction.isFinal ? "Save" : "Continue")))
        // Final: the exact rent for the stay they picked. The older versions keep the weekly price.
        let weekly = step == 1 ? (bar.roomPrice ?? booking.weekly) : booking.weekly
        let weeks = step == 1 ? (bar.roomWeeks ?? booking.weeks) : booking.weeks
        let price = look.direction.isFinal ? Booking.total(weekly, weeks) : weekly
        return V19Footer(fraction: fraction, showsProgress: onePage || step <= V19.forms || you, price: price,
                         weeks: look.direction.isFinal ? weeks : nil,
                         adds: look.direction.isFinal && (2...V19.forms).contains(step),
                         label: label, pay: pay, checking: look.direction.isFinal && step == V19.check && !you,
                         floats: floats, down: rest ? !bar.above : (left ?? 0) > on,
                         named: floats && !you && !rest && left == nil && LiveRules.misses(on, booking).isEmpty) {
            // While the page is on its way there is nothing to go on from yet, so a quick second tap does nothing.
            if floats, bar.moving || nav.closing {
                return
            } else if you {
                bar.youTick += 1
            } else if floats, on != step {
                nav.adopt(on)
                DispatchQueue.main.async { DispatchQueue.main.async { nav.continueTick += 1 } }
            } else if step == 1 {
                bar.nextTick += 1
            } else if pay {
                Haptics.tap()
                nav.goSheet(8)
            } else if step == V19.check, look.direction.isFinal {
                // Something was cleared after it was saved: that comes first.
                if look.direction == .folds, !LiveRules.misses(0, booking).isEmpty { Haptics.error(); nav.enquirySheet = true; return }
                if Prototype.requireFields, let s = nav.unfinished { nav.tried.insert(s); nav.led = true; Haptics.error(); nav.goSheet(s); return }
                Haptics.soft()
                bar.pay()
            } else if step == V19.check {
                nav.goSheet(7)
            } else {
                nav.continueTick += 1
            }
        }
    }

    /// The sheet drops and the header takes the new room: its line rises a few points into place. Nothing crosses the screen.
    func choose(_ r: RoomType) {
        Haptics.soft()
        withAnimation(.smooth(duration: 0.45).delay(0.12)) {
            booking.room = r.name
            booking.roomImage = r.images[0]
            booking.weekly = "£\(r.weekly)"
            booking.weeks = r.weeks
            booking.moveIn = r.moveIn
            booking.moveOut = r.moveOut
        }
        nav.goSheet(nav.v19Base)
    }
}

/// What the room sheet and the one-page body tell the shared bar.
@Observable final class V19Bar {
    /// The picked room's price, before it's saved to the booking.
    var roomPrice: String?
    var roomWeeks: Int?
    /// One page: contact details are open.
    var you = false
    /// Next was tapped on the room sheet.
    var nextTick = 0
    /// One long page: the section they're on.
    var section = 0
    /// Final, one long page: the open section they are looking at, and whether the page is on its way to another.
    /// Stored first, told after. The other way round the button can be redrawn in between and keep the words of the section before.
    var look: Int {
        get { access(keyPath: \.look); return looking }
        set { guard newValue != looking else { return }; looking = newValue; withMutation(keyPath: \.look) {} }
    }
    @ObservationIgnored private var looking = 1
    @ObservationIgnored var moving = false
    /// What they still have to fill in is above what they can see.
    var above = false
    /// The cashback strip is up on the bar.
    var stripUp = false
    /// When the cashback started. The photos hold still until it and the line round the button have played.
    @ObservationIgnored var opened = Date.distantPast
    /// What's open over Check your details.
    var sheet: CheckSheet?
    /// The offer they applied, and the pop-up that says so.
    var offer: V19Deal?
    var popping: V19Deal?
    var front = false
    @ObservationIgnored var leave: Task<Void, Never>?
    /// "Price breakdown" was tapped: the page scrolls down to it.
    var priceTick = 0
    /// Save was tapped on the contact details.
    var youTick = 0
    /// The Payment page is up, in place of Check your details.
    var paying = false
    /// The back arrow was tapped: "Leave your booking?" is up.
    var leaving = false
    func ask() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        leaving = true
    }
    /// The arrow beside the price, on any step. The keys go first, so the sheet never comes up behind them.
    func breakdown() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        rise(.price)
    }
    func rise(_ s: CheckSheet) { withAnimation(s == .offers ? V19OffersPage.move : RoomMotion.card) { sheet = s } }

    /// On to the payment gateway.
    func pay() {
        guard !paying || popping != nil else { return }
        guard popping != nil else { paying = true; return }
        Task { @MainActor in
            // From the offers: Payment is put in place under that page first, so sliding it away is the only move.
            var still = Transaction()
            still.disablesAnimations = true
            withTransaction(still) { paying = true }
            try? await Task.sleep(for: .seconds(0.02))
            // The pop-up fades fully before the page sets off, so the two never overlap.
            popping = nil
            try? await Task.sleep(for: .seconds(V19AppliedPop.fade + 0.02))
            withAnimation(V19OffersPage.move) { sheet = nil; front = false }
        }
    }
}

// MARK: - Leaving

/// The back arrow leaves the whole form, and it is easily tapped by mistake, so it asks first. The number is what is left from the step
/// they are on. A tap outside keeps the booking.
struct V19LeavePop: View {
    @Environment(V19Bar.self) var bar
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    /// Kept while it fades, so its words never change on the way out.
    @State private var left = 1
    @State private var room = ""

    var body: some View {
        let up = bar.leaving
        ZStack {
            V19.shadowInk.opacity(up ? 0.48 : 0)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { stay() }
                .accessibilityHidden(true)
                .animation(.easeOut(duration: up ? 0.24 : 0.18), value: up)
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("Leave your booking?").font(.sauce(size: 20, weight: .semibold)).foregroundStyle(V19.heading)
                        .frame(height: Sauce.line(20))
                        .accessibilityAddTraits(.isHeader)
                    Text("You’re just \(left) \(left == 1 ? "step" : "steps") away\nfrom your \(room).")
                        .font(.sauce(size: 14)).foregroundStyle(V19.grey)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: 4) {
                    Button { stay() } label: {
                        Text("Keep booking").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(V19.cta, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(PressStyle())
                    Button { Haptics.tap(); nav.closeSheet() } label: {
                        Text("Leave").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.value)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(QuietPress())
                }
            }
            .padding(.horizontal, 24).padding(.top, 24).padding(.bottom, 8)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 16)
            .scaleEffect(up || reduceMotion ? 1 : 0.94)
            .opacity(up ? 1 : 0)
            .animation(up ? .spring(response: 0.36, dampingFraction: 0.82) : .easeOut(duration: 0.16), value: up)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(up)
        .accessibilityHidden(!up)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onChange(of: up, initial: true) { _, on in
            guard on else { return }
            left = max(1, (2...V19.forms).filter { !nav.done.contains($0) }.count)
            room = booking.room
        }
    }

    private func stay() { Haptics.tap(); bar.leaving = false }
}

// MARK: - Page: stone header, nav, white sheet with pills, step

struct V19Page: View {
    @Environment(V19Bar.self) var bar
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(Look.self) var look
    let step: Int
    let safeTop: CGFloat
    @Binding var showTerms: Bool
    let pick: (RoomType) -> Void
    @State var guide = FormGuide()
    @State var keys = KeyBar()
    @State var typing = false
    @State var longPageReady = false
    /// Grouped steps: the ones already built and waiting behind the current one.
    @State var ready: Set<Int> = []
    @State var stepsReady = false
    /// Counts step changes, so a highlight meant for the step they just left never lands on the next one.
    @State var turn = 0
    @Environment(\.v19Final) var final

    /// Under the room sheet, the page shows the step they were last on.
    var shown: Int { step == 1 ? nav.v19Base : min(step, last) }
    var last: Int { look.direction.isFinal ? V19.check : V19.steps }
    /// The final Check your details: just its title up here. The room is on the page, with its own Change.
    var glancing: Bool { look.direction.isFinal && !choosing && shown == V19.check && !bar.you }
    /// The city is there wherever the steps are. Choosing a room, Check your details without steps and paying are plain white.
    var walled: Bool { final && !choosing && !bar.paying && (shown <= V19.forms || bar.you) }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: safeTop)
            nav48
            VStack(spacing: 0) {
                if look.direction == .onePage {
                    // The long page waits behind the room page, so Edit and back never lose their place in it.
                    ZStack(alignment: .top) {
                        if longPageReady || !choosing {
                            V19OnePageBody(showTerms: $showTerms)
                                .opacity(choosing ? 0 : 1)
                                .offset(y: choosing ? 16 : 0)
                                // One page clears first, then the other settles in, so their text never overlaps.
                                .animation(choosing ? .easeOut(duration: 0.12) : .easeOut(duration: 0.32).delay(0.12), value: choosing)
                                .allowsHitTesting(!choosing)
                                .accessibilityHidden(choosing)
                        }
                        if choosing {
                            V19RoomPage(pick: pick)
                                .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.28).delay(nav.opensInPlace ? 0 : 0.12)),
                                                        removal: .opacity.animation(.easeOut(duration: 0.12))))
                        }
                    }
                    .clipped()
                    // The long page is heavy: build it once the room page has settled, while they're choosing.
                    .task {
                        try? await Task.sleep(for: .seconds(1.2))
                        longPageReady = true
                    }
                } else if look.direction == .folds {
                    // One page: the room page behind the form. The picked card goes up under the top bar, which says the room from
                    // then on. On Check your details it is a ticket on top of the page.
                    ZStack(alignment: .top) {
                        // The first row of pills takes a moment to draw. This one is drawn behind the room page while nothing moves, so the
                        // first Next doesn't stop halfway. It can't be seen. Keep it: without it the room page stayed up after Edit (28 Dec).
                        V19Steps(active: 0, done: []) { _ in }
                            .opacity(FoldPart.unseen)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                        V19RoomPage(pick: pick, here: choosing)
                            .modifier(RoomPageRise(choosing: choosing, toForm: shown != V19.check || bar.you, inPlace: nav.opensInPlace))
                            .allowsHitTesting(choosing)
                            .accessibilityHidden(!choosing)
                        V19FoldPage(at: shown == V19.check ? (bar.you ? 0 : FoldPart.end) : shown - 1, choosing: choosing, typing: typing)
                            // Payment comes after it, so it steps aside like any other page.
                            .modifier(V19Turn(on: !bar.paying, side: -1))
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .clipped()
                    // What slides behind the top bar can't be tapped there: a quick second tap on Edit used to land on a pill.
                    .contentShape(Rectangle())
                } else if look.direction == .joined {
                    // Grouped steps: the room page and the steps take turns under the same header.
                    // Both stay built, so Next and Edit are as quick as any other tap.
                    ZStack(alignment: .top) {
                        if stepsReady || choosing {
                            V19RoomPage(pick: pick, here: choosing)
                                .opacity(choosing ? 1 : 0)
                                .animation(choosing ? .easeOut(duration: 0.28).delay(0.12) : .easeOut(duration: 0.12), value: choosing)
                                .allowsHitTesting(choosing)
                                .accessibilityHidden(!choosing)
                        }
                        if stepsReady || !choosing {
                            finalSteps
                                .environment(\.v19OnePage, true)
                                .environment(\.v19RowHeight, V19.fieldHeight)
                                .opacity(choosing ? 0 : 1)
                                .animation(choosing ? .easeOut(duration: 0.12) : .easeOut(duration: 0.32).delay(0.12), value: choosing)
                                .allowsHitTesting(!choosing)
                                .accessibilityHidden(choosing)
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .clipped()
                    // Every step is built ahead, one at a time while they look at the room, so a tap only ever has to show it.
                    // Building holds the screen for a moment, so it waits until the cashback has landed under the price.
                    .task {
                        try? await Task.sleep(for: .seconds(nav.growth == .off ? 3.7 : 4.5))
                        stepsReady = true
                        for s in 2...last where !ready.contains(s) {
                            try? await Task.sleep(for: .milliseconds(120))
                            ready.insert(s)
                        }
                    }
                } else {
                    stepsBody
                }
            }
            .background {
                UnevenRoundedRectangle(topLeadingRadius: final ? 0 : 24, topTrailingRadius: final ? 0 : 24, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: V19.shadowInk.opacity(choosing || final ? 0 : 0.05), radius: 6, y: -2)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .background(alignment: .top) {
            if final {
                V19.top
                    .frame(height: safeTop + 68)
                    .opacity(walled ? 1 : 0)
                    .animation(walled ? .easeOut(duration: 0.32).delay(0.1) : .easeInOut(duration: 0.3), value: walled)
            }
        }
        .background(alignment: .top) {
            Color.clear.frame(height: safeTop + 48 + 40)
                .overlay { Image("StoneHeader").resizable().scaledToFill() }
                .clipped()
                // Choosing the room is one white page, header included. So is every page of the final design.
                .opacity(choosing || final ? 0 : 1)
        }
        .background(GrowPaper())
        .environment(\.inBookSheet, true)
        .environment(\.v10Look, true)
        .environment(guide)
        .environment(keys)
        // The steps wait ready behind each other, so they all share this one bar, drawn on the page right above the keys.
        // Check your details has none.
        .overlay(alignment: .bottom) {
            if typing, !glancing { KeyBarRow(keys: keys).transition(.opacity) }
        }
        // Check your details has nothing to type in, so it holds still if keys from another step are still going down.
        .ignoresSafeArea(glancing ? .keyboard : [], edges: .bottom)
        // While they type, the keyboard covers the bar, so the fields get its room.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            withAnimation(.smooth(duration: 0.25)) { typing = true }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.smooth(duration: 0.25)) { typing = false }
        }
        .onChange(of: shown) { _, s in
            // Whatever they were typing in is on the step they left.
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            ready.insert(s)
            startStep(s)
        }
        // Grouped steps: the step appears once the room is picked, so it starts then.
        .onChange(of: choosing) { _, c in if !c { startStep(shown) } }
        .onAppear { startStep(shown) }
    }

    /// A new step opens on its first empty field. In the newest version nothing is selected until they tap a field.
    func startStep(_ s: Int) {
        guard look.direction != .onePage, !choosing, (2...5).contains(s) || s == 7 else { return }
        guide.current = nil
        turn += 1
        if final { return }
        let now = turn
        // A step that's already built gets its outline as it arrives, not after.
        DispatchQueue.main.asyncAfter(deadline: .now() + (final && ready.contains(s) ? 0.03 : 0.45)) {
            if now == turn, !choosing { guide.enter(section: s - 2) }
        }
    }

    /// Grouped steps. All of them sit in the same place and take turns, under one steps row that never moves.
    var finalSteps: some View {
        ZStack(alignment: .top) {
            ZStack(alignment: .top) { ForEach(2...last, id: \.self) { s in
                if ready.contains(s) || s == shown {
                    stepView(s)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, s <= V19.forms ? V19Steps.height : 0)
                        // Check your details has no fields, so keys never move it.
                        .padding(.bottom, s == V19.check ? V19Footer.check : (typing ? KeyBarRow.height : V19Footer.tray))
                        // Payment comes after Check your details, so that one steps aside for it like any other step.
                        .modifier(V19Turn(on: s == shown && !(s == V19.check && bar.paying), side: s < shown || (s == V19.check && bar.paying) ? -1 : 1))
                        .transition(.asymmetric(insertion: s == shown ? .opacity.animation(.easeOut(duration: 0.3).delay(0.1)) : .identity, removal: .identity))
                }
            } }
            // Coming from the room page the form rises a little. The steps hold still.
            .offset(y: choosing ? 16 : 0)
            // A finished one opens in the sheet and they stay on this page. The others are pages to fill in.
            V19Steps(active: min(shown, V19.forms) - 2, done: nav.done) { i in nav.done.contains(i + 2) ? nav.edit(i + 2) : nav.goSheet(i + 2) }
                .opacity(shown <= V19.forms ? 1 : 0)
                .animation(shown <= V19.forms ? .easeOut(duration: 0.3).delay(0.08) : .easeOut(duration: 0.1), value: shown <= V19.forms)
                .allowsHitTesting(shown <= V19.forms)
                .accessibilityHidden(shown > V19.forms)
        }
    }

    @ViewBuilder var stepsBody: some View {
                if shown <= V19.forms {
                    V19Tabs(active: shown - 2, reached: nav.v19Reached) { i in nav.goSheet(i + 2) }
                        .transition(.opacity)
                } else {
                    // Check and Payment put their titles on the same line.
                    Color.clear.frame(height: roomFirst && shown == V19.steps ? 8 : 12)
                }
                ZStack(alignment: .top) {
                    stepView(shown)
                        .id(shown)
                        .transition(.asymmetric(
                            insertion: .offset(x: nav.sheetForward ? 40 : -40).combined(with: .opacity),
                            removal: .offset(x: nav.sheetForward ? -40 : 40).combined(with: .opacity)))
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .clipped()
                .padding(.bottom, typing && !glancing ? KeyBarRow.height : V19Footer.clear(pay: shown == V19.steps))
    }

    /// Grouped fields, still picking the room on its own page.
    var choosing: Bool { look.direction.groupsFields && step == 1 }
    /// The room can be changed until paying: not on the Payment page, nor on the long page's payment part.
    var canEditRoom: Bool {
        let paying = step == V19.steps || (look.direction == .onePage && step > 1 && bar.section >= V19.steps - 2)
        return !choosing && !paying && !glancing
    }
    var roomFirst: Bool { look.direction.groupsFields }
    var navTitle: String {
        if choosing { return "Choose your room" }
        // Only the property. The room is on Check your details.
        if final { return booking.propertyName.components(separatedBy: ",")[0] }
        return roomFirst ? booking.room : booking.propertyName
    }
    /// After the room is picked, every page keeps the stay in sight: move in, move out and how long.
    var navLine: String {
        if final && !choosing { return "\(booking.moveIn) – \(booking.moveOut) · \(booking.weeks) weeks" }
        return choosing ? booking.propertyName : "\(roomFirst ? booking.propertyName : booking.room) · \(booking.moveIn) – \(booking.moveOut)"
    }

    var nav48: some View {
        HStack(spacing: 0) {
            // Back to the property page. The older designs' payment step goes back to the details instead.
            Button {
                Haptics.tap()
                if step == V19.steps { nav.goSheet(6) } else if final, !choosing || !nav.done.isDisjoint(with: 2...V19.forms) { bar.ask() } else { nav.closeSheet() }
            } label: {
                Pika("back", 24, line: 2)
                    .foregroundStyle(V19.ink)
                    // The arrow itself is 6 wide in the middle of its box, 4 from the edge of the page's margin.
                    .padding(.leading, final ? -5 : 0)
                    .frame(width: final ? 28 : 44, height: 44, alignment: final ? .leading : .center)
                    .contentShape(Rectangle().inset(by: final ? -12 : 0))
            }
            .buttonStyle(PressStyle())
            // The payment gateway is someone else's page, so our top bar goes.
            .opacity(bar.paying ? 0 : 1)
            .animation(.easeOut(duration: bar.paying ? 0.1 : 0.28), value: bar.paying)
            .disabled(bar.paying)
            .accessibilityHidden(bar.paying)
            .accessibilityLabel(step == V19.steps ? "Back to your details" : "Back to the property")
            VStack(spacing: final ? 4 : 0) {
                // Grouped fields: the room leads and the property sits under it. Separate fields: the other way round.
                ZStack {
                    if final && !choosing {
                        // A name too long for one line goes on two, so it is never cut off.
                        ViewThatFits(in: .horizontal) {
                            Text(navTitle).frame(height: Sauce.line(14))
                            Text(navTitle).lineLimit(2).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        }
                        .id(navTitle)
                        .transition(V19.lineSwap)
                    } else {
                        Text(navTitle)
                            .id(navTitle)
                            .transition(V19.lineSwap)
                            .frame(height: Sauce.line(14))
                    }
                }
                .font(.sauce(size: 14, weight: .semibold)).foregroundStyle(final ? V19.heading : V19.ink)
                .lineLimit(1)
                ZStack {
                    Text(navLine)
                        .id(navLine)
                        .transition(V19.lineSwap)
                }
                .font(.sauce(size: 12)).foregroundStyle(walled ? V19.value : V19.grey)
                .lineLimit(1).minimumScaleFactor(0.8)
                .frame(height: Sauce.line(12))
            }
            .padding(.leading, final ? 8 : 0)
            .padding(.trailing, final ? 1 : 0)
            .frame(maxWidth: .infinity)
            .opacity(glancing ? 0 : 1)
            .animation(glancing ? .easeOut(duration: 0.12) : .easeOut(duration: 0.28).delay(0.1), value: glancing)
            .accessibilityHidden(glancing)
            Button { Haptics.tap(); nav.goSheet(1) } label: {
                Text("Edit")
                    .font(.sauce(size: 14, weight: .semibold)).foregroundStyle(final ? V19.link : V19.ink)
                    .fixedSize()
                    .padding(.trailing, final ? 4 : 0)
                    .frame(width: 36, height: 44, alignment: final ? .trailing : .center)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .opacity(canEditRoom ? 1 : 0)
            .disabled(!canEditRoom)
            .accessibilityHidden(!canEditRoom)
            .animation(.easeOut(duration: 0.2), value: canEditRoom)
        }
        .padding(.leading, final ? 16 : 8)
        .padding(.trailing, 16)
        .frame(height: final ? 68 : 48)
        // Over the pills the bar is 76 high. The 8 extra belong to the pills, so nothing on the page moves; only the words sit 4 lower.
        .offset(y: walled ? V19Steps.lead / 2 : 0)
        .animation(.smooth(duration: 0.32), value: walled)
        .overlay { pageTitle("Check your details", on: glancing && !bar.paying) }
    }

    /// One title clears before the next one comes, in the same place.
    func pageTitle(_ text: String, on: Bool) -> some View {
        Text(text).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.heading)
            .opacity(on ? 1 : 0)
            .offset(y: on ? 0 : 6)
            .animation(on ? .easeOut(duration: 0.3).delay(0.1) : .easeOut(duration: 0.1), value: on)
            .allowsHitTesting(false)
            .accessibilityHidden(!on)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder func stepView(_ s: Int) -> some View {
        switch s {
        case 2: PassportView(edit: false)
        case 3: StudiesView(edit: false)
        case 4: EmergencyView(edit: false)
        case 5: GuarantorView(edit: false)
        case 6: if final { V19Glance() } else { V19CheckStep(showTerms: $showTerms) }
        default: V19Payment(showTerms: $showTerms)
        }
    }
}

/// Steps take turns: the one they leave clears first, then the next settles in from the side it comes from,
/// so two pages' words are never on screen together. A quick second tap picks up from wherever it is.
struct V19Turn: ViewModifier {
    let on: Bool
    let side: CGFloat
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .animation(on ? .easeOut(duration: 0.28).delay(0.08) : .easeOut(duration: 0.1), value: on)
            .offset(x: on || reduceMotion ? 0 : 20 * side)
            .animation(on ? .smooth(duration: 0.42).delay(0.06) : .linear(duration: 0.01).delay(0.16), value: on)
            .allowsHitTesting(on)
            .accessibilityHidden(!on)
    }
}

/// Something that opens on the page they're on: each part fades in with a small rise, a beat after the one above it.
/// It leaves with a quick fade, and only goes back down once it can't be seen.
struct V19Arrive: ViewModifier {
    let on: Bool
    var order = 0
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    func body(content: Content) -> some View {
        let wait = 0.05 + Double(order) * 0.05
        content
            .opacity(on ? 1 : 0)
            .animation(on ? .easeOut(duration: 0.34).delay(wait) : .easeOut(duration: 0.14), value: on)
            .offset(y: on || reduceMotion ? 0 : 16)
            .animation(on ? .smooth(duration: 0.5).delay(wait) : .linear(duration: 0.01).delay(0.16), value: on)
    }
}

// MARK: - Step pills: Details · Study · Emergency · Guarantor

struct V19Tabs: View {
    let active: Int
    let reached: Int
    let go: (Int) -> Void
    @Namespace var ns

    func done(_ i: Int) -> Bool { i != active && (i < active || i + 2 <= reached) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(V19.tabs.indices, id: \.self) { i in
                        Button { Haptics.tap(); go(i) } label: {
                            Text(V19.tabs[i])
                                .font(.sauce(size: 14, weight: i == active ? .semibold : .medium))
                                .foregroundStyle(i == active || done(i) ? V19.ink : V19.muted)
                                .padding(.horizontal, 14)
                                .frame(height: 32)
                                .background {
                                    if i == active {
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(Color.white)
                                            .shadow(color: V19.shadowInk.opacity(0.10), radius: 2, y: 1)
                                            .matchedGeometryEffect(id: "highlight", in: ns)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .allowsHitTesting(done(i))
                        .id(i)
                    }
                }
                .padding(4)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .onAppear { proxy.scrollTo(active, anchor: .center) }
            .onChange(of: active) { _, a in
                withAnimation(V19.spring) { proxy.scrollTo(a, anchor: .center) }
            }
        }
        .frame(height: 40)
        .background(V19.track, in: Capsule())
        .clipShape(Capsule())
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }
}

// MARK: - Steps (final design)

/// Five outlined pills on a slab of frosted glass under the top bar. In front, what they typed in the enquiry form: green from
/// the start, and a tap opens it to change. Then the four forms. The one they're on has the bold name, finished ones turn green,
/// and the ones still to fill in are dashed. The row slides by itself, so the one they are on is always in view.
/// They are only for getting around: how far they are is on the bar at the bottom.
struct V19Steps: View {
    /// The last 8 of the bar above, then 14, the pills, 14.
    static let lead: CGFloat = 8
    static let row: CGFloat = 68
    static let height: CGFloat = lead + row
    static let gap: CGFloat = 6
    /// The one in front, at place -1. It has no page of its own: its details open in a sheet over the page they are on.
    static let you = "Personal"
    static func name(_ i: Int) -> String { i < 0 ? you : V19.tabs[i] }
    /// Each name in its heavier weight and 14 on both sides, so a pill never changes size when it becomes the current one.
    static let widths: [Int: CGFloat] = Dictionary(uniqueKeysWithValues: (-1..<V19.tabs.count).map { i in
        (i, ceil((name(i) as NSString).size(withAttributes: [.font: Sauce.ui(14, .semibold)]).width) + 28)
    })
    @Environment(Booking.self) private var booking
    @Environment(Nav.self) private var nav
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// -1 when they're on none of them.
    let active: Int
    /// Finished steps, as step numbers in the flow (Application is 2).
    let done: Set<Int>
    let go: (Int) -> Void

    var body: some View {
        ScrollViewReader { row in
            ScrollView(.horizontal) {
                HStack(spacing: Self.gap) {
                    ForEach(-1..<V19.tabs.count, id: \.self) { i in pill(i).id(i) }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .onAppear { if active >= 0 { row.scrollTo(active, anchor: .center) } }
            .onChange(of: active) { _, a in
                guard a >= 0 else { return }
                withAnimation(reduceMotion ? nil : .smooth(duration: 0.42)) { row.scrollTo(a, anchor: .center) }
            }
        }
        .frame(height: Self.row)
        // The form scrolls away under it.
        .background { V19Glass() }
        .padding(.top, Self.lead)
        .background(alignment: .top) { V19.top.frame(height: Self.lead) }
        // The softest shade right under it sets it apart from the form. Short, and never a line.
        .overlay(alignment: .bottom) {
            LinearGradient(stops: [.init(color: V19Glass.cool.opacity(0.026), location: 0), .init(color: V19Glass.cool.opacity(0.01), location: 0.5),
                                   .init(color: V19Glass.cool.opacity(0), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 6).offset(y: 6)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func pill(_ i: Int) -> some View {
        let on = i >= 0 && i == active
        let finished = !on && (i < 0 ? LiveRules.misses(0, booking).isEmpty : done.contains(i + 2))
        return Button { tap(i, on: on) } label: {
            ZStack {
                // The part they are on: Amber red words, and a soft red outline.
                Text(Self.name(i)).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.brand).opacity(on ? 1 : 0)
                Text(Self.name(i)).font(.sauce(size: 14, weight: .medium))
                    .foregroundStyle(finished ? V19.heading : Color(hex: 0x6F7785)).opacity(on ? 0 : 1)
            }
            .lineLimit(1).fixedSize()
            .frame(width: Self.widths[i], height: 40)
        }
        .buttonStyle(StepPill(on: on, done: finished))
        .animation(.easeOut(duration: 0.24), value: on)
        .animation(.easeOut(duration: 0.24), value: finished)
        .accessibilityLabel(i < 0 ? "Your personal details" : "Step \(i + 1), \(V19.tabs[i])")
        .accessibilityValue(finished ? "Done" : "")
        .accessibilityHint(i < 0 ? "Opens them to change" : "")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func tap(_ i: Int, on: Bool) {
        guard !on else { return }
        Haptics.tap()
        guard i < 0 else { go(i); return }
        // The keys go first, so the sheet doesn't rise on top of them.
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        nav.enquirySheet = true
    }

}

/// What the step pills sit on: a very pale, cool grey that runs from edge to edge. A thin white line along the top and the bottom, and the
/// faintest shade inside the top and the sides.
struct V19Glass: View {
    /// Its shades are a cool blue grey.
    static let cool = Color(hex: 0x283A6E)
    private static func at(_ y: CGFloat, _ hex: UInt32) -> Gradient.Stop { .init(color: Color(hex: hex), location: y) }
    private static let light: [Gradient.Stop] = [
        at(0, 0xFFFFFF), at(0.022, 0xFDFDFF), at(0.051, 0xF7F8FC), at(0.103, 0xF4F5F9), at(0.169, 0xF3F4F8), at(0.221, 0xF5F6FA), at(0.294, 0xF7F8FC),
        at(0.868, 0xF7F8FC), at(0.926, 0xF9FAFE), at(0.971, 0xFCFDFE), at(0.985, 0xFFFFFF), at(1, 0xFFFFFF)
    ]
    private static let sides: [Gradient.Stop] = [
        .init(color: cool.opacity(0.02), location: 0), .init(color: cool.opacity(0.02), location: 0.013), .init(color: cool.opacity(0), location: 0.031),
        .init(color: cool.opacity(0), location: 0.969), .init(color: cool.opacity(0.02), location: 0.987), .init(color: cool.opacity(0.02), location: 1)
    ]

    var body: some View {
        LinearGradient(stops: Self.light, startPoint: .top, endPoint: .bottom)
            .overlay { LinearGradient(stops: Self.sides, startPoint: .leading, endPoint: .trailing) }
            .overlay(alignment: .top) { Color.white.frame(height: 1.5) }
            .frame(height: V19Steps.row)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Resting: white, just off the page. Pressed: pushed in, a shade darker. The buttons on the room card.
struct RaisedButton: View {
    let down: Bool
    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 10, style: .continuous) }
    var body: some View {
        ZStack {
            shape.fill(.white)
                .shadow(color: V19.ink.opacity(0.12), radius: 1.5, y: 1)
                .overlay { shape.strokeBorder(V19.ink.opacity(0.12), lineWidth: 0.5) }
                .opacity(down ? 0 : 1)
            PushedIn().opacity(down ? 1 : 0)
        }
    }
}

/// Pushed in: an open button on the room card, and the pill of the part they are on. The shade is
/// deepest just under the top edge and softer down the sides, the middle is the lightest, and a thin
/// line of light runs under it.
struct PushedIn: View {
    private static let floor = LinearGradient(stops: [
        .init(color: Color(hex: 0xF5F7FA), location: 0), .init(color: Color(hex: 0xF6F8FB), location: 0.225),
        .init(color: Color(hex: 0xF8F9FC), location: 0.45), .init(color: Color(hex: 0xF4F6F9), location: 0.7),
        .init(color: Color(hex: 0xF4F6F9), location: 0.85), .init(color: Color(hex: 0xF6F8FB), location: 1)
    ], startPoint: .top, endPoint: .bottom)
    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 10, style: .continuous) }
    var body: some View {
        shape
            .fill(Self.floor
                .shadow(.inner(color: V19.ink.opacity(0.10), radius: 2, y: 2))
                .shadow(.inner(color: V19.ink.opacity(0.13), radius: 4.5, y: 4)))
            .shadow(color: .white, radius: 0.25, y: 1)
            .shadow(color: Color(hex: 0x283A6E).opacity(0.07), radius: 2, y: 2)
            .shadow(color: V19.ink.opacity(0.07), radius: 0.5, y: -0.5)
    }
}

/// A calm dashed outline. The dashes are all the same length, also where the line meets itself.
struct DashedPill: View {
    var body: some View {
        GeometryReader { g in
            let r = StepPill.radius - 0.5
            let around = 2 * (g.size.width + g.size.height - 2) - (8 - 2 * .pi) * r
            let one = around / max(1, (around / 9).rounded())
            StepPill.shape.strokeBorder(Color(hex: 0xD3D8DF), style: StrokeStyle(lineWidth: 1, dash: [one * 5 / 9, one * 4 / 9]))
        }
    }
}

struct StepPill: ButtonStyle {
    /// The same box shape as the buttons on the room card, which are as high.
    static let radius: CGFloat = 10
    static var shape: RoundedRectangle { RoundedRectangle(cornerRadius: radius, style: .circular) }
    let on: Bool
    /// Filled in: a grey outline. Until then it is dashed.
    let done: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                ZStack {
                    Self.shape.fill(.white).opacity(configuration.isPressed ? 0 : 1)
                    Self.shape.strokeBorder(Color(hex: 0xB9C0CB), lineWidth: 1).opacity(done && !on && !configuration.isPressed ? 1 : 0)
                    DashedPill().opacity(done || on || configuration.isPressed ? 0 : 1)
                    // Under the finger only: the same pushed-in look as Move in and Stay.
                    PushedIn().opacity(configuration.isPressed ? 1 : 0)
                    Self.shape.strokeBorder(Color(hex: 0xF5A9B5), lineWidth: 1).opacity(on ? 1 : 0)
                }
            }
            .animation(.easeOut(duration: configuration.isPressed ? 0.1 : 0.24), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.24), value: on)
            .animation(.easeOut(duration: 0.24), value: done)
            // 48 to tap, and no dead gaps between them.
            .contentShape(Rectangle().inset(by: -4))
    }
}

// MARK: - Footer: cashback, gradient progress, price + button

struct V19Footer: View {
    /// Bar 2, button row 72. The progress bar is the flat top edge, and nothing here ever moves.
    static let tray: CGFloat = 74
    /// The long page: bar 2, and one row of 48 with the price and the saving. The button floats 16 above it.
    static let slim: CGFloat = 50
    /// The green cashback strip that sits right on the progress bar.
    static let strip: CGFloat = 44
    /// What a page keeps clear at the bottom. Paying has no price to put the cashback under, so its strip stays up.
    static func clear(pay: Bool) -> CGFloat { pay ? tray + strip : tray }
    /// The offers strip on Check your details, and what that page keeps clear.
    static let offers: CGFloat = 40
    static let check: CGFloat = tray + offers
    let fraction: CGFloat
    /// Off once the forms are done.
    var showsProgress = true
    let price: String
    /// Final: the price is for the whole stay, so it says how many weeks. Older versions show it per week.
    var weeks: Int?
    /// Final, on every step of the form: a small arrow beside the price opens how it adds up.
    var adds = false
    let label: String
    var pay = false
    /// The final Check your details: what they pay now, and their offers on top.
    var checking = false
    /// The long page: the button floats, with an arrow that says which way it goes.
    var floats = false
    var down = true
    /// Nothing is left to fill in: the floating button opens and says where it goes.
    var named = false
    let action: () -> Void
    @Environment(Nav.self) var nav
    @Environment(V19Bar.self) var bar
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(\.v19Final) var final
    @Environment(Booking.self) var booking
    @State var cashback = V19Cashback.Phase.waiting
    var payNow: String { booking.dueToday }

    /// Up while the message plays, then down into the bar. On the pay button it comes back up and stays.
    var stripUp: Bool { !checking && !floats && (cashback == .rolling || (pay && cashback == .settled)) }
    /// The words that leave are gone before the others arrive, so they never overlap.
    func fade(in entering: Bool) -> Animation { entering ? .easeOut(duration: 0.28).delay(0.12) : .easeOut(duration: 0.1) }
    /// 0 up on the strip, 1 down under the price.
    var drop: CGFloat { cashback == .settled && !pay ? 1 : 0 }

    var body: some View {
        VStack(spacing: 0) {
            V19Progress(fraction: nav.growth == .waiting ? 0 : fraction).opacity(showsProgress ? 1 : 0)
            ZStack {
                if pay {
                    button(fullWidth: true).transition(.opacity)
                } else {
                    HStack(spacing: final ? 8 : 12) {
                        ZStack(alignment: .leading) {
                            priceLines
                                .opacity(checking ? 0 : 1)
                                .animation(fade(in: !checking), value: checking)
                                .accessibilityHidden(checking)
                            if final {
                                payable
                                    .opacity(checking ? 1 : 0)
                                    .animation(fade(in: checking), value: checking)
                                    .allowsHitTesting(checking)
                                    .accessibilityHidden(!checking)
                            }
                        }
                        Spacer(minLength: 0)
                        if final {
                            Color.clear.frame(width: 152, height: 48)
                        } else {
                            button(fullWidth: false)
                                // LeadGrowButton lands exactly here, then hands over.
                                .modifier(GrowSwap(shows: { $0 == .off }))
                        }
                    }
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, V19.side(final))
            .frame(height: floats ? Self.slim - 2 : 72)
        }
        .background {
            Rectangle()
                .fill(Color.white)
                .modifier(V19BarShadow())
                .overlay(alignment: .topTrailing) {
                    // The long page: the saving sits at the end of the row. It never travels there; one goes, then the other comes.
                    if final {
                        V19Offer.sticker
                            .padding(.trailing, V19.side(final)).padding(.top, 16)
                            .opacity(floats ? 1 : 0)
                            .animation(floats ? .easeOut(duration: 0.28).delay(0.3) : .easeOut(duration: 0.1), value: floats)
                            .accessibilityHidden(true)
                    }
                }
                .overlay(alignment: .topLeading) {
                    // Where the offer lands: under the price, and always behind the button.
                    V19Offer(drop: drop, phase: cashback, side: V19.side(final), inBar: true, tag: final)
                        .animation(V19Cashback.down, value: drop)
                        .opacity(checking || floats ? 0 : 1)
                        .animation(fade(in: !(checking || floats)), value: checking || floats)
                        .accessibilityHidden(true)
                }
                .ignoresSafeArea(edges: .bottom)
        }
        .background(alignment: .top) {
            // The page fades out behind the floating button.
            if final {
                LinearGradient(stops: [.init(color: .white.opacity(0), location: 0), .init(color: .white.opacity(0.94), location: 0.62),
                                       .init(color: .white, location: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 92).offset(y: -92)
                    .opacity(floats ? 1 : 0)
                    .animation(.easeOut(duration: 0.3), value: floats)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .top) {
            // Slides inside its own window, so it goes down into the bar without ever covering the button.
            V19Cashback(phase: cashback, drop: drop, up: stripUp, side: V19.side(final), tag: final)
                .frame(height: Self.strip)
                .offset(y: -Self.strip)
                .accessibilityHidden(!stripUp)
                .allowsHitTesting(false)
                .opacity(checking || floats ? 0 : 1)
                .animation(fade(in: !(checking || floats)), value: checking || floats)
        }
        .overlay(alignment: .top) {
            if final { V19OffersStrip(up: checking, deal: bar.offer) { bar.rise(.offers) }.offset(y: -Self.offers) }
        }
        .overlay(alignment: .bottomTrailing) {
            // One button all the way: in the bar for the room, over the page for the form, and back in the bar to pay.
            if final, !pay {
                button(fullWidth: false)
                    .overlay { V19EdgeOnce(plays: floats && named) }
                    // LeadGrowButton lands exactly here, then hands over.
                    .modifier(GrowSwap(shows: { $0 == .off }))
                    .offset(x: floats ? 16 - (UIScreen.main.bounds.width - wide) / 2 : 0)
                    .padding(.trailing, 16)
                    .padding(.bottom, floats ? Self.slim - 2 + 16 : 12)
            }
        }
        .animation(reduceMotion ? nil : FoldPart.move, value: wide)
        .onAppear(perform: showCashback)
        .onChange(of: stripUp, initial: true) { _, up in bar.stripUp = up }
        // On to the form before the message has played: it is just there.
        .onChange(of: floats) { _, f in if f { cashback = .settled } }
    }

    /// As wide as the button is: fixed in the bar, a small box with only the arrow when it floats.
    var wide: CGFloat { floats ? (named ? Self.open : 48) : final ? 152 : 160 }
    static let checkWords = "Check your details"
    /// As long as its words need: 20, the words, 8, the arrow, 16.
    static let open: CGFloat = ((checkWords as NSString).size(withAttributes: [.font: Sauce.ui(14, .semibold)]).width + 64).rounded(.up)

    /// The price, then the offer under it once the strip has gone down.
    var priceLines: some View {
        let landed = cashback == .settled
        return Button { Haptics.tap(); bar.breakdown() } label: { HStack(spacing: 4) { (Text(price).font(.sauce(size: final ? 18 : 16, weight: .semibold)).foregroundStyle(V19.ink)
                + Text(weeks.map { " for \($0) weeks" } ?? "/week").font(.sauce(size: 14)).foregroundStyle(V19.grey))
            .monospacedDigit()
            .lineLimit(1).minimumScaleFactor(0.85)
            // Only the digits that change roll over.
            .contentTransition(.numericText())
            .animation(.smooth(duration: 0.35), value: price)
            if final {
                Pika("chevron-down", 16).foregroundStyle(V19.value)
                    .opacity(adds ? 1 : 0)
                    .animation(.easeOut(duration: 0.2), value: adds)
                    .accessibilityHidden(true)
            }
            }
            .frame(height: 24)
            // The whole line takes the tap, and the saving under it too.
            .contentShape(Rectangle().inset(by: -12))
            }
            .buttonStyle(QuietPress())
            .allowsHitTesting(adds)
            .accessibilityRemoveTraits(adds ? [] : .isButton)
            // Price 24, gap 4, tag 20: together as tall as the button beside them.
            .offset(y: landed && !floats ? (final ? -12 : -8) : 0)
            .animation(V19Cashback.down, value: landed)
            .accessibilityHint(adds ? "Opens the price breakdown" : landed ? V19Cashback.words(tag: final) : "")
    }

    /// What they pay today. A tap scrolls the page down to how it adds up.
    var payable: some View {
        Button { Haptics.tap(); bar.priceTick += 1 } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(payNow).font(.sauce(size: 18, weight: .semibold)).monospacedDigit().frame(height: Sauce.line(18))
                Text("Price breakdown").font(.sauce(size: 12, weight: .semibold)).foregroundStyle(V19.link).frame(height: Sauce.line(12))
            }
            .foregroundStyle(V19.ink)
            .fixedSize()
            .contentShape(Rectangle().inset(by: -10))
        }
        .buttonStyle(QuietPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Payable now, \(payNow)")
        .accessibilityHint("Scrolls to the price breakdown")
        .accessibilityAddTraits(.isButton)
    }

    /// Once each time the bookform opens: the strip rises off the progress bar, the coin rolls in and the words
    /// follow it one by one, then the whole offer glides down and settles under the price.
    func showCashback() {
        guard cashback == .waiting else { return }
        if reduceMotion { cashback = .settled; return }
        // Coming from the enquiry, the page first has to grow into place.
        let start = nav.growth != .off ? Nav.sentHold + 0.9 : (nav.opensInPlace ? 1.0 : 0.8)
        bar.opened = Date().addingTimeInterval(max(start - 1, 0))
        if floats { cashback = .settled; return }
        DispatchQueue.main.asyncAfter(deadline: .now() + start) {
            if cashback == .waiting { cashback = .rolling }
        }
        // It comes in unhurried, then goes down as soon as the last word has landed, with no wait in between.
        DispatchQueue.main.asyncAfter(deadline: .now() + start + 1.65) {
            cashback = .settled
        }
    }

    func button(fullWidth: Bool) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if pay, !final { Image(systemName: "lock.fill").font(.system(size: 14, weight: .semibold)) }
                // One label goes before the next one comes, so the words never sit on top of each other.
                ZStack {
                    // The arrow turns by itself when the way changes; the button stays where it is. It is always there, so it keeps
                    // to the middle while the button changes size.
                    if final {
                        Text(Self.checkWords).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink).fixedSize()
                            .offset(x: -12)
                            .opacity(floats && named ? 1 : 0)
                            .animation(fade(in: floats && named), value: floats && named)
                    }
                    V19Arrow()
                        .animation(reduceMotion ? nil : .smooth(duration: 0.35)) { $0.rotationEffect(.degrees(down ? 0 : 180)) }
                        .animation(fade(in: floats)) { $0.opacity(floats ? 1 : 0) }
                        .offset(x: floats && named ? Self.open / 2 - 26 : 0)
                    if !floats {
                        Text(label).font(.sauce(size: 16, weight: .semibold)).monospacedDigit().fixedSize()
                            .foregroundStyle(.white)
                            .id(label)
                            // Checking comes back from the small box, which has to grow first.
                            .transition(.asymmetric(insertion: .opacity.animation(checking ? .easeOut(duration: 0.26).delay(0.26) : fade(in: true)),
                                                    removal: .opacity.animation(fade(in: false))))
                    }
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(width: fullWidth ? nil : wide, height: 48)
            // The words that come in are placed in the button as it is at that moment, not in the size it is going to be.
            .geometryGroup()
        }
        .buttonStyle(V19Main(floats: floats, glow: !final))
        .accessibilityLabel(floats && label != "Fill what’s left" ? "Save and go to \(label)" : label)
    }
}

/// The main button. In the bar it is the pink one. While it floats over the long page it steps back: white, raised, and
/// pushed in under the finger, like Move in and Stay on the room card.
struct V19Main: ButtonStyle {
    let floats: Bool
    /// The pink glow of the older versions.
    let glow: Bool
    func makeBody(configuration: Configuration) -> some View {
        let press = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: floats ? 10 : 8, style: .continuous)
        configuration.label
            .background {
                ZStack {
                    shape.fill(.white)
                        .shadow(color: V19.ink.opacity(press ? 0 : 0.10), radius: 6, y: 4)
                        .shadow(color: V19.ink.opacity(press ? 0 : 0.10), radius: 1.5, y: 1)
                        .overlay { shape.strokeBorder(V19.ink.opacity(0.14), lineWidth: 0.5) }
                        .overlay { PushedIn().opacity(press ? 1 : 0) }
                        .opacity(floats ? 1 : 0)
                    shape.fill(V19.cta)
                        .shadow(color: Color(hex: 0xE53863).opacity(glow ? 0.24 : 0), radius: 8, y: 4)
                        .opacity(floats ? 0 : 1)
                }
            }
            .contentShape(Rectangle())
            .scaleEffect(press && !floats ? 0.97 : 1)
            .opacity(press && !floats ? 0.88 : 1)
            .animation(.easeOut(duration: 0.12), value: press)
    }
}

/// The arrow on the floating button, pointing down.
struct V19Arrow: View {
    var body: some View {
        Pika("arrow-down", 20, line: 2).foregroundStyle(V19.ink)
        .accessibilityHidden(true)
    }
}

/// "Save up to £400" on a pale green strip that sits on the progress bar. The coin rolls in from the left and the
/// words follow it. Then the words go down behind the bar and come out under the price as a small green tag, without the coin.
struct V19Cashback: View {
    enum Phase { case waiting, rolling, settled }
    static let message = "Up to £400 cashback"
    static let saving = "Save up to £400"
    static func words(tag: Bool) -> String { tag ? saving : message }
    static let green = Color(hex: 0x0E9F6E)
    /// The way down under the price: sets off gently, glides and settles. The strip, the offer, the price and the
    /// room types button all use it, so they go down as one.
    static let down = Animation.timingCurve(0.45, 0, 0.35, 1, duration: 0.8)
    let phase: Phase
    let drop: CGFloat
    let up: Bool
    let side: CGFloat
    var tag = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                .fill(V19.okSoft)
                .frame(height: V19Footer.strip)
                .offset(y: up ? 0 : V19Footer.strip + 2)
                .animation(up ? .timingCurve(0.32, 0.72, 0, 1, duration: 0.6) : Self.down, value: up)
            V19Offer(drop: drop, phase: phase, side: side, inBar: false, tag: tag)
                .animation(Self.down, value: drop)
        }
        .frame(height: V19Footer.strip, alignment: .top)
        // Fades over the last few points, so nothing is ever sliced in half on its way down.
        .mask {
            VStack(spacing: 0) {
                Color.black
                LinearGradient(colors: [.black, .black.opacity(drop > 0 ? 0 : 1)], startPoint: .top, endPoint: .bottom).frame(height: 6)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.words(tag: tag))
    }
}

/// The words, anywhere between the strip and the space under the price, and the coin beside them on the strip.
/// The strip and the bar each draw the words, moving as one, so it looks like a single thing passing behind the bar.
struct V19Offer: View, Animatable {
    var drop: CGFloat
    let phase: V19Cashback.Phase
    let side: CGFloat
    let inBar: Bool
    /// Final: under the price the words sit in a light green tag.
    var tag = false
    nonisolated var animatableData: CGFloat { get { drop } set { drop = newValue } }

    struct Line {
        let words: [String], width: CGFloat
        init(_ s: String) { words = s.split(separator: " ").map(String.init); width = V19Offer.width(s) }
    }
    static let plain = Line(V19Cashback.message)
    static let saving = Line(V19Cashback.saving)
    static let tagInset: CGFloat = 8
    static let font = Sauce.ui(14, .medium)
    static func width(_ s: String) -> CGFloat { (s as NSString).size(withAttributes: [.font: font]).width }
    static let space = width(" ")

    /// The saving as a light green tag.
    static var sticker: some View {
        Text(V19Cashback.saving).font(.sauce(size: 12, weight: .medium)).foregroundStyle(V19Cashback.green)
            .fixedSize()
            .padding(.horizontal, tagInset)
            .frame(height: 20)
            .background(V19.okSoft, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    static func ease(_ x: CGFloat) -> CGFloat { let c = min(max(x, 0), 1); return c * c * (3 - 2 * c) }

    var body: some View {
        GeometryReader { g in
            let line = tag ? Self.saving : Self.plain
            let start = ((g.size.width - 28 - 8 - line.width) / 2).rounded()
            let across = Self.ease(drop / 0.88)
            // Under the price it only settles the last few points, so it never crosses the price on the way.
            let landing = Self.ease((drop - 0.55) / 0.45)
            let y = inBar ? 50 - 8 * (1 - landing) : 22 + 72 * drop
            let words = start + 36 + (side + (tag ? Self.tagInset : 0) - start - 36) * across
            let shown = phase != .waiting
            ZStack(alignment: .topLeading) {
                V19Coin()
                    .modifier(V19Rolling(progress: shown ? 1 : 0, distance: start + 34))
                    .animation(phase == .rolling ? .timingCurve(0.3, 0.6, 0.2, 1, duration: 1.25).delay(0.22) : nil, value: shown)
                    // The coin belongs to the strip. It is gone as soon as the words set off, and never shows under the price.
                    .opacity(inBar ? 0 : 1 - Self.ease(drop / 0.3))
                    .position(x: words - 22, y: y)
                if tag && inBar {
                    // It comes up in its own place, settling the last few points the way the strip went.
                    Self.sticker
                        .offset(x: side, y: 42 - 4 * (1 - landing))
                } else {
                HStack(spacing: Self.space) {
                    ForEach(Array(line.words.enumerated()), id: \.offset) { i, word in
                        Text(word).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19Cashback.green)
                            .fixedSize()
                            .opacity(shown ? 1 : 0)
                            .offset(x: shown ? 0 : -5)
                            .animation(phase == .rolling ? .smooth(duration: 0.54).delay(0.85 + Double(i) * 0.07) : nil, value: shown)
                    }
                }
                .frame(width: line.width, height: 20, alignment: .leading)
                .scaleEffect(1 - 0.1429 * across, anchor: .leading)
                .offset(x: words, y: y - 10)
                }
            }
            .opacity(inBar ? landing : 1)
        }
        .frame(height: V19Footer.tray)
        .allowsHitTesting(false)
    }
}

/// Travels and turns together, the way a coin rolls: one full turn for each time round its edge.
struct V19Rolling: ViewModifier, Animatable {
    var progress: CGFloat
    let distance: CGFloat
    nonisolated var animatableData: CGFloat { get { progress } set { progress = newValue } }
    func body(content: Content) -> some View {
        let left = (1 - progress) * distance
        content.rotationEffect(.radians(-Double(left / 14))).offset(x: -left)
    }
}

/// A gold coin with a house on it. No currency sign, so it works for every property and every country.
struct V19Coin: View {
    var body: some View {
        Image("HouseCoin").resizable().scaledToFit().frame(width: 28, height: 28)
    }
}

/// 2 high, in five steps: the room, then the four parts of the form. The pink runs across the ones they have reached, and it glides on to
/// the next one, or back. No shine, no pulse, no refill.
struct V19Progress: View {
    let fraction: CGFloat
    static let steps = 5
    static let gap: CGFloat = 5

    var body: some View {
        GeometryReader { g in
            let one = (g.size.width - Self.gap * CGFloat(Self.steps - 1)) / CGFloat(Self.steps)
            let reached = (fraction * CGFloat(Self.steps)).rounded()
            let filled = reached < 1 ? 0 : reached * one + (reached - 1) * Self.gap
            ZStack(alignment: .leading) {
                Color(hex: 0xE1E4E9)
                LinearGradient(stops: [.init(color: Color(hex: 0xFFB3C1), location: 0),
                                       .init(color: Color(hex: 0xFF5779), location: 0.55),
                                       .init(color: Color(hex: 0xE53863), location: 1)],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: filled)
                    .animation(.smooth(duration: 0.6), value: filled)
            }
            .mask(alignment: .leading) {
                HStack(spacing: Self.gap) {
                    ForEach(0..<Self.steps, id: \.self) { _ in RoundedRectangle(cornerRadius: 1).frame(width: one) }
                }
            }
        }
        .frame(height: 2)
    }
}

// MARK: - Room sheet

struct V19RoomSheet: View {
    @Environment(Nav.self) var nav
    let pick: (RoomType) -> Void
    @State var drag: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 12)
            V19RoomPicker(photo: 104, pick: pick)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            // The shared bar sits here, in front of the sheet.
            Color.clear.frame(height: V19Footer.clear(pay: false))
        }
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                .fill(Color.white)
                .ignoresSafeArea(edges: .bottom)
        }
        .offset(y: drag)
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { drag = max(0, $0.translation.height) }
                .onEnded { v in
                    if v.translation.height > 120 || v.predictedEndTranslation.height > 260 {
                        nav.closeSheet()
                    } else {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { drag = 0 }
                    }
                }
        )
    }
}

/// "Choose your room" and the room cards.
struct V19RoomPicker: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(V19Bar.self) var bar
    let photo: CGFloat
    let pick: (RoomType) -> Void
    @State var picked = false
    @State var selected = ""

    var rooms: [RoomType] { RoomType.vega.filter { !$0.soldOut } }
    var current: RoomType { rooms.first { $0.id == selected } ?? rooms[0] }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Choose your room")
                .font(.sauce(size: 20, weight: .bold)).foregroundStyle(V19.ink)
            VStack(spacing: 12) {
                ForEach(rooms) { r in card(r) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { selected = rooms.first { $0.name == booking.room }?.id ?? rooms[0].id }
        .onChange(of: selected, initial: true) { bar.roomPrice = "£\(current.weekly)" }
        .onChange(of: bar.nextTick) { go(current) }
    }

    func card(_ r: RoomType) -> some View {
        let on = r.id == selected
        return Button {
            Haptics.tap()
            withAnimation(.snappy(duration: 0.2)) { selected = r.id }
            // As soon as they pick, the sheet drops and the header takes the room.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { go(r) }
        } label: {
            HStack(spacing: 16) {
                Image(r.images[0]).resizable().scaledToFill()
                    .frame(width: photo, height: photo)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(alignment: .bottomLeading) {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 9, weight: .bold)).foregroundStyle(.white)
                            .frame(width: 20, height: 20)
                            .background(.black.opacity(0.32), in: Circle())
                            .padding(8)
                    }
                VStack(alignment: .leading, spacing: 4) {
                    Text(r.name).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                    Text(V19.roomDetails[r.id] ?? r.kind).font(.sauce(size: 12)).foregroundStyle(V19.grey)
                    (Text("£\(r.weekly)").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                     + Text(" /week").font(.sauce(size: 14)).foregroundStyle(V19.grey))
                }
                Spacer(minLength: 0)
            }
            .padding(.leading, 8)
            .padding(.vertical, 8)
            .padding(.trailing, 16)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(on ? V19.ink : V19.border, lineWidth: on ? 1.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }

    func go(_ r: RoomType) {
        guard !picked, nav.sheetStep == 1 else { return }
        picked = true
        pick(r)
    }
}

// MARK: - Check your details

struct V19CheckStep: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Binding var showTerms: Bool
    /// On the one-page bookform the rest is right above, so only the enquiry details are listed.
    var onePage = false

    struct Row: Identifiable {
        let label: String
        let value: String
        let action: () -> Void
        var id: String { label }
    }

    var rows: [Row] {
        let b = booking
        return [
            Row(label: "You", value: b.fullName) { nav.enquirySheet = true },
            Row(label: "Contact", value: b.email) { nav.enquirySheet = true },
            Row(label: "Home", value: [b.city, b.residence].filter { !$0.isEmpty }.joined(separator: ", ")) { nav.editFromReview(2) },
            Row(label: "Studies", value: b.university) { nav.editFromReview(3) },
            Row(label: "Emergency", value: b.relation.isEmpty ? b.emName : "\(b.emName) (\(b.relation))") { nav.editFromReview(4) },
            Row(label: "Guarantor", value: b.guarantorName) { nav.editFromReview(5) },
        ]
    }

    var body: some View {
        if onePage {
            content.padding(.top, 8)
        } else {
            ScrollView { content }.scrollBounceBehavior(.basedOnSize)
        }
    }

    var shownRows: [Row] { onePage ? Array(rows.prefix(2)) : rows }

    var content: some View {
            VStack(alignment: .leading, spacing: 16) {
                StepTitle(title: "Check your details", subtitle: "One last look before you pay.")
                VStack(spacing: 0) {
                    ForEach(Array(shownRows.enumerated()), id: \.element.id) { i, row in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(row.label).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                                Text(row.value.isEmpty ? "Not added yet" : row.value)
                                    .font(.sauce(size: 14)).foregroundStyle(row.value.isEmpty ? V19.muted : V19.value)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 8)
                            Button { Haptics.tap(); row.action() } label: {
                                Text("Change").font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.ink)
                                    .padding(.horizontal, 12)
                                    .frame(height: 36)
                                    .background(Color(hex: 0xF2F2F3), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(PressStyle())
                        }
                        .padding(.vertical, 10)
                        if i < shownRows.count - 1 { V19Fade() }
                    }
                }
                Button { Haptics.tap(); showTerms = true } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Booking terms").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                            Text("48h free cancellation · No Visa, No Pay").font(.sauce(size: 12)).foregroundStyle(V19.grey)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(V19.ink)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, V19.side(false))
            .padding(.top, 12)
            .padding(.bottom, 24)
    }
}

/// The warm gold shield with two pale circles and four small sparkles behind it.
/// The sparkles come in once, one after another, then stay still.
struct V19ShieldArt: View {
    @State var lit = false
    var body: some View {
        ZStack {
            // The middle sits 48 from the card's top, right and bottom, so the big ring is cut the same on all three sides.
            Circle().fill(.white.opacity(0.36)).frame(width: 128, height: 128)
            Circle().fill(.white.opacity(0.6)).frame(width: 80, height: 80)
            sparkle(12, x: -46, y: -18, 0xE2AE58, 0)
            sparkle(6, x: 40, y: -30, 0xEBC684, 1)
            sparkle(8, x: 40, y: 30, 0xE2AE58, 2)
            sparkle(6, x: -42, y: 26, 0xEBC684, 3)
            Image("BrushedShield").resizable().scaledToFit().frame(width: 52, height: 64)
                .shadow(color: Color(hex: 0x7A5310).opacity(0.12), radius: 1, y: 1)
                .shadow(color: Color(hex: 0x7A5310).opacity(0.14), radius: 5, y: 6)
        }
        .offset(x: 10)
        .frame(width: 116, height: 96)
        .onAppear { lit = true }
    }

    func sparkle(_ size: CGFloat, x: CGFloat, y: CGFloat, _ color: UInt32, _ order: Int) -> some View {
        V19Sparkle().fill(Color(hex: color)).frame(width: size, height: size)
            .scaleEffect(lit ? 1 : 0.3).opacity(lit ? 1 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.35 + Double(order) * 0.12), value: lit)
            .offset(x: x, y: y)
    }
}

struct V19Sparkle: Shape {
    func path(in r: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x / 20 * r.width, y: r.minY + y / 20 * r.height) }
        var s = Path()
        s.move(to: p(10, 0))
        s.addCurve(to: p(20, 10), control1: p(11.4, 7), control2: p(13, 8.6))
        s.addCurve(to: p(10, 20), control1: p(13, 11.4), control2: p(11.4, 13))
        s.addCurve(to: p(0, 10), control1: p(8.6, 13), control2: p(7, 11.4))
        s.addCurve(to: p(10, 0), control1: p(7, 8.6), control2: p(8.6, 7))
        s.closeSubpath()
        return s
    }
}

// MARK: - One-page bookform: every step as a section of one long page

/// The pills follow the scroll and jump to a section when tapped; the progress bar follows them, forward and back.
struct V19OnePageBody: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(FormGuide.self) var guide
    @Environment(V19Bar.self) var bar
    @Binding var showTerms: Bool
    @State var typing = false
    @State var active = 0
    @State var jumping = false
    @State var tops: [CGFloat] = Array(repeating: .infinity, count: 6)
    @State var atEnd = false

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                // Past Guarantor the pills stay on it, ready to jump back up.
                V19Tabs(active: min(active, V19.tabs.count - 1), reached: V19.steps) { i in jump(to: i, proxy) }
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(0..<6, id: \.self) { i in
                            if i > 0 { Rectangle().fill(V19.page).frame(height: 8) }
                            section(i)
                                .id("section\(i)")
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("onePage")).minY } action: { y in
                                    tops[i] = y
                                    spy()
                                }
                        }
                    }
                    // One outline for the whole page, so it glides from part to part too.
                    .modifier(V19RingLayer())
                    .padding(.bottom, 16)
                }
                .coordinateSpace(.named("onePage"))
                .scrollDismissesKeyboard(.interactively)
                .onScrollGeometryChange(for: Bool.self) { g in
                    g.contentOffset.y + g.containerSize.height >= g.contentSize.height - 24
                } action: { _, end in
                    atEnd = end
                    spy()
                }
                .environment(\.v19OnePage, true)
                .environment(\.v19Section, true)
                .onAppear {
                    // Opened on a later step (screenshot runs), start at that section.
                    let start = min(max(nav.v19Base - 2, 0), 5)
                    if start > 0 { DispatchQueue.main.async { jump(to: start, proxy, animated: false) } }
                    // A part with nothing left to fill hands over to the next one: the page glides on by itself.
                    guide.onFinish = { s in
                        let n = s + 1
                        guard n <= 4 else { return }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            jump(to: n, proxy)
                            if n < 4 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { guide.enter(section: n) } }
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { guide.enter(section: start) }
                }
                .onChange(of: guide.target) { _, t in
                    guard let t else { return }
                    // The field they're on sits just under the pills, with the next ones in view below.
                    jumping = true
                    DispatchQueue.main.async {
                        withAnimation(.smooth(duration: 0.45)) { proxy.scrollTo(t.key, anchor: UnitPoint(x: 0.5, y: 0.06)) }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { jumping = false; spy() }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                    withAnimation(.smooth(duration: 0.25)) { typing = true }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                    withAnimation(.smooth(duration: 0.25)) { typing = false }
                }
                .padding(.bottom, typing ? KeyBarRow.height : V19Footer.clear(pay: true))
                .onChange(of: active, initial: true) { _, a in bar.section = a }
            }
        }
    }

    @ViewBuilder func section(_ i: Int) -> some View {
        switch i {
        case 0: PassportView(edit: false)
        case 1: StudiesView(edit: false)
        case 2: EmergencyView(edit: false)
        case 3: GuarantorView(edit: false)
        case 4: V19CheckStep(showTerms: $showTerms, onePage: true)
        default: V19Payment(showTerms: $showTerms)
        }
    }

    /// The section whose title has passed the top third of the screen is the one they're on.
    func spy() {
        guard !jumping else { return }
        var now = tops.lastIndex(where: { $0 <= 160 }) ?? 0
        if atEnd { now = 5 }
        if now != active { withAnimation(V19.spring) { active = now } }
    }

    func jump(to i: Int, _ proxy: ScrollViewProxy, animated: Bool = true) {
        jumping = true
        withAnimation(animated ? .smooth(duration: 0.5) : nil) {
            active = i
            proxy.scrollTo("section\(i)", anchor: .top)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { jumping = false; spy() }
    }
}

// MARK: - Confirming

struct V19Confirming: View {
    @Environment(Nav.self) var nav
    @State var phase = 0

    var body: some View {
        ZStack(alignment: .top) {
            V19.page.ignoresSafeArea()
            TimelineView(.animation) { ctx in
                let p = ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.4) / 1.4
                Circle().fill(V19.brand.opacity(0.10))
                    .frame(width: 160, height: 160)
                    .scaleEffect(0.55 + 0.45 * p)
                    .opacity(1 - p)
                    .position(x: UIScreen.main.bounds.width / 2, y: 260)
            }
            VStack(spacing: 0) {
                Text("Confirming your booking")
                    .font(.sauce(size: 20, weight: .bold)).foregroundStyle(V19.ink)
                Text("This takes a few seconds. Please keep the app open.")
                    .font(.sauce(size: 14)).foregroundStyle(V19.grey)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                    .padding(.horizontal, 56)
                VStack(alignment: .leading, spacing: 16) {
                    row(0, "Payment received")
                    row(1, "Reserving your room at \(Prototype.property)")
                    row(2, "Emailing your receipt")
                }
                .padding(20)
                .frame(width: 310, alignment: .leading)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: V19.shadowInk.opacity(0.04), radius: 8, y: 2)
                .padding(.top, 40)
            }
            .padding(.top, 356)
        }
        .ignoresSafeArea()
        .onAppear {
            Haptics.soft()
            withAnimation(.snappy) { phase = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { withAnimation(.snappy) { phase = 2 } }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { withAnimation(.snappy) { phase = 3 } }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                guard nav.sheetStep == 8 else { return }
                Haptics.success()
                nav.goSheet(9)
            }
        }
    }

    func row(_ i: Int, _ text: String) -> some View {
        let done = i < phase
        let now = i == phase
        return HStack(spacing: 12) {
            ZStack {
                if done {
                    Image(systemName: "checkmark.circle").font(.system(size: 20, weight: .medium)).foregroundStyle(V19.okGreen)
                        .transition(.scale(scale: 0.5).combined(with: .opacity))
                } else if now {
                    V19Spinner(size: 16, line: 2)
                } else {
                    Circle().strokeBorder(V19.muted, style: StrokeStyle(lineWidth: 1.5, dash: [2, 3])).frame(width: 18, height: 18)
                }
            }
            .frame(width: 20, height: 20)
            Text(text)
                .font(.sauce(size: 14, weight: now ? .semibold : done ? .medium : .regular))
                .foregroundStyle(done || now ? V19.ink : V19.grey)
        }
    }
}

struct V19Spinner: View {
    var size: CGFloat = 28
    var line: CGFloat = 3
    var body: some View {
        TimelineView(.animation) { ctx in
            let turn = ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 0.9) / 0.9
            Circle().trim(from: 0, to: 0.28)
                .stroke(V19.brand, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(turn * 360))
        }
    }
}

/// One white circle shared by Confirming and Booked: it spins on Confirming, then rises into the ticket's notch as a tick.
struct V19Tick: View {
    let booked: Bool
    var body: some View {
        ZStack {
            Circle().fill(Color.white)
                .shadow(color: V19.shadowInk.opacity(0.12), radius: 8, y: 4)
            V19Spinner()
                .opacity(booked ? 0 : 1)
            Image(systemName: "checkmark")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(V19.okGreen)
                .scaleEffect(booked ? 1 : 0.3)
                .opacity(booked ? 1 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.6).delay(booked ? 0.25 : 0), value: booked)
        }
        .frame(width: 64, height: 64)
    }
}

// MARK: - Booked

struct V19Booked: View {
    @Environment(\.v19Final) var final
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    let safeTop: CGFloat
    @State var shown = false

    var body: some View {
        ZStack(alignment: .top) {
            V19.page.ignoresSafeArea()
            // Room photo hero, fading into the page
            Color.clear.frame(height: 320)
                .overlay { Image(booking.roomImage).resizable().scaledToFill() }
                .clipped()
                .overlay(alignment: .top) {
                    LinearGradient(colors: [.black.opacity(0.32), .clear], startPoint: .top, endPoint: .bottom).frame(height: 120)
                }
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [V19.page.opacity(0), V19.page], startPoint: .top, endPoint: .bottom).frame(height: 80)
                }
            VStack(spacing: 20) {
                ticket
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown ? 0 : 16)
                moveInReady
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown ? 0 : 24)
                Spacer(minLength: 0)
            }
            .padding(.top, 188)
            .padding(.horizontal, 16)
            Button { Haptics.tap(); finish() } label: {
                Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(V19.ink)
                    .frame(width: 40, height: 40)
                    .background(.white.opacity(0.9), in: Circle())
            }
            .buttonStyle(PressStyle())
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 16)
            .padding(.top, safeTop + 4)
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                cta
            }
        }
        // Laid out on the whole screen; the status bar and home indicator space is added by hand.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.9).delay(0.1)) { shown = true } }
    }

    var ticket: some View {
        VStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("You did it, \(booking.firstName.isEmpty ? "Priya" : booking.firstName)!")
                    .font(.sauce(size: 24, weight: .bold)).foregroundStyle(V19.ink)
                Text("Your room at \(Prototype.property) is booked. The receipt is in your email.")
                    .font(.sauce(size: 14)).foregroundStyle(V19.grey)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 52)
            .padding(.horizontal, 20)
            .frame(height: 148, alignment: .top)
            Line().stroke(V19.border, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .frame(height: 1)
                .padding(.horizontal, 20)
            VStack(spacing: 16) {
                HStack(spacing: 12) { cell("Move-in", booking.moveIn); cell("Move-out", booking.moveOut, width: 104) }
                HStack(spacing: 12) { cell("Room", "\(booking.room) · \(booking.weeks) wks"); cell("Paid today", booking.dueToday, width: 104) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            Spacer(minLength: 0)
        }
        .frame(width: 358, height: 296)
        .background {
            V19TicketShape(divider: 148)
                .fill(Color.white)
                .shadow(color: V19.shadowInk.opacity(0.08), radius: 12, y: 4)
        }
    }

    /// The right column has a set width, so a long room name fits on the left at full size.
    func cell(_ label: String, _ value: String, width: CGFloat? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.sauce(size: 12)).foregroundStyle(V19.grey)
            Text(value).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink).lineLimit(1).minimumScaleFactor(0.85)
        }
        .frame(width: width, alignment: .leading)
        .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
    }

    var moveInReady: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                (Text("Get move-in ready with amber") + Text("+").foregroundColor(V19.brand))
                    .font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                Spacer(minLength: 0)
                HStack(spacing: 2) {
                    Text("See all 11").font(.sauce(size: 14, weight: .medium))
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(V19.grey)
            }
            .padding(.horizontal, 4)
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    featured("Offer-Kit", "Essential kit", "Save 70%")
                    featured("Offer-Flights", "Flights", "Flat 7% off")
                }
                HStack(spacing: 8) {
                    small("Offer-Forex", "Forex card")
                    small("Offer-Pickup", "Airport pickup")
                    small("Offer-Sim", "SIM card")
                }
            }
        }
    }

    func featured(_ image: String, _ name: String, _ deal: String) -> some View {
        HStack(spacing: 8) {
            Image(image).resizable().scaledToFill().frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                Text(name).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink).lineLimit(1)
                Text(deal).font(.sauce(size: 12, weight: .semibold)).foregroundStyle(V19.okGreen)
                    .padding(.horizontal, 8).frame(height: 20)
                    .background(Color(hex: 0xE7F6EE), in: Capsule())
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    func small(_ image: String, _ name: String) -> some View {
        VStack(spacing: 4) {
            Image(image).resizable().scaledToFill().frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text(name).font(.sauce(size: 12, weight: .semibold)).foregroundStyle(V19.ink).lineLimit(1)
        }
        .padding(.top, 8).padding(.bottom, 12)
        .frame(maxWidth: .infinity)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    var cta: some View {
        HStack(spacing: 12) {
            Button { Haptics.tap(); toast.show("Chat opens here in the app", icon: "bubble.left.fill") } label: {
                Image(systemName: "bubble.left").font(.system(size: 18, weight: .medium)).foregroundStyle(V19.ink)
                    .frame(width: 48, height: 48)
                    .overlay(Circle().strokeBorder(V19.border, lineWidth: 1))
            }
            .buttonStyle(PressStyle())
            Button { Haptics.tap(); toast.show("My bookings opens here in the app", icon: "doc.text.fill") } label: {
                Text("View my booking").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(V19.cta, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(PressStyle())
        }
        .padding(.horizontal, V19.side(final))
        .padding(.top, 16)
        .padding(.bottom, V19.safeBottom + 4)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                .fill(Color.white)
                .modifier(V19BarShadow())
        }
    }

    func finish() {
        nav.closeSheet()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { nav.restart() }
    }
}

/// The Booked card: rounded corners, a round notch on top for the tick, and half-circle cuts at the dashed line.
struct V19TicketShape: Shape {
    let divider: CGFloat
    func path(in rect: CGRect) -> Path {
        let base = Path(roundedRect: rect, cornerRadius: 20, style: .continuous)
        var cuts = Path()
        cuts.addEllipse(in: CGRect(x: rect.midX - 44, y: rect.minY - 44, width: 88, height: 88))
        cuts.addEllipse(in: CGRect(x: rect.minX - 10, y: rect.minY + divider - 10, width: 20, height: 20))
        cuts.addEllipse(in: CGRect(x: rect.maxX - 10, y: rect.minY + divider - 10, width: 20, height: 20))
        return base.subtracting(cuts)
    }
}

// MARK: - Bar shadow

/// Every button bar casts the same thin shadow upwards. Figma's blur of 4 is a radius of 2 here.
struct V19BarShadow: ViewModifier {
    @Environment(Nav.self) var nav
    func body(content: Content) -> some View {
        // Arriving with the enquiry pop-up, the bar is white on white; its shadow comes once it's fully there,
        // or it would show through as grey.
        let waits = nav.growth == .waiting
        content
            .shadow(color: V19.trayShadow.opacity(waits ? 0 : 0.18), radius: 2, y: -1)
            .animation(waits ? nil : .easeOut(duration: 0.2).delay(0.12), value: waits)
    }
}

// MARK: - Divider

/// The line from the Referral design: solid where the text is, gone by the far end.
struct V19Fade: View {
    var toLeading = false
    var body: some View {
        let line = Color(hex: 0xD9DDE3)
        LinearGradient(colors: [line, line.opacity(0)], startPoint: toLeading ? .trailing : .leading, endPoint: toLeading ? .leading : .trailing)
            .frame(height: 1)
            .clipShape(Capsule())
            .accessibilityHidden(true)
    }
}

// MARK: - v19 passport card

/// "Scan your passport": a filled card with its own Scan button, so it reads as an action, not a field.
struct V19ScanCard: View {
    let action: () -> Void
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19Final) var final
    @Environment(PassportRead.self) var passport: PassportRead?
    /// The page was filled in from the passport, so the button says that and offers another go.
    var done: Bool { final && passport?.filled.isEmpty == false }

    var body: some View { if onePage { button.onAppear { if final { passport?.warm() } } } else { row } }

    /// One long page: an outlined button, then "or enter manually", so it reads as the first of two ways to do it.
    /// "or" gets the most air (24 each side): it splits the two ways of filling this in.
    var button: some View {
        VStack(spacing: final ? 16 : 24) {
            Button { Haptics.tap(); action() } label: {
                V19ScanFace(done: done)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            HStack(spacing: 12) {
                V19Fade(toLeading: true)
                PassportWords(text: final ? passport?.line ?? "or enter manually" : "or enter manually", font: .sauce(size: 12), color: V19.grey, center: true).fixedSize()
                V19Fade()
            }
            .frame(height: final ? Sauce.line(12) : 16)
        }
        // The line of words stays as far from the fields as from the button.
        .padding(.bottom, final ? 16 - V19.fieldGap : 4)
    }

    var row: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 12) {
                Image(systemName: "doc.viewfinder")
                    .font(.system(size: 20, weight: .medium)).foregroundStyle(V19.brand)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Scan your passport").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                    Text("We’ll fill in the fields below").font(.sauce(size: 12)).foregroundStyle(V19.grey)
                }
                Spacer(minLength: 4)
                HStack(spacing: 6) {
                    Image(systemName: "camera").font(.system(size: 14, weight: .semibold))
                    Text("Scan").font(.sauce(size: 14, weight: .semibold))
                }
                .foregroundStyle(V19.brand)
                .padding(.leading, 12).padding(.trailing, 14)
                .frame(height: 36)
                .background(Color.white, in: Capsule())
                .shadow(color: V19.shadowInk.opacity(0.08), radius: 3, y: 2)
            }
            .padding(.vertical, 12)
            .padding(.leading, 16)
            .padding(.trailing, 12)
            .background(Color(hex: 0xF4F5F7), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}

/// The passport button: a quiet grey line, and a small passport inside the thin corners of a scan. Once the page is filled from it the passport moves
/// to the left edge and the words say so.
struct V19ScanFace: View {
    let done: Bool
    static let height: CGFloat = 52
    private static let say = "Scan passport to autofill"
    /// The line of light passes once when they come to the page, as long as it isn't filled yet.
    @State private var plays = 0
    @State private var played = false
    @Environment(Nav.self) private var nav
    private static let sayWide = ceil((say as NSString).size(withAttributes: [.font: Sauce.ui(14, .medium)]).width)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { g in
            // The passport, 12, the words: together in the middle.
            let start = max(16, (g.size.width - 36 - 12 - Self.sayWide) / 2)
            ZStack(alignment: .leading) {
                Text(Self.say).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.ink)
                    .fixedSize()
                    .offset(x: start + 48)
                    .opacity(done ? 0 : 1)
                    .animation(done ? .easeOut(duration: 0.1) : .easeOut(duration: 0.25).delay(0.14), value: done)
                HStack(spacing: 12) {
                    Text("Filled from your passport").font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.heading)
                    Spacer(minLength: 0)
                    Text("Scan again").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.link)
                }
                .lineLimit(1).minimumScaleFactor(0.85)
                .padding(.leading, 64).padding(.trailing, 16)
                .opacity(done ? 1 : 0)
                .animation(done ? .easeOut(duration: 0.25).delay(0.16) : .easeOut(duration: 0.1), value: done)
                ZStack {
                    ScanCorners().stroke(Color(hex: 0xEE7E95), style: StrokeStyle(lineWidth: 1.25, lineCap: .round, lineJoin: .round))
                    Image("PassportNavy").resizable().scaledToFit().frame(width: 26.5, height: 28)
                    if !reduceMotion { ScanLight(plays: plays) }
                }
                .frame(width: 36, height: 36)
                .offset(x: done ? 16 : start)
                .animation(reduceMotion ? nil : .smooth(duration: 0.42), value: done)
            }
            .frame(width: g.size.width, height: Self.height, alignment: .leading)
        }
        .frame(height: Self.height)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
        .task(id: nav.sheetStep) {
            guard nav.sheetStep == 2, !done, !played else { return }
            try? await Task.sleep(for: .seconds(0.9))
            guard !Task.isCancelled, !done else { return }
            played = true
            plays += 1
        }
    }
}

/// The scan: a thin line of light goes down over the passport and back up, once, with a soft tail behind it.
struct ScanLight: View {
    let plays: Int
    private struct Beam { var y: CGFloat = 0; var on = 0.0; var down = 0.0; var up = 0.0 }
    private static let pink = Color(hex: 0xF2607D), tail = Color(hex: 0xFFAABA)
    var body: some View {
        KeyframeAnimator(initialValue: Beam(), trigger: plays) { b in
            ZStack(alignment: .top) {
                LinearGradient(colors: [Self.tail.opacity(0), Self.tail.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 11).offset(y: b.y - 11).opacity(b.down)
                LinearGradient(colors: [Self.tail.opacity(0.55), Self.tail.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 11).offset(y: b.y + 1.5).opacity(b.up)
                Capsule().fill(Self.pink).frame(height: 1.5)
                    .shadow(color: Self.pink.opacity(0.35), radius: 2)
                    .offset(y: b.y)
            }
            .frame(width: 28, height: 30, alignment: .top)
            .clipped()
            .opacity(b.on)
        } keyframes: { _ in
            KeyframeTrack(\.y) {
                LinearKeyframe(28.5, duration: 0.95, timingCurve: .easeInOut)
                LinearKeyframe(0, duration: 0.95, timingCurve: .easeInOut)
            }
            KeyframeTrack(\.on) {
                LinearKeyframe(1, duration: 0.15)
                LinearKeyframe(1, duration: 1.56)
                LinearKeyframe(0, duration: 0.19)
            }
            KeyframeTrack(\.down) {
                LinearKeyframe(0, duration: 0.11)
                LinearKeyframe(1, duration: 0.19)
                LinearKeyframe(1, duration: 0.42)
                LinearKeyframe(0, duration: 0.23)
            }
            KeyframeTrack(\.up) {
                LinearKeyframe(0, duration: 0.95)
                LinearKeyframe(1, duration: 0.3)
                LinearKeyframe(1, duration: 0.38)
                LinearKeyframe(0, duration: 0.19)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The four corners of a scan, in a box of 36.
struct ScanCorners: Shape {
    func path(in r: CGRect) -> Path {
        let a = r.insetBy(dx: 1, dy: 1), c: CGFloat = 4, l: CGFloat = 8
        var p = Path()
        p.move(to: CGPoint(x: a.minX, y: a.minY + l)); p.addLine(to: CGPoint(x: a.minX, y: a.minY + c))
        p.addQuadCurve(to: CGPoint(x: a.minX + c, y: a.minY), control: CGPoint(x: a.minX, y: a.minY)); p.addLine(to: CGPoint(x: a.minX + l, y: a.minY))
        p.move(to: CGPoint(x: a.maxX - l, y: a.minY)); p.addLine(to: CGPoint(x: a.maxX - c, y: a.minY))
        p.addQuadCurve(to: CGPoint(x: a.maxX, y: a.minY + c), control: CGPoint(x: a.maxX, y: a.minY)); p.addLine(to: CGPoint(x: a.maxX, y: a.minY + l))
        p.move(to: CGPoint(x: a.maxX, y: a.maxY - l)); p.addLine(to: CGPoint(x: a.maxX, y: a.maxY - c))
        p.addQuadCurve(to: CGPoint(x: a.maxX - c, y: a.maxY), control: CGPoint(x: a.maxX, y: a.maxY)); p.addLine(to: CGPoint(x: a.maxX - l, y: a.maxY))
        p.move(to: CGPoint(x: a.minX + l, y: a.maxY)); p.addLine(to: CGPoint(x: a.minX + c, y: a.maxY))
        p.addQuadCurve(to: CGPoint(x: a.minX, y: a.maxY - c), control: CGPoint(x: a.minX, y: a.maxY)); p.addLine(to: CGPoint(x: a.minX, y: a.maxY - l))
        return p
    }
}

// MARK: - The gliding outline (grouped fields)

/// The field being filled in reports where it is; the page draws one dark outline there and glides it to the next.
struct V19Spot {
    var box: Anchor<CGRect>?
    /// A name sitting on this box's border: the outline leaves it its gap.
    var name: Anchor<CGRect>?
    var wide: CGFloat = 0
}
struct V19RingKey: PreferenceKey {
    static let defaultValue: V19Spot? = nil
    static func reduce(value: inout V19Spot?, nextValue: () -> V19Spot?) { if value?.box == nil { value = nextValue() ?? value } }
}

extension View {
    func v19Ring(_ on: Bool) -> some View {
        transformAnchorPreference(key: V19RingKey.self, value: .bounds) { spot, box in
            guard on, spot?.box == nil else { return }
            var s = spot ?? V19Spot()
            s.box = box
            spot = s
        }
    }
    /// A box with two answers in it: the outline goes round all of it, not round the one they are in.
    func v19RingWhole() -> some View {
        transformAnchorPreference(key: V19RingKey.self, value: .bounds) { spot, box in
            if spot?.box != nil { spot = V19Spot(box: box) }
        }
    }
}

/// Where the outline goes, in the page's own measure.
struct V19RingPlace: Equatable {
    var box: CGRect
    var x: CGFloat = 0
    var wide: CGFloat = 0
}

struct V19RingLayer: ViewModifier {
    var on = true
    func body(content: Content) -> some View {
        content.overlayPreferenceValue(V19RingKey.self) { spot in
            if on {
                GeometryReader { g in V19Ring(rect: place(spot, g)) }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}

extension V19RingLayer {
    func place(_ spot: V19Spot?, _ g: GeometryProxy) -> V19RingPlace? {
        guard let spot, let box = spot.box else { return nil }
        let r = g[box]
        guard let name = spot.name else { return V19RingPlace(box: r) }
        return V19RingPlace(box: r, x: g[name].minX - r.minX, wide: spot.wide)
    }
}

struct V19Ring: View {
    let rect: V19RingPlace?
    @Environment(\.v19Final) var final
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(FormGuide.self) var guide: FormGuide?
    @State var at: CGRect = .zero
    @State var gapX: CGFloat = 16
    @State var gapWide: CGFloat = 0
    @State var visible = false
    @State var run = 0

    /// The gap opens and closes where the name is.
    func open(_ p: V19RingPlace) {
        if p.wide > 0 { gapX = p.x }
        gapWide = p.wide
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            // Always there, only clear: a view on its way out stops following the page when that moves under it.
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(final ? V19.fieldOn : V19.ink, lineWidth: final ? 4 / 3 : 2)
                .mask { EdgeGap(x: gapX, wide: gapWide).fill(style: FillStyle(eoFill: true)) }
                .frame(width: at.width, height: at.height)
                .offset(x: at.minX, y: at.minY)
                .opacity(visible ? 1 : 0)
        }
        .onChange(of: guide?.letGo) { _, gone in
            if gone == true { withAnimation(.easeOut(duration: 0.14)) { visible = false } }
            else if let rect, !visible { at = rect.box; open(rect); withAnimation(.easeOut(duration: 0.18)) { visible = true } }
        }
        .onChange(of: rect, initial: true) { _, new in
            run += 1
            if let new {
                if visible {
                    withAnimation(reduceMotion ? nil : .timingCurve(0.32, 0.72, 0, 1, duration: 0.42)) { at = new.box }
                    withAnimation(reduceMotion ? nil : EdgeName.move) { open(new) }
                } else if let guide, guide.letGo, Date.now.timeIntervalSince(guide.dropped) < 0.4 {
                    // Just let go of, and the page is moving under it: it doesn't come back.
                } else {
                    // Nothing to glide from: it fades in where it belongs.
                    at = new.box
                    open(new)
                    withAnimation(.easeOut(duration: 0.18)) { visible = true }
                }
            } else {
                // Moving between fields clears the old one for a beat first, so wait before letting go.
                let r = run
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    if r == run { withAnimation(.easeOut(duration: 0.18)) { visible = false } }
                }
            }
        }
    }
}

// MARK: - Airbnb-style grouped fields

/// One white card with a thin border; rows inside are split by hairlines.
struct V19Card<Content: View>: View {
    /// Softer border and lines, for a page of many fields.
    var soft = false
    /// The box draws its border itself, with a gap for the name.
    var bare = false
    @Environment(\.v19Final) var final
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(spacing: 0, content: content)
            .environment(\.v19Soft, soft)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(soft || final ? V19.softBorder : V19.muted, lineWidth: 1).opacity(bare ? 0 : 1))
    }
}

/// Anything they type has a box of its own, as on the enquiry form, because it can be wrong. Only what they pick
/// from a list or a calendar shares a V19Card. This is the box for one field: its name rests inside, and moves up onto
/// the border when they tap it or it has an answer.
struct V19Single<Content: View>: View {
    var error: String? = nil
    /// The box only turns red; whoever holds it writes why.
    var says = true
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            V19Card(soft: true, bare: true, content: content)
                .environment(\.v19Edge, true)
                .edgeFrame(wrong: error != nil)
            if says { V19ErrorLine(text: error) }
        }
    }
}

/// Two answers that belong together in one box: something short to pick on the left, a thin line, what they type on the right.
/// The dark outline goes round the whole box, whichever of the two they are in, and so does the red one.
struct V19Pair<Left: View, Right: View>: View {
    var wrong = false
    @ViewBuilder let left: () -> Left
    @ViewBuilder let right: () -> Right
    static var pick: CGFloat { 104 }
    /// Where the right answer starts.
    static var text: CGFloat { 116 }
    var body: some View {
        V19Card(soft: true, bare: true) {
            HStack(spacing: 0) {
                left().frame(width: Self.pick)
                // A field starts 16 in; here it stands 12 from the line.
                right().padding(.leading, Self.text - Self.pick - 16)
            }
            .overlay(alignment: .leading) {
                Rectangle().fill(V19.softLine).frame(width: 1, height: 24).offset(x: Self.pick).allowsHitTesting(false)
            }
        }
        .environment(\.v19Edge, false)
        .edgeFrame(wrong: wrong)
        .v19RingWhole()
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// A mobile number: the country code and the number in one box. What is wrong with it is said under the box.
struct V19PhoneRow<Number: View>: View {
    let country: Country
    var error: String? = nil
    let pick: () -> Void
    @ViewBuilder let number: () -> Number
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            V19Pair(wrong: error != nil) {
                DialButton(country: country, boxed: true, action: pick).marked("")
            } right: {
                number()
            }
            V19ErrorLine(text: error)
        }
    }
}

/// Why a field can't be saved, under its box. It makes its own room, and gives it back once the field is right.
struct V19ErrorLine: View {
    let text: String?
    static let move = Animation.timingCurve(0.4, 0.1, 0.1, 1, duration: 0.42)
    /// One line and the space above it.
    static let height = 6 + Sauce.line(12)
    /// Kept while it fades, so the words never go before the line does.
    @State private var last = ""
    @Environment(\.foldMark) var mark
    @Environment(FormGuide.self) var guide: FormGuide?
    var body: some View {
        FoldLayout(open: text == nil ? 0 : 1) {
            Text(text ?? last).font(.sauce(size: 12)).foregroundStyle(V19.wrong)
                // Only the one long sentence may take a second line; the rest never do, not even under half a row.
                .lineLimit((text ?? last) == LiveRules.yourself ? 2 : 1).minimumScaleFactor(0.85)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: Sauce.line(12), alignment: .leading)
                .padding(.top, 6)
                .opacity(text == nil ? 0 : 1)
        }
        .clipped()
        .animation(Self.move, value: text == nil)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { if !mark.key.isEmpty { guide?.lines[mark.key] = $0 } }
        .onChange(of: text, initial: true) { _, t in if let t { last = t } }
        .accessibilityHidden(text == nil)
    }
}

/// One quiet line under a field that has to match a passport. As they type, it writes it the way the passport prints it.
struct PassportLine: View {
    let key: String
    let on: Bool
    let rest: String
    let lead: String
    let printed: String
    /// Inside a card the line needs the card's own margin and some room below it.
    var inCard = false
    static let move = Animation.timingCurve(0.32, 0.72, 0, 1, duration: 0.42)
    @State private var last = ""
    @Environment(FormGuide.self) var guide: FormGuide?
    var writes: Bool { !printed.isEmpty }

    var body: some View {
        HStack(spacing: 6) {
            PassportMark()
            ZStack(alignment: .leading) {
                Text(rest)
                    .opacity(writes ? 0 : 1)
                    .animation(writes ? .easeOut(duration: 0.1) : .easeOut(duration: 0.16).delay(0.1), value: writes)
                (Text(lead + " ") + Text(last).font(.sauce(size: 12, weight: .semibold)).foregroundStyle(V19.ink).tracking(0.4))
                    .opacity(writes ? 1 : 0)
                    .animation(writes ? .easeOut(duration: 0.16).delay(0.1) : .easeOut(duration: 0.1), value: writes)
            }
            .lineLimit(1).minimumScaleFactor(0.8)
        }
        .font(.sauce(size: 12)).foregroundStyle(V19.value)
        .frame(height: 14)
        .opacity(on ? 1 : 0)
        .animation(on ? .easeOut(duration: 0.22).delay(0.14) : .easeOut(duration: 0.1), value: on)
        .padding(.top, 8)
        .padding(.horizontal, inCard ? 16 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: on ? (inCard ? 30 : 22) : 0, alignment: .top)
        .clipped()
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { guide?.notes[key] = $0 }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(writes ? "\(lead) \(printed)" : rest)
        .accessibilityHidden(!on)
        .onChange(of: printed, initial: true) { _, p in if !p.isEmpty { last = p } }
    }
}

/// A tiny passport page: the frame, the photo and the line of text under it.
struct PassportMark: View {
    var body: some View {
        Canvas { c, s in
            let k = s.width / 16
            var p = Path(roundedRect: CGRect(x: 2.65 * k, y: 1.65 * k, width: 10.7 * k, height: 12.7 * k), cornerRadius: 2 * k)
            p.addEllipse(in: CGRect(x: 5.8 * k, y: 4.4 * k, width: 4.4 * k, height: 4.4 * k))
            p.move(to: CGPoint(x: 5.8 * k, y: 11.6 * k))
            p.addLine(to: CGPoint(x: 10.2 * k, y: 11.6 * k))
            c.stroke(p, with: .color(V19.value), style: StrokeStyle(lineWidth: 1.3 * k, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 14, height: 14)
        .accessibilityHidden(true)
    }
}

/// Grouped fields share one card, split by hairlines. Otherwise they stay separate, with gaps.
struct V19FieldStack<Content: View>: View {
    var spacing: CGFloat = 12
    @ViewBuilder var content: Content
    @Environment(\.v19OnePage) var onePage
    var body: some View {
        if onePage {
            V19Card {
                Group(subviews: content) { subs in
                    ForEach(subs.indices, id: \.self) { i in
                        if i > subs.startIndex { V19Hairline() }
                        subs[i]
                    }
                }
            }
        } else {
            VStack(spacing: spacing) { content }
        }
    }
}

struct V19Hairline: View {
    var vertical = false
    @Environment(\.v19Soft) var soft
    @Environment(\.v19Final) var final
    var body: some View {
        Rectangle().fill(soft && !vertical ? V19.softBorder : (soft || final ? V19.softLine : V19.muted))
            .frame(width: vertical ? 1 : nil, height: vertical ? (soft ? 24 : nil) : 1)
            // Drawn over the edge between two rows, so each row stays exactly as tall as in Figma.
            .padding(.bottom, final && !vertical ? -1 : 0)
            .zIndex(1)
    }
}

/// Gender as a row in the card: label on the left, a small segmented control on the right.
struct V19GenderRow: View {
    @Binding var selection: String
    @Environment(\.v19RowHeight) var rowHeight
    @Namespace var ns
    let options = ["Female", "Male", "Other"]
    var body: some View {
        HStack(spacing: 8) {
            Text("Gender").font(.sauce(size: 16)).foregroundStyle(V19.grey)
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                ForEach(options, id: \.self) { o in
                    let on = selection == o
                    Button {
                        Haptics.tap()
                        withAnimation(.snappy(duration: 0.25)) { selection = o }
                    } label: {
                        Text(o).font(.sauce(size: 14, weight: on ? .semibold : .medium)).foregroundStyle(V19.ink)
                            .padding(.horizontal, 14).frame(height: 32)
                            .background {
                                if on {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white)
                                        .shadow(color: V19.shadowInk.opacity(0.12), radius: 2, y: 1)
                                        .matchedGeometryEffect(id: "thumb", in: ns)
                                }
                            }
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(2)
            .background(V19.track, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .frame(height: rowHeight)
    }
}

/// Step-by-step bookform: gender as one box the height of a field, three equal parts, label on the border.
struct V19GenderBox: View {
    @Binding var selection: String
    var error: String? = nil
    @Namespace var ns
    let options = ["Female", "Male", "Other"]
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 0) {
                ForEach(Array(options.enumerated()), id: \.offset) { i, o in
                    let on = selection == o
                    if i > 0 { Rectangle().fill(Color(hex: 0xE5E7EB)).frame(width: 1, height: 24) }
                    Button {
                        Haptics.tap()
                        withAnimation(.snappy(duration: 0.25)) { selection = o }
                    } label: {
                        Text(o).font(.sauce(size: 16, weight: on ? .semibold : .regular)).foregroundStyle(V19.ink)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background {
                                if on {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .strokeBorder(V19.ink, lineWidth: 1.5)
                                        .padding(4)
                                        .matchedGeometryEffect(id: "thumb", in: ns)
                                }
                            }
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 56)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(error != nil ? Theme.error : V19.muted, lineWidth: 1))
            .overlay(alignment: .topLeading) {
                Text("Gender").font(.sauce(size: 12, weight: .semibold)).foregroundStyle(V19.grey)
                    .padding(.horizontal, 4).background(Color.white)
                    .offset(x: 12, y: -8)
            }
            .padding(.top, 8)
            if let error { ErrorText(error) }
        }
    }
}
