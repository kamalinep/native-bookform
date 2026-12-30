import SwiftUI

// MARK: - The whole form on one page (Figma "Bookform · one page, sections fold")
//
// Everything after the room sits on one long page, all of it open. When a section is finished it closes into a line, then the
// next one moves to the top of the screen. The finished ones wait above it, so they only show when somebody scrolls back.
// Once all four are lines, that same page is Check your details. While they fill in the form the top bar says the room;
// its card goes up under that bar, and comes back down as the ticket once everything is filled in.
// The form leads: after an answer the next field opens by itself, and a finished section closes and goes on by itself. A missed
// field is quiet until the end of its section; then the page goes back to it (FormGuide in V19Bookform.swift).
// Every fold, unfold and scroll is one move: same start, same end, same curve.

/// Which part is open: 0 contact details, 1 to 4 the forms, 5 none (Check your details).
enum FoldPart {
    static let end = 5
    static let move = Animation.timingCurve(0.4, 0.1, 0.1, 1, duration: 0.56)
    static let seconds = 0.56
    /// On to the next section, once the one before it has closed.
    static let glide = Animation.timingCurve(0.6, 0, 0.3, 1, duration: 0.6)
    static let glideSeconds = 0.6
    /// The next section sets off just before the one above it has come to rest, so it is one flowing move.
    static let handover = 0.42
    /// The grey band between two sections, and what the page keeps clear for the button that floats over it.
    static let band: CGFloat = 8
    static let under: CGFloat = 88
    /// What isn't showing yet is still drawn, at less than one shade on any screen, so it can't be seen. At zero it would be drawn
    /// for the first time on the tap that opens it, and the page would hold still for a moment before moving.
    static let unseen = 0.003
    /// What leaves and what arrives never share a place on the page, so they can cross over: there is always something to look at.
    static func fade(in entering: Bool) -> Animation { entering ? .easeOut(duration: 0.3).delay(0.1) : .easeOut(duration: 0.26) }
}

/// As tall as its content when open, nothing when shut, and every height in between on the way.
/// The content itself is never squeezed or laid out again: the page uncovers it.
struct FoldLayout: Layout {
    var open: CGFloat
    /// It hangs from its bottom edge, so it slides out from above the page instead of being uncovered.
    var hangs = false
    /// How far its place on the screen travels while it closes. Its content goes the other way by as much, so it fades exactly
    /// where it was and the next section slides up over it.
    var still: CGFloat = 0
    var animatableData: CGFloat { get { open } set { open = newValue } }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let v = subviews.first else { return .zero }
        // Shut: it takes no room whatever is in it, so there is nothing to measure. Measuring all of them held the first move still.
        if open <= 0, let w = proposal.width { return CGSize(width: w, height: 0) }
        let s = v.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? s.width, height: s.height * max(open, 0))
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: bounds.minX, y: (hangs ? bounds.maxY : bounds.minY) - still * (1 - min(max(open, 0), 1))), anchor: hangs ? .bottomLeading : .topLeading,
                              proposal: ProposedViewSize(width: bounds.width, height: nil))
    }
}

struct Fold<Content: View>: View {
    let open: Bool
    var still: CGFloat = 0
    @ViewBuilder let content: Content
    var body: some View {
        FoldLayout(open: open ? 1 : 0, still: still) {
            content
                .geometryGroup()
                .animation(FoldPart.fade(in: open)) { $0.opacity(open ? 1 : FoldPart.unseen) }
        }
        .clipped()
        .allowsHitTesting(open)
        .accessibilityHidden(!open)
    }
}

// MARK: - Which field is which

/// Only on the long page; everywhere else it is empty. What a field says when it was missed is the same in both versions.
struct FoldMark: Equatable {
    var key = ""
    /// Outlined, about to open.
    var next = false
}

extension LiveRules {
    /// The fields with a box of their own, so with a red line under them.
    static let lined: Set<String> = ["nationality", "address", "zip", "city", "medical", "em.name", "em.mobile", "em.email",
                                     "g.name", "g.mobile", "g.email", "you.name", "you.email", "you.mobile"]
    /// What a field says once the button has found it missing. The long page also says so when they leave a field that isn't right.
    static func shown(_ key: String, on step: Int, _ b: Booking, _ nav: Nav, _ guide: FormGuide?) -> String? {
        let tried = nav.tried.contains(step)
        guard tried || guide?.off.contains(key) == true, let text = misses(step, b).first(where: { $0.key == key })?.text,
              tried || text != required else { return nil }
        return text
    }
}

extension EnvironmentValues {
    @Entry var foldMark = FoldMark()
    /// The form is in the sheet that changes a finished part (V19Edit.swift).
    @Entry var v19Editing = false
}

private struct FoldMarked: ViewModifier {
    @Environment(\.v19Folding) var folding
    @Environment(FormGuide.self) var guide: FormGuide?
    let key: String

    func body(content: Content) -> some View {
        content.environment(\.foldMark, folding ? FoldMark(key: key, next: guide?.next == key) : FoldMark())
    }
}

extension View {
    /// Which field this is, so the page can guide them to it.
    func marked(_ key: String) -> some View { modifier(FoldMarked(key: key)) }
}

/// The name of a section. It stays at the top of the screen while they fill the section in, with how many they missed at its end,
/// and the tick in that same place once it is all there.
struct FoldHeading: View {
    static let height: CGFloat = 64
    /// What a section keeps clear under its last field.
    static let under: CGFloat = 32
    let title: String
    let step: Int
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(FormGuide.self) var guide: FormGuide?
    @State private var shown = 1
    @State private var up = false

    private var left: Int { nav.tried.contains(step) ? LiveRules.misses(step, booking).count : 0 }
    private var ticked: Bool { guide?.ticked == step }

    var body: some View {
        // It is as tall as the section, so it knows how far it can go down with the page.
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(title).font(.sauce(size: 20, weight: .bold)).foregroundStyle(V19.heading)
                    .lineLimit(1).minimumScaleFactor(0.85)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                ZStack(alignment: .trailing) {
                    Text("\(shown) left").font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.value).monospacedDigit()
                        .fixedSize()
                        .contentTransition(.numericText(countsDown: true))
                        .animation(up && !ticked ? .easeOut(duration: 0.28).delay(0.1) : .easeOut(duration: 0.12)) { $0.opacity(up && !ticked ? 1 : 0) }
                        .accessibilityHidden(!up)
                    if ticked { DrawnTick().transition(.opacity) }
                }
            }
            .frame(height: Sauce.line(20))
            .padding(.top, 24)
            .frame(height: Self.height, alignment: .top)
            .background { Color.white.padding(.horizontal, -16) }
            .contentShape(Rectangle())
            Color.clear.frame(maxHeight: .infinity).allowsHitTesting(false)
        }
        .visualEffect { c, g in
            c.offset(y: min(max(-g.frame(in: .scrollView).minY, 0), max(g.size.height - 64 - 32, 0)))
        }
        // Fields go away softly under it. At rest there is nothing over the first one.
        .background(alignment: .top) {
            LinearGradient(colors: [.white, .white.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 14)
                .padding(.horizontal, -16)
                .padding(.top, Self.height)
                .frame(maxHeight: .infinity, alignment: .top)
                .visualEffect { c, g in
                    let by = max(-g.frame(in: .scrollView).minY, 0)
                    return c.offset(y: min(by, max(g.size.height - 64 - 32, 0))).opacity(min(by / 8, 1))
                }
                .allowsHitTesting(false)
        }
        .onChange(of: left, initial: true) { _, n in if guide?.typing == nil { count(n) } }
        // Not on every letter: it counts once they are done with the field.
        .onChange(of: guide?.typing == nil) { _, free in if free { count(left) } }
    }

    private func count(_ n: Int) {
        if n > 0 { if up { withAnimation(.smooth(duration: 0.32)) { shown = n } } else { shown = n } }
        up = n > 0
    }
}

/// The room ticket. It comes down from under the top bar for Check your details and goes back up the same way.
private struct TicketDrop<Content: View>: View {
    let open: Bool
    @ViewBuilder let content: Content
    var body: some View {
        FoldLayout(open: open ? 1 : 0, hangs: true) {
            content
                .geometryGroup()
                // Once it is up it isn't drawn, so pulling the page down never shows it.
                .animation(open ? nil : .linear(duration: 0.01).delay(FoldPart.seconds)) { $0.opacity(open ? 1 : FoldPart.unseen) }
        }
        .allowsHitTesting(open)
        .accessibilityHidden(!open)
    }
}

/// The room page while it makes way for a form: it moves up as one piece until the picked card is under the top bar.
/// On the way to Check your details it fades instead, because there the card turns into the ticket.
struct RoomPageRise: ViewModifier {
    @Environment(RoomPicks.self) var picks
    let choosing: Bool
    let toForm: Bool
    let inPlace: Bool
    func body(content: Content) -> some View {
        content
            .offset(y: -picks.rise)
            .animation(toForm ? nil : (choosing ? .easeOut(duration: 0.26).delay(inPlace ? 0.12 : 0.3) : .easeOut(duration: 0.12))) {
                $0.opacity(choosing || (toForm && !picks.gone) ? 1 : 0)
            }
    }
}

/// Where the page is scrolled to, and how far off that it is drawn while it moves. Outside the view's state, so
/// scrolling never draws the page again.
final class FoldSpot {
    /// Where each open section starts on the page, how tall each one is, and how far the page can scroll.
    var tops: [Int: CGFloat] = [:]
    var tall: [Int: CGFloat] = [:]
    /// How tall the keys are, from the bottom of the screen, and the field that was brought up last.
    var keys: CGFloat = 336
    var brought: (key: String, at: Date) = ("", .distantPast)
    var far: CGFloat = 0
    /// A finger is moving the page, or it is still gliding from one.
    var byHand = false
    var y: CGFloat = 0
    var slid: CGFloat = 0
    var view: CGFloat = 0
    var turn = 0
    var ride = 0
    /// The missed field the page is on its way to, and one they tapped while it was moving.
    var lead: String?
    var late: String?
}

private struct FoldSlide: ViewModifier, Animatable {
    var y: CGFloat
    let spot: FoldSpot
    var animatableData: CGFloat { get { y } set { y = newValue } }
    func body(content: Content) -> some View {
        let _ = (spot.slid = y)
        content.offset(y: y)
    }
}

struct V19FoldPage: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(V19Bar.self) var bar
    @Environment(RoomPicks.self) var picks
    @Environment(FormGuide.self) var guide
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    /// The part they are on.
    let at: Int
    /// The room page is up instead.
    let choosing: Bool
    let typing: Bool

    @State private var cur = 1
    /// The finished ones, each a line above the form. It only changes together with a move, never while they type.
    @State private var shut: Set<Int> = []
    @State private var still: [Int: CGFloat] = [:]
    /// The section they are looking at. The one they are on, until they scroll to another.
    @State private var seen = 1
    /// Forms already built. The rest follow one at a time while they choose the room, so a tap only has to unfold them.
    @State private var built: Set<Int> = []
    @State private var place = ScrollPosition(edge: .top)
    @State private var spot = FoldSpot()
    @State private var slide: CGFloat = 0
    /// How long the page has to be, so the open section can always sit at the top.
    @State private var length: CGFloat = 0
    /// The room card on its way to being the ticket, or back: 0 the card, 1 the ticket.
    @State private var morph: CGFloat = 1
    @State private var morphing = false
    /// The page's own ticket isn't drawn: it is still a room card, or on its way.
    @State private var away = false
    @State private var card: CGRect = .zero
    @State private var ticket: CGRect = .zero
    @State private var width: CGFloat = 0
    /// How far below its place the form is drawn. It comes up right behind the room card.
    @State private var follow: CGFloat = 0
    /// The room page was up until just now.
    @State private var fromRooms = false
    /// The field they were in when a sheet came up over the page, and when that was.
    @State private var held: (key: String?, at: Date) = (nil, .now)
    /// While the room card and the form change places, the finished lines above the form aren't drawn: that is where the card is.
    @State private var hush = false

    /// Check your details has no steps on top.
    private var top: CGFloat { cur == FoldPart.end ? 0 : V19Steps.height }
    private var move: Animation { reduceMotion ? .easeOut(duration: 0.15) : FoldPart.move }

    var body: some View {
        ZStack(alignment: .top) {
            page
                .padding(.top, top)
            if morphing {
                RoomToTicket(t: morph, card: card, ticket: ticket)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            V19Steps(active: cur >= 1 && cur <= 4 ? seen - 1 : -1, done: nav.done) { i in open(i + 1) }
                // The row goes as one piece, also while a pill is changing.
                .geometryGroup()
                .offset(y: choosing || cur == FoldPart.end ? -V19Steps.height : 0)
                .animation(move, value: choosing)
                .allowsHitTesting(!choosing && cur != FoldPart.end)
                .accessibilityHidden(cur == FoldPart.end)
        }
        .environment(\.v19OnePage, true)
        .environment(\.v19Folding, true)
        .environment(\.v19RowHeight, V19.fieldHeight)
        .allowsHitTesting(!choosing)
        .accessibilityHidden(choosing)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onAppear {
            guide.nav = nav
            guide.again = at >= 1 && at <= 4 && !settled(at + 1) ? nil : at + 1
            cur = at
            shut = finished(but: at)
            look(at: at)
            away = choosing
            fromRooms = choosing
            quietly { picks.rise = 0; picks.alone = false; picks.unseen = false; picks.gone = !choosing; follow = 0 }
            built.insert(at)
            length = at == FoldPart.end ? 0 : aim(at) + 900
            if at != FoldPart.end { DispatchQueue.main.async { place.scrollTo(y: aim(at)) } }
            DoorArt.prepareTag()
            if !choosing { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { greet(at, spot.turn) } }
        }
        .task {
            // Building holds the screen for a moment, so it waits until the cashback has landed under the price.
            try? await Task.sleep(for: .seconds(nav.growth == .off ? 3.7 : 4.5))
            await buildRest()
            try? await Task.sleep(for: .milliseconds(120))
            built.insert(0)
        }
        .onChange(of: at) { _, n in
            built.insert(n)
            // They scrolled on to another open section and went on from there: nothing on the page moves.
            if nav.adopted == n + 1 { nav.adopted = nil; guide.again = nil; cur = n; return }
            nav.adopted = nil
            if choosing || fromRooms { land(on: n) } else { flow(to: n) }
        }
        .onChange(of: choosing) { _, c in
            fromRooms = c
            c ? backToRooms() : leaveRooms()
            // On the form before the rest was built: that comes as soon as this move is over.
            if !c { Task { try? await Task.sleep(for: .seconds(0.75)); await buildRest() } }
        }
        // A sheet over the page: nothing opens by itself behind it. Once it has gone, the field they were in is outlined again.
        .onChange(of: nav.over) { _, up in up ? hold() : goOn() }
        // Number keys are not as tall as letters.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
            guard let k = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height, k > 100, abs(k - spot.keys) > 2 else { return }
            spot.keys = k
            if FormGuide.typed.contains(LiveRules.place[spot.brought.key] ?? spot.brought.key), Date.now.timeIntervalSince(spot.brought.at) < 0.6 { bring(spot.brought.key) }
        }
        // "Price breakdown" on the bar: the page glides down to it. A finger on the page takes over at any point.
        .onChange(of: bar.priceTick) {
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.8)) { place.scrollTo(edge: .bottom) }
        }
    }

    private func hold() {
        held = (guide.at, .now)
        guide.halt()
    }
    private func goOn() {
        let was = held.key ?? guide.left.flatMap { abs($0.at.timeIntervalSince(held.at)) < 0.6 ? $0.key : nil }
        guard let was, (1...4).contains(cur), Self.part(of: was) == cur else { return }
        guide.soon(0.3) {
            let left = guide.missing(cur + 1)
            guard !nav.over, guide.at == nil, let key = left.contains(was) ? was : left.first else { return }
            guide.outline(key, still: true)
        }
    }

    /// One at a time, so none of them holds the screen for long.
    private func buildRest() async {
        for k in 1...4 where !built.contains(k) {
            try? await Task.sleep(for: .milliseconds(120))
            built.insert(k)
        }
    }

    // MARK: The page

    private var page: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    TicketDrop(open: cur == FoldPart.end) {
                        V19RoomTicket()
                            // Swaps with the moving one in a single frame, so its words are never there twice.
                            .animation(nil) { $0.opacity(away ? 0 : 1) }
                            .padding(.top, 12)
                    }
                    VStack(spacing: 0) {
                        VStack(spacing: 0) { ForEach(0..<5, id: \.self) { k in line(k) } }
                            .opacity(hush ? 0 : 1)
                        Color.clear.frame(height: cur != FoldPart.end && anyLine(at: cur, shut) ? 16 : 0)
                        ForEach(0..<5, id: \.self) { k in form(k) }
                        Fold(open: cur == FoldPart.end) {
                            VStack(spacing: 16) {
                                V19Guarantee()
                                V19GoodToKnow()
                                V19PriceBreakdown()
                            }
                            .padding(.top, 16)
                            .padding(.bottom, 24)
                        }
                        // The last fields can always come up from behind the floating button.
                        Color.clear.frame(height: cur == FoldPart.end ? 0 : FoldPart.under)
                    }
                    // Comes in once whatever was in its place has gone, so no words ever cross.
                    .animation(choosing ? .easeOut(duration: 0.14) : .easeOut(duration: 0.32).delay(0.14)) { $0.opacity(choosing ? FoldPart.unseen : 1) }
                    .offset(y: follow)
                }
                .padding(.horizontal, 16)
                .coordinateSpace(.named("folds"))
                .frame(minHeight: length, alignment: .top)
                .modifier(FoldSlide(y: slide, spot: spot))
            }
            .scrollIndicators(.hidden)
            .scrollPosition($place)
            .scrollDismissesKeyboard(.interactively)
            .onScrollGeometryChange(for: CGPoint.self) { g in
                CGPoint(x: g.contentSize.height + g.contentInsets.top + g.contentInsets.bottom - g.containerSize.height, y: g.contentOffset.y)
            } action: { _, p in
                spot.y = p.y
                spot.far = p.x
                if spot.byHand { track(p.y) }
                aimArrow()
            }
            .onScrollPhaseChange { _, phase in
                spot.byHand = phase == .interacting || phase == .decelerating
                // A finger on the page: nothing opens by itself any more. A section that is closing goes on.
                if phase == .interacting, !nav.closing { guide.own() }
            }
            .onScrollGeometryChange(for: CGFloat.self) { $0.containerSize.height } action: { _, h in spot.view = max(spot.view, h) }
            .onChange(of: guide.wrongAt) { _, t in
                guard let t else { return }
                // After the fields have made room for what they say.
                DispatchQueue.main.async {
                    withAnimation(.smooth(duration: 0.45)) {
                        if LiveRules.onTop.contains(t.key) { place.scrollTo(y: aim(cur)) } else { proxy.scrollTo(t.key, anchor: FormGuide.wrongAnchor) }
                    }
                }
            }
            .onChange(of: guide.target) { _, t in
                guard let t else { return }
                // The section they type in is the one they are on, wherever the page was.
                let part = Self.part(of: t.key)
                if isForm(part, at: cur, shut) { look(at: part) }
                DispatchQueue.main.async { bring(t.key) }
            }
        }
        .padding(.bottom, typing ? KeyBarRow.height : (cur == FoldPart.end ? V19Footer.check : V19Footer.slim))
    }

    /// Which section a field belongs to.
    private static func part(of key: String) -> Int {
        if key.hasPrefix("you.") { return 0 }
        if key.hasPrefix("em.") { return 3 }
        if key.hasPrefix("g.") { return 4 }
        return ["university", "enrolment", "course", "medical"].contains(key) ? 2 : 1
    }

    /// A finished section: one line, with what they filled in.
    private func line(_ k: Int) -> some View {
        let on = isLine(k, at: cur, shut), up = joins(k, at: cur, shut), down = joins(k + 1, at: cur, shut)
        return Fold(open: on) { FoldRow(part: k, done: nav.done.contains(k + 1) || k == 0) { open(k) } }
            .background { FoldFrame(folded: on, up: up, down: down) }
            .padding(.top, on && !up ? 16 : 0)
    }

    /// A section they still have to fill in, or have opened again.
    private func form(_ k: Int) -> some View {
        let on = isForm(k, at: cur, shut)
        return VStack(spacing: 0) {
            Rectangle().fill(Color(hex: 0xF1F3F5))
                .frame(height: on && !leads(k, at: cur, shut) ? FoldPart.band : 0)
                .padding(.horizontal, -16)
                .accessibilityHidden(true)
            Fold(open: on, still: still[k] ?? 0) {
                Group {
                    switch k {
                    case _ where !built.contains(k): Color.clear.frame(height: 400)
                    case 0: ContactFold()
                    case 1: PassportView(edit: false)
                    case 2: StudiesView(edit: false)
                    case 3: EmergencyView(edit: false)
                    default: GuarantorView(edit: false)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { spot.tall[k] = $0 }
            }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("folds")).minY } action: { spot.tops[k] = $0 }
        }
    }

    // MARK: Lines and forms, while part n is the one they are on and the parts in s are finished

    private func finished(but n: Int) -> Set<Int> { Set((1...4).filter { $0 != n && nav.done.contains($0 + 1) }) }
    /// Their own details are filled in before the form starts, so that line is always there.
    private func isLine(_ k: Int, at n: Int, _ s: Set<Int>) -> Bool {
        (0..<5).contains(k) && (n == FoldPart.end || (k != n && (k == 0 || s.contains(k))))
    }
    private func isForm(_ k: Int, at n: Int, _ s: Set<Int>) -> Bool { n != FoldPart.end && (k == n || (k != 0 && !s.contains(k))) }
    /// Theirs in one card, the two people they name in another.
    private func joins(_ k: Int, at n: Int, _ s: Set<Int>) -> Bool { k != 3 && isLine(k, at: n, s) && isLine(k - 1, at: n, s) }
    private func anyLine(at n: Int, _ s: Set<Int>) -> Bool { (0..<5).contains { isLine($0, at: n, s) } }
    /// The first thing on the page has no band above it.
    private func leads(_ k: Int, at n: Int, _ s: Set<Int>) -> Bool { !anyLine(at: n, s) && !(0..<k).contains { isForm($0, at: n, s) } }

    /// Where a line is on the page. Past the last one: where the lines end.
    private func lineTop(_ k: Int, at n: Int, _ s: Set<Int>) -> CGFloat {
        var y: CGFloat = n == FoldPart.end ? 12 + V19RoomTicket.height : 0
        for i in 0..<5 where isLine(i, at: n, s) {
            if !joins(i, at: n, s) { y += 16 }
            if i == k { return y }
            y += FoldRow.height
        }
        return y
    }
    /// Where a form is on the page, or would be if it were still there.
    private func formTop(_ k: Int, at n: Int, _ s: Set<Int>) -> CGFloat {
        var y = lineTop(5, at: n, s) + (n != FoldPart.end && anyLine(at: n, s) ? 16 : 0)
        for i in 0...max(k, 0) {
            let on = isForm(i, at: n, s)
            if on, !leads(i, at: n, s) { y += FoldPart.band }
            if i == k { break }
            if on { y += spot.tall[i] ?? 400 }
        }
        return y
    }

    /// The section they are on is always at the top of the screen.
    private func aim(_ n: Int) -> CGFloat { aim(n, shut) }
    private func aim(_ n: Int, _ s: Set<Int>) -> CGFloat { n < FoldPart.end ? formTop(n, at: n, s) : 0 }
    /// The same, or as far down that section as the missed field they are taken to.
    private func stop(_ n: Int, _ s: Set<Int>) -> CGFloat {
        let start = aim(n, s)
        guard let key = spot.lead, let y = guide.spots[LiveRules.place[key] ?? key], let from = spot.tops[n] else { return start }
        return max(start, start + y - from - lift(key))
    }
    /// How far under the top of the page a field comes to stand: the middle of what is free between the heading and the keys, or
    /// the list that comes up for it.
    private func lift(_ key: String) -> CGFloat {
        FoldHeading.height + max((lowest(key) - FoldHeading.height - V19.fieldHeight) / 2, 8)
    }
    /// Where the keys, or a list, begin.
    private func lowest(_ key: String) -> CGFloat {
        // A half-height list stands a little above the middle.
        let below = FormGuide.types(key) ? spot.keys + KeyBarRow.height : UIScreen.main.bounds.height / 2 + 24
        return spot.view + V19Footer.slim + V19.safeBottom - below
    }

    // MARK: Guiding

    /// Nothing is missing in it. The guarantor needs nothing from the start, so that one counts once they have been there.
    private func settled(_ step: Int) -> Bool { guide.missing(step).isEmpty && (step != 5 || booking.guarantorPicked) }
    /// Which field a section starts on. One they have been in and left unfinished says how much is still missing.
    private func meet(_ n: Int, from was: Int, led: Bool) -> String? {
        guard (1...4).contains(n) else { guide.again = n + 1; return nil }
        let step = n + 1, first = guide.missing(step).first
        guide.again = settled(step) ? step : nil
        guard first != nil, guide.begun(step) || nav.tried.contains(step) else { return nil }
        if led || (was != FoldPart.end && n < was) { nav.tried.insert(step) }
        return led ? first : nil
    }
    /// The first field that needs an answer is outlined as the page arrives. It doesn't open: they have only just got here.
    private func greet(_ n: Int, _ turn: Int) {
        guard turn == spot.turn, (1...4).contains(n), guide.again == nil, guide.at == nil,
              let key = spot.lead ?? guide.missing(n + 1).first else { return }
        guide.outline(key, still: true)
    }
    /// The arrow on "Fill what’s left" points to where that field is.
    private func aimArrow() {
        let step = bar.look == 0 ? 0 : bar.look + 1
        guard nav.tried.contains(step), let key = guide.missing(step).first, let y = guide.spots[LiveRules.place[key] ?? key] else { return }
        // Seen from the button itself, which floats near the bottom.
        let up = y < spot.y + spot.view - 100
        if bar.above != up { bar.above = up }
    }

    // MARK: Moving

    private func open(_ k: Int) {
        guard !choosing else { return }
        guard k != cur else {
            // The one they are on, but they may have scrolled away from it.
            guard !bar.moving else { return }
            Haptics.tap()
            look(at: cur)
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.45)) { place.scrollTo(y: aim(cur)) }
            return
        }
        // Whatever is complete is saved, even if they jump away before it has closed.
        for s in 2...5 where s != k + 1 && cur != FoldPart.end && settled(s) { nav.v19Done.insert(s) }
        // Their own details come up in the sheet, the same as from the first pill. The page stays where it is.
        if k == 0 { Haptics.tap(); nav.enquirySheet = true; return }
        // So does any other finished one. If its form is still open on the page, the page goes there.
        if nav.done.contains(k + 1), !isForm(k, at: cur, shut) { Haptics.tap(); nav.edit(k + 1); return }
        // The step change closes the contact details. Closing them here showed Check your details for one frame.
        nav.goSheet(k + 1)
    }

    /// Both in one update. One after the other, the button could be drawn in between and keep the words of the section before.
    private func look(at k: Int, button: Int? = nil) {
        let b = button ?? k
        guard seen != k || bar.look != b else { return }
        withTransaction(Transaction()) {
            if bar.look != b { bar.look = b }
            if seen != k { seen = k }
        }
    }

    /// The pills follow the page. The section at the reading line, a little below the top, is the current one, and the floating
    /// button goes on from there. Back up at the finished ones, it is the topmost line they can see.
    private func track(_ y: CGFloat) {
        guard !choosing, !typing, !bar.moving, cur != FoldPart.end else { return }
        let forms = (0..<5).filter { isForm($0, at: cur, shut) }
        guard let first = forms.first, let last = forms.last else { return }
        let on = spot.far > 4 && y > spot.far - 4 ? last : forms.last { (spot.tops[$0] ?? .infinity) <= y + 120 } ?? first
        var at = on
        if on == first, y < (spot.tops[first] ?? 0) - 16,
           let line = (1...4).first(where: { isLine($0, at: cur, shut) && lineTop($0, at: cur, shut) + FoldRow.height / 2 >= y }) { at = line }
        look(at: at, button: on)
    }

    /// The next answer comes to their finger, so they never have to scroll for it: the middle of what they can see, and above
    /// the keys when it is one they type. It never goes past the start of its section, so the finished ones stay out of sight.
    private func bring(_ key: String) {
        guard !bar.moving else { spot.late = key; return }
        let id = LiveRules.place[key] ?? key, part = Self.part(of: key)
        guard isForm(part, at: cur, shut), var top = guide.spots[id] else { withAnimation(PassportLine.move) { guide.noted = key }; return }
        // The passport line under the field they leave closes on the way.
        if let was = guide.noted, was != id, let tall = guide.notes[was], let y = guide.spots[was], y < top { top -= tall }
        // So does a red line above it, or one opens there.
        top += guide.shift(above: key)
        let start = formTop(part, at: cur, shut)
        // It stays put for a list when the field is easy to reach already: under the heading, and clear of what comes up.
        if !FormGuide.types(key) {
            let y = top - spot.y
            if spot.y >= start - 1, y >= FoldHeading.height + 8, y + V19.fieldHeight + 12 <= lowest(key) {
                spot.brought = (key, .now)
                withAnimation(PassportLine.move) { guide.noted = key }
                return
            }
        }
        let goal = max(top - lift(key), start, 0)
        // The last fields need something under them to come up that far.
        if goal + spot.view > length { quietly { length = goal + spot.view } }
        spot.brought = (key, .now)
        DispatchQueue.main.async {
            withAnimation(reduceMotion ? .easeOut(duration: 0.15) : .smooth(duration: 0.45)) {
                guide.noted = key
                place.scrollTo(y: goal)
            }
        }
    }

    private func quietly(_ change: () -> Void) {
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still, change)
    }

    /// First the page gets the length to go there. Then it is there, but drawn where it was. Then it folds and slides as one.
    /// A section they have just finished closes into its line first, and only then does the next one go to the top.
    private func flow(to n: Int) {
        guard n != cur else { return }
        if morphing { settle() }
        guide.halt()
        guide.drop()
        guide.note(nil)
        spot.lead = meet(n, from: cur, led: nav.led)
        spot.late = nil
        nav.led = false
        let was = cur, next = finished(but: n), view = max(spot.view, 200)
        // Its line sits above every open section. With one of those still in between (they skipped ahead with the pills) the line
        // is far off the screen, and going past it showed an empty page: then it just fades and the next one slides up.
        let skipped = (0..<max(was, 0)).contains { isForm($0, at: n, next) }
        let closes = n != FoldPart.end && was != FoldPart.end && was != 0 && next.contains(was) && !shut.contains(n) && !skipped
        let last = stop(n, next)
        // With a line above it in the same card, less of that shows: only its empty edge, never its words.
        let goal = closes ? max(0, lineTop(was, at: n, next) - (joins(was, at: n, next) ? 8 : 16)) : last
        spot.turn += 1
        let turn = spot.turn
        bar.moving = true
        quietly {
            // With room to spare: right at the end of the page, the bar changing height pushed it off its place.
            length = max(last, goal, spot.y) + view + V19Footer.check
            still = [:]
            // What closes stays where it is on the screen while it fades.
            for k in 0..<5 where isForm(k, at: was, shut) && !isForm(k, at: n, next) {
                still[k] = (formTop(k, at: n, next) - goal) - (formTop(k, at: was, shut) - spot.y + spot.slid)
            }
        }
        DispatchQueue.main.async {
            guard turn == spot.turn else { return }
            let gap = goal - spot.y + spot.slid
            quietly { place.scrollTo(y: goal); slide = gap }
            DispatchQueue.main.async {
                guard turn == spot.turn else { return }
                withAnimation(move) { bar.look = n; seen = n; cur = n; shut = next; slide = 0 }
                DispatchQueue.main.asyncAfter(deadline: .now() + (reduceMotion ? 0.2 : closes ? FoldPart.handover : FoldPart.seconds + 0.04)) {
                    guard turn == spot.turn else { return }
                    closes ? glide(to: n, turn) : rest(on: n)
                }
            }
        }
    }

    /// The next section goes to the top. If they have taken hold of the page by now, it is theirs.
    private func glide(to n: Int, _ turn: Int) {
        // Picks up from wherever the page is on its way.
        let goal = stop(n, shut), gap = goal - spot.y + spot.slid
        guard !spot.byHand, abs(gap) > 1 else { rest(on: n); return }
        quietly { place.scrollTo(y: goal); slide = gap }
        DispatchQueue.main.async {
            guard turn == spot.turn else { return }
            withAnimation(reduceMotion ? .easeOut(duration: 0.15) : FoldPart.glide) { slide = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { greet(n, turn) }
            DispatchQueue.main.asyncAfter(deadline: .now() + (reduceMotion ? 0.15 : FoldPart.glideSeconds) + 0.04) {
                if turn == spot.turn { rest(on: n) }
            }
        }
    }

    private func rest(on n: Int) {
        bar.moving = false
        guide.ticked = nil
        greet(n, spot.turn)
        if let key = spot.lead, guide.at == key { guide.soon(0.16) { guide.show(key) } }
        spot.lead = nil
        // They tapped a field before the page was there.
        if let key = spot.late { spot.late = nil; bring(key) }
        aimArrow()
        trim(to: n, spot.turn)
    }

    /// Takes the spare room away again, once the page and the bar have really come to rest.
    private func trim(to n: Int, _ turn: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            guard turn == spot.turn else { return }
            guard spot.slid == 0, !spot.byHand, Date.now.timeIntervalSince(spot.brought.at) > 0.6 else { trim(to: n, turn); return }
            quietly { length = n == FoldPart.end ? 0 : max(aim(n), spot.y) + max(spot.view, 200) }
        }
    }

    /// Behind the room page there is nothing to see moving: the page is just there when they come back to it.
    private func land(on n: Int) {
        spot.turn += 1
        let next = finished(but: n)
        guide.halt()
        spot.lead = nil
        _ = meet(n, from: n, led: false)
        let goal = aim(n, next), view = max(spot.view, 200)
        spot.y = goal
        look(at: n)
        bar.moving = false
        quietly { cur = n; shut = next; slide = 0; length = n == FoldPart.end ? 0 : goal + view }
        DispatchQueue.main.async { quietly { place.scrollTo(y: goal) } }
    }

    /// The room card, where it is on the room page.
    private func cardRect() -> CGRect {
        let n = CGFloat(picks.rooms.firstIndex { $0.id == picks.open } ?? 0)
        return CGRect(x: 16, y: picks.topGap + n * (RoomPicks.rowHeight + picks.gap) - picks.offsetY, width: width - 32, height: RoomPicks.ticketHeight)
    }
    private func ticketRect() -> CGRect {
        CGRect(x: 16, y: top + 12 - spot.y, width: width - 32, height: V19RoomTicket.card)
    }

    private func leaveRooms() {
        guard !reduceMotion else {
            quietly { away = false; follow = 0; hush = false; picks.rise = 0; picks.alone = false; picks.gone = true }
            return
        }
        guard cur == FoldPart.end else { goUp(); return }
        quietly { follow = 16; hush = false }
        DispatchQueue.main.async { withAnimation(.easeOut(duration: 0.34).delay(0.17)) { follow = 0 } }
        ride(from: 0, to: 1)
    }
    private func backToRooms() {
        guide.drop()
        guard !reduceMotion else {
            quietly { away = true; picks.rise = 0; picks.alone = false; picks.gone = false }
            return
        }
        guard cur == FoldPart.end else { comeDown(); return }
        quietly { picks.rise = 0; picks.alone = false; picks.unseen = false; picks.gone = false }
        // The room page has just gone to this room, so its place is known on the next turn.
        DispatchQueue.main.async { ride(from: 1, to: 0) }
    }

    /// How far up the room page goes for the picked card to be under the steps row.
    private func climb() -> CGFloat {
        let c = cardRect()
        let seen = c.maxY > V19Steps.height + 40 && c.minY < max(picks.viewport, 300)
        quietly { picks.unseen = !seen }
        return seen ? c.maxY - V19Steps.height + 12 : 160
    }

    /// To a form: the picked card goes up under the top bar, and the form comes up right behind it. One move.
    private func goUp() {
        spot.ride += 1
        let turn = spot.ride, far = climb()
        quietly {
            if picks.rise == 0 { follow = far }
            hush = true
            morphing = false
            picks.lifted = false
            picks.gone = false
            away = false
        }
        picks.alone = true
        DispatchQueue.main.async {
            guard turn == spot.ride else { return }
            withAnimation(move) { picks.rise = far; follow = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + FoldPart.seconds + 0.06) {
                guard turn == spot.ride else { return }
                quietly { picks.gone = true; hush = false }
                // The form is there: the first field shows where to begin.
                greet(cur, spot.turn)
            }
        }
    }

    /// Edit on a form: the same move backwards.
    private func comeDown() {
        spot.ride += 1
        let turn = spot.ride, hidden = picks.gone
        quietly {
            if hidden { picks.alone = true; picks.rise = climb() }
            picks.gone = false
            picks.lifted = false
            morphing = false
            away = true
        }
        // The room page has just gone to this room, so its place is known on the next turn.
        DispatchQueue.main.async {
            guard turn == spot.ride else { return }
            let far = climb()
            if hidden { quietly { picks.rise = far } }
            DispatchQueue.main.async {
                guard turn == spot.ride else { return }
                picks.alone = false
                // Quick, for when they had scrolled back up to them.
                withAnimation(.easeOut(duration: 0.1)) { hush = true }
                withAnimation(move) { picks.rise = 0; follow = far }
            }
        }
    }
    private func ride(from: CGFloat, to: CGFloat) {
        spot.ride += 1
        let turn = spot.ride
        quietly {
            if !morphing { morph = from }
            card = cardRect()
            ticket = ticketRect()
            morphing = true
            away = true
            picks.lifted = true
        }
        DispatchQueue.main.async {
            withAnimation(move) { morph = to }
            DispatchQueue.main.asyncAfter(deadline: .now() + FoldPart.seconds + 0.06) {
                if turn == spot.ride { settle() }
            }
        }
    }
    /// The moving card hands over to the one that stays.
    private func settle() {
        spot.ride += 1
        quietly {
            morphing = false
            picks.lifted = false
            away = choosing
            picks.gone = !choosing
            if choosing { follow = 0 }
        }
    }
}

// MARK: - A folded section

/// The outline of a finished section. Next to another finished one they share a card, with a short line between them.
private struct FoldFrame: View {
    let folded: Bool
    let up: Bool
    let down: Bool
    var body: some View {
        UnevenRoundedRectangle(topLeadingRadius: up ? 0 : 16, bottomLeadingRadius: down ? 0 : 16,
                               bottomTrailingRadius: down ? 0 : 16, topTrailingRadius: up ? 0 : 16, style: .continuous)
            .strokeBorder(V19.border, lineWidth: 1)
            // A shared edge is drawn just outside and cut off there, so only the sides run on.
            .padding(.top, up ? -1 : 0)
            .padding(.bottom, down ? -1 : 0)
            .mask { Rectangle().padding(.horizontal, -20) }
            .animation(folded ? .easeOut(duration: 0.28).delay(0.14) : .easeOut(duration: 0.18)) { $0.opacity(folded ? 1 : 0) }
            .overlay(alignment: .top) {
                V19CardLine().padding(.horizontal, 16)
                    .animation(up ? .easeOut(duration: 0.28).delay(0.14) : .easeOut(duration: 0.1)) { $0.opacity(up ? 1 : 0) }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// A finished section shows what they filled in. One still to come shows its name.
private struct FoldRow: View {
    static let height: CGFloat = 60
    @Environment(Booking.self) var booking
    let part: Int
    let done: Bool
    let open: () -> Void

    private static let icons = ["Check-User", "Check-Home", "Check-School", "Check-Emergency", "Check-Guarantor"]
    private static let names = ["Personal details", "Details", "Study", "Emergency contact", "Guarantor"]

    var body: some View {
        let b = booking, step = part == 0 ? 0 : part + 1
        let value: String = switch part {
        case 0: b.fullName
        case 1: b.city.isEmpty ? "" : [b.city, b.residence].filter { !$0.isEmpty }.joined(separator: ", ")
        case 2: b.university
        case 3: b.relation.isEmpty || b.emName.isEmpty ? b.emName : "\(b.emName) (\(b.relation))"
        default: b.guarantorName
        }
        let kind = [b.email.isEmpty ? "Your personal details" : b.email, "Home address", "Studies", "Emergency contact", "Guarantor"][part]
        // Same words as Check your details when a saved part has nothing in it.
        let missing = done && value.isEmpty, full = done && !value.isEmpty
        let title = full ? value : (missing ? "Not added yet" : Self.names[part])
        Button { open() } label: {
            HStack(spacing: 12) {
                Image(Self.icons[part]).frame(width: 24, height: 24).opacity(done ? 1 : 0.45)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.sauce(size: 14, weight: done ? .semibold : .medium)).foregroundStyle(full ? V19.ink : (missing ? V19.muted : V19.grey))
                        .modifier(FreshWords(step: step, words: title))
                        .frame(height: Sauce.line(14))
                    if done {
                        Text(kind).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
                            .modifier(FreshWords(step: step, words: kind))
                    }
                }
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)
                RowPen(step: step).opacity(done ? 1 : 0)
            }
            .padding(.horizontal, 16)
            .frame(height: Self.height)
            .contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(done ? "\(kind): \(missing ? "not added yet" : value)" : title)
        .accessibilityHint("Opens it here")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Contact details, opened from their row

private struct ContactFold: View {
    @Environment(Booking.self) var booking
    @Environment(FormGuide.self) var guide
    @Environment(Nav.self) var nav
    @Environment(V19Bar.self) var bar
    @State private var first = ""
    @State private var last = ""
    @State private var showDial = false
    @FocusState private var focus: F?
    enum F: Hashable { case first, last, email, mobile }

    private func wrong(_ key: String) -> String? { LiveRules.shown(key, on: 0, booking, nav, guide) }
    private func key(_ f: F) -> String {
        switch f {
        case .first, .last: "you.name"
        case .email: "you.email"
        case .mobile: "you.mobile"
        }
    }

    var body: some View {
        StepScreen(title: "Your personal details", subtitle: "", onContinue: { _ in }) { _ in
            HStack(alignment: .top, spacing: 16) {
                V19Single(error: wrong("you.name")) {
                    FieldBox(label: "First name", text: $first, focus: $focus, id: .first, contentType: .givenName, caps: .words) { focus = .last }
                }
                .marked("you.name")
                V19Single {
                    FieldBox(label: "Last name", text: $last, focus: $focus, id: .last, contentType: .familyName, caps: .words) { focus = .email }
                }
            }
            .fieldSpot("you.name")
            V19Single(error: wrong("you.email")) {
                FieldBox(label: "Email", text: booking.binding(\.email), focus: $focus, id: .email, keyboard: .emailAddress,
                         contentType: .emailAddress, caps: .never, autocorrect: false) { focus = .mobile }
            }
            .marked("you.email")
            .fieldSpot("you.email")
            V19PhoneRow(country: booking.dial, error: wrong("you.mobile")) { focus = nil; showDial = true } number: {
                FieldBox(label: "Mobile number", text: Fmt.phoneBinding(booking.binding(\.mobile), dial: booking.dial.dial), focus: $focus, id: .mobile,
                         keyboard: .phonePad, contentType: .telephoneNumber, caps: .never, autocorrect: false)
            }
            .marked("you.mobile")
            .fieldSpot("you.mobile")
        }
        .modifier(KeyboardNav(focus: $focus, order: [.first, .last, .email, .mobile]))
        .onChange(of: bar.youTick) {
            // A letter taken out in the same instant as the tap counts too.
            if booking.fullName != whole { booking.fullName = whole }
            focus = nil
            if let first = guide.missing(0).first { nav.tried.insert(0); Haptics.error(); guide.visit(first) }
            else { nav.tried.remove(0); Haptics.soft(); bar.you = false }
        }
        .onChange(of: booking.fullName, initial: true) { _, name in
            guard name != whole else { return }
            let parts = name.split(separator: " ", maxSplits: 1).map(String.init)
            first = parts.first ?? ""
            last = parts.count > 1 ? parts[1] : ""
        }
        .onChange(of: whole) { _, w in if booking.fullName != w { booking.fullName = w } }
        .onChange(of: focus) { was, f in
            if let was, f.map(key) != key(was) { guide.leave(key(was)) }
            if let f { guide.point(at: key(f)) }
        }
        .onAppear { guide.openers[0] = { k in focus = k == "you.email" ? .email : k == "you.mobile" ? .mobile : .first } }
        .sheet(isPresented: $showDial) { DialSheet(selection: booking.binding(\.dial)) }
    }

    private var whole: String {
        let a = first.trimmingCharacters(in: .whitespaces), b = last.trimmingCharacters(in: .whitespaces)
        // With only a last name it starts with the space, so the last name is never taken for the first.
        return b.isEmpty ? a : a + " " + b
    }
}

// MARK: - The room card folding into the ticket

/// The card's photo shrinks into the ticket's thumbnail while the card closes up around it and gets its two notches.
private struct RoomToTicket: View, Animatable {
    @Environment(RoomPicks.self) var picks
    @Environment(Booking.self) var booking
    var t: CGFloat
    let card: CGRect
    let ticket: CGRect
    var animatableData: CGFloat { get { t } set { t = newValue } }
    /// The ticket's words are only there for the last bit of the way, so they never cross the photo or the room's own words.
    private var words: CGFloat { min(max((t - 0.9) / 0.09, 0), 1) }

    private func mix(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * t }
    /// The photo gets to its place a little ahead of the card, so the words beside it have room when they come.
    private func ahead(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * (1 - pow(1 - min(max(t, 0), 1), 2.4)) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            V19RoomTicket(bare: true)
                .opacity(words)
            ZStack {
                if let s = picks.face {
                    Color(hex: 0xE9EBEE).overlay { Image(s.image).resizable().scaledToFill().scaleEffect(s.zoom, anchor: s.anchor) }.clipped()
                }
                Color.clear.overlay { Image(booking.roomImage).resizable().scaledToFill() }.clipped().opacity(t)
            }
            .frame(width: ahead(card.width, V19RoomTicket.photo), height: ahead(RoomPicks.ticketPhoto, V19RoomTicket.photo))
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: ahead(16, 10), bottomLeadingRadius: ahead(0, 10),
                                              bottomTrailingRadius: ahead(0, 10), topTrailingRadius: ahead(16, 10), style: .continuous))
            .offset(x: ahead(0, 16), y: ahead(0, 16))
        }
        .frame(width: card.width, height: mix(card.height, ticket.height), alignment: .topLeading)
        .overlay {
            V19Ticket(inset: 0.5, below: 66, notch: t).stroke(V19.border, lineWidth: 1)
        }
        .offset(x: card.minX, y: mix(card.minY, ticket.minY))
    }
}
