import SwiftUI

// MARK: - Change something already filled in
//
// A finished part comes up in a sheet over the page they are on: from its pill, its line, or its row on Check your details.
// They change a copy of their answers. Update puts the copy in its place; closing the sheet any other way leaves everything as it was.
// The page behind never moves, so they go on exactly where they were. Personal details have their own sheet (EnquirySheetHost).

extension Booking {
    /// The answers of one part: 0 their own details, 2 Application, 3 Study, 4 Emergency, 5 Guarantor.
    func take(_ step: Int, from b: Booking) {
        switch step {
        case 0:
            fullName = b.fullName; email = b.email; dial = b.dial; mobile = b.mobile; reach = b.reach
        case 2:
            dob = b.dob; nationality = b.nationality; gender = b.gender; residence = b.residence
            zip = b.zip; address = b.address; city = b.city; state = b.state
        case 3:
            university = b.university; course = b.course; enrolment = b.enrolment
            medical = b.medical; medicalInfo = b.medicalInfo
        case 4:
            relation = b.relation; emTitle = b.emTitle; emName = b.emName; emEmail = b.emEmail
            emDial = b.emDial; emMobile = b.emMobile; emDob = b.emDob
            sameAddress = b.sameAddress; emCountry = b.emCountry; emZip = b.emZip
            emAddress = b.emAddress; emCity = b.emCity; emState = b.emState
        case 5:
            guarantorChoice = b.guarantorChoice; guarantorPicked = b.guarantorPicked
            gRelation = b.gRelation; gTitle = b.gTitle; gName = b.gName; gEmail = b.gEmail
            gDial = b.gDial; gMobile = b.gMobile; gDob = b.gDob
            gSameAddress = b.gSameAddress; gCountry = b.gCountry; gZip = b.gZip
            gAddress = b.gAddress; gCity = b.gCity; gState = b.gState
        default: break
        }
    }
    /// Nothing in this part is different from `b`. What isn't asked right now doesn't count.
    func same(_ step: Int, as b: Booking) -> Bool {
        switch step {
        case 2:
            return dob == b.dob && nationality == b.nationality && gender == b.gender && residence == b.residence
                && zip == b.zip && address == b.address && city == b.city && state == b.state
        case 3:
            return university == b.university && course == b.course && enrolment == b.enrolment
                && medical == b.medical && (!medical || medicalInfo == b.medicalInfo)
        case 4:
            return relation == b.relation && emTitle == b.emTitle && emName == b.emName && emEmail == b.emEmail
                && emDial == b.emDial && emMobile == b.emMobile && emDob == b.emDob && sameAddress == b.sameAddress
                && emCountry == b.emCountry && emZip == b.emZip && emAddress == b.emAddress && emCity == b.emCity && emState == b.emState
        case 5:
            guard guarantorChoice == b.guarantorChoice else { return false }
            return guarantorChoice == 0 || (gRelation == b.gRelation && gTitle == b.gTitle && gName == b.gName && gEmail == b.gEmail
                && gDial == b.gDial && gMobile == b.gMobile && gDob == b.gDob && gSameAddress == b.gSameAddress
                && gCountry == b.gCountry && gZip == b.gZip && gAddress == b.gAddress && gCity == b.gCity && gState == b.gState)
        default:
            return fullName == b.fullName && email == b.email && dial == b.dial && mobile == b.mobile
        }
    }
    /// All of it: the emergency contact is checked against their own name and number.
    func copy() -> Booking {
        let b = Booking()
        for step in [0, 2, 3, 4, 5] { b.take(step, from: self) }
        return b
    }
}

/// The part being changed, on a copy. The form in the sheet is the page's own form. It only sees the copy.
final class EditDraft {
    let step: Int
    let booking: Booking
    /// What it was when the sheet came up. Update wakes up once something is different.
    let was: Booking
    let nav = Nav()
    let guide = FormGuide()
    /// The sheet keeps Save above the keys, so the page's Next and Done row isn't needed.
    let keys = KeyBar()

    init(step: Int, of b: Booking) {
        self.step = step
        booking = b.copy()
        was = b.copy()
        nav.booking = booking
        nav.sheetStep = step
        guide.nav = nav
        guide.onFinish = { [weak guide] _ in guide?.note(nil) }
    }

    var title: String {
        switch step {
        case 2: "Your application details"
        case 3: "Your study details"
        case 4: "Your emergency contact"
        default: "Your guarantor details"
        }
    }
}

extension Nav {
    /// Something is up over the page: their own details, or a finished part.
    var over: Bool { enquirySheet || editing != nil }

    /// A finished part, in the sheet.
    func edit(_ step: Int) {
        guard editing == nil, let booking else { return }
        // The keys go first, so the sheet doesn't rise on top of them.
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        let draft = EditDraft(step: step, of: booking)
        draft.nav.saved = { [weak self, weak draft] in
            guard let self, let draft, editing === draft else { return }
            booking.take(step, from: draft.booking)
            v19Done.insert(step)
            tried.remove(step)
            Haptics.success()
            editing = nil
            tick(step)
        }
        fresh = nil
        editing = draft
    }
    /// From a row on Check your details. If something was cleared since, the page itself opens and shows what.
    func change(_ step: Int) { done.contains(step) ? edit(step) : editFromReview(step) }

    /// Its row shows a tick where the pen is, long enough to be seen once the sheet has gone.
    func tick(_ step: Int) {
        fresh = step
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in if self?.fresh == step { self?.fresh = nil } }
    }
}

/// The pen at the end of a row. Right after Save it is the green tick for a moment.
struct RowPen: View {
    @Environment(Nav.self) private var nav
    let step: Int
    var body: some View {
        let on = nav.fresh == step
        ZStack {
            EditPen()
                .opacity(on ? 0 : 1)
                .animation(.easeOut(duration: 0.2).delay(on ? 0.16 : 0.1), value: on)
            OutlinedTick()
                .opacity(on ? 1 : 0)
                .animation(.easeOut(duration: 0.24).delay(on ? 0.26 : 0), value: on)
        }
    }
}

/// The new answer fades in where the old one was, as the sheet leaves. At any other time the words are simply there.
struct FreshWords: ViewModifier {
    @Environment(Nav.self) private var nav
    let step: Int
    let words: String
    func body(content: Content) -> some View {
        content
            .contentTransition(.opacity)
            .animation(nav.fresh == step ? .easeOut(duration: 0.26).delay(0.16) : nil, value: words)
    }
}

// MARK: - The sheet

struct EditSheetHost: View {
    @Environment(Nav.self) private var nav
    /// How far the keys reach up from the home-bar area.
    @State private var lift: CGFloat = 0
    @State private var height: CGFloat = 640
    @State private var drag: CGFloat = 0
    @State private var dragFrom: CGPoint?
    @State private var dragsSheet = false
    @State private var scrolled = false

    var body: some View {
        GeometryReader { geo in
            // What of the sheet is behind the keys. It only moves with them, so nothing is laid out again on the way.
            let under = lift > 0 ? max(height - (geo.size.height - lift - 4), 0) : 0
            ZStack(alignment: .bottom) {
                if let draft = nav.editing {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture { close() }
                        .transition(.opacity)
                        .zIndex(0)
                    EditSheet(draft: draft, limit: geo.size.height - SheetCross.room, under: under, typing: lift > 0, scrolled: $scrolled)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
                        .background(alignment: .top) {
                            Color.white
                                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous))
                                .shadow(color: .black.opacity(0.12), radius: 12, y: -4)
                                // White behind the keys' round corners too.
                                .padding(.bottom, -lift - 120)
                                .ignoresSafeArea(edges: .bottom)
                        }
                        .accessibilityAddTraits(.isModal)
                        .accessibilityAction(.escape) { close() }
                        .crossAbove(geo.size.height - height + under - lift >= SheetCross.room - 8, close: close)
                        .offset(y: drag + under - lift)
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 12)
                                .onChanged { v in
                                    if dragFrom != v.startLocation { dragFrom = v.startLocation; dragsSheet = lift == 0 && !scrolled }
                                    if dragsSheet { drag = max(v.translation.height, 0) }
                                }
                                .onEnded { v in
                                    dragFrom = nil
                                    guard dragsSheet else {
                                        // Pulled down from the top while typing: the keys go first, the sheet stays.
                                        if lift > 0 && !scrolled && v.translation.height > 60 { hideKeys() }
                                        return
                                    }
                                    if v.translation.height > 120 || v.predictedEndTranslation.height > 260 { close() }
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { drag = 0 }
                                }
                        )
                        .transition(.offset(y: height + V19.safeBottom + 24 + SheetCross.room))
                        .zIndex(1)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
            // On its way out it no longer takes taps, so the page behind answers at once.
            .allowsHitTesting(nav.editing != nil)
            .animation(.spring(response: 0.42, dampingFraction: 0.9), value: nav.editing?.step)
            .onChange(of: nav.editing?.step) { _, s in if s != nil { scrolled = false } }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
                guard nav.editing != nil, let keys = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
                withAnimation(EnquirySheetHost.keys) { lift = max(keys.height - V19.safeBottom, 0) }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(EnquirySheetHost.keys) { lift = 0 }
            }
        }
        // The system would move the sheet on its own clock; the lift above does it instead.
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private func close() {
        hideKeys()
        nav.editing = nil
    }
    private func hideKeys() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// As tall as what is in it, up to a limit; then it scrolls. Laid out directly, so the sheet grows in the same frame as a note or
/// a line of words that opens inside it.
private struct Hug: Layout {
    let limit: CGFloat
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let v = subviews.first else { return .zero }
        let s = v.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? s.width, height: min(s.height, max(limit, 0)))
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}

private struct EditSheet: View {
    let draft: EditDraft
    /// The tallest it can be.
    let limit: CGFloat
    /// This much of it is behind the keys. Save moves up by it, and the form can scroll by it.
    let under: CGFloat
    let typing: Bool
    @Binding var scrolled: Bool

    /// The heading, and Save's area: 12, 48, 8.
    private static let head: CGFloat = 28 + 22 + 12
    private static let foot: CGFloat = 68
    @State private var place = ScrollPosition(edge: .top)
    @State private var spot = Spot()
    /// Extra length at the end, so the last field can come up from behind the keys.
    @State private var tail: CGFloat = 0
    /// There is more of the form under Save.
    @State private var more = false
    private final class Spot { var y: CGFloat = 0, form: CGFloat = 0, view: CGFloat = 0, turn = 0 }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Capsule().fill(Color(hex: 0xD9DCE1)).frame(width: 36, height: 4)
                    .padding(.top, 8)
                    .accessibilityHidden(true)
                Text(draft.title).font(.sauce(size: 18, weight: .bold)).foregroundStyle(V19.heading)
                    .frame(maxWidth: .infinity, minHeight: 22, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
            }
            .frame(height: Self.head, alignment: .top)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color(hex: 0xE9EBEE)).frame(height: 1)
                    .opacity(scrolled ? 1 : 0)
                    .animation(.easeOut(duration: 0.2), value: scrolled)
            }
            Hug(limit: limit - Self.head - Self.foot) {
                ScrollView {
                    VStack(spacing: 0) {
                        form
                            .coordinateSpace(.named("folds"))
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { spot.form = $0; look() }
                        Color.clear.frame(height: tail)
                    }
                }
                .scrollPosition($place)
                .scrollDismissesKeyboard(.interactively)
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, y in spot.y = y; look() }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { spot.view = $0; look() }
            }
            PrimaryButton(title: "Update", off: draft.booking.same(draft.step, as: draft.was)) { draft.nav.continueTick += 1 }
                .environment(\.v10Look, true)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)
                // The same soft edge as the bookform's bar, only while there is more of the form under it.
                .background { Color.white.shadow(color: V19.trayShadow.opacity(more ? 0.18 : 0), radius: 2, y: -1) }
                .offset(y: -under)
                .zIndex(1)
        }
        .onChange(of: under) { _, now in settle(now) }
        .onChange(of: draft.guide.target) { _, t in if let t { bring(t.key) } }
        .onChange(of: draft.guide.wrongAt) { _, t in
            guard let t else { return }
            // After the fields have made room for what they say.
            DispatchQueue.main.async { bring(t.key, notes: false) }
        }
    }

    /// The page's own form, on the copy.
    private var form: some View {
        Group {
            switch draft.step {
            case 2: PassportView(edit: false)
            case 3: StudiesView(edit: false)
            case 4: EmergencyView(edit: false)
            default: GuarantorView(edit: false)
            }
        }
        .environment(draft.booking)
        .environment(draft.nav)
        .environment(draft.guide)
        .environment(draft.keys)
        .environment(\.v19Editing, true)
        .environment(\.v19Look, true)
        .environment(\.v19Final, true)
        .environment(\.v19OnePage, true)
        .environment(\.v19RowHeight, V19.fieldHeight)
        .environment(\.inBookSheet, true)
        .environment(\.v10Look, true)
        .environment(\.stepInset, 16)
    }

    private func look() {
        let on = spot.y > 2, rest = spot.form + tail - spot.y - (spot.view - under) > 26
        if scrolled != on { scrolled = on }
        if more != rest { more = rest }
    }

    /// The keys came up or went down: the field they are in stays in the middle of what is left.
    private func settle(_ now: CGFloat) {
        spot.turn += 1
        let turn = spot.turn
        if now > tail { tail = now }
        DispatchQueue.main.async {
            guard turn == spot.turn else { return }
            if now > 0, let key = draft.guide.target?.key { bring(key, with: EnquirySheetHost.keys); return }
            let end = max(spot.form + now - spot.view, 0)
            if spot.y > end { withAnimation(EnquirySheetHost.keys) { place.scrollTo(y: end) } }
        }
        // The spare length goes once nothing is moving any more.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { if turn == spot.turn, tail > now { tail = now } }
    }

    /// A field comes to the middle while they type. Without the keys it only moves if it isn't in view.
    private func bring(_ key: String, with move: Animation = .smooth(duration: 0.45), notes: Bool = true) {
        let guide = draft.guide, at = LiveRules.place[key] ?? key
        let end = max(spot.form + (typing ? tail : 0) - spot.view, 0), sees = spot.view - under
        var y = spot.y
        if let top = guide.spots[at] {
            if typing { y = top - max((sees - V19.fieldHeight) / 2, 8) }
            else if top - 16 < spot.y { y = top - 16 }
            else if top + V19.fieldHeight + 24 > spot.y + sees { y = top + V19.fieldHeight + 24 - sees }
        }
        y = min(max(y, 0), end)
        withAnimation(move) {
            if notes { guide.noted = key }
            if abs(y - spot.y) > 1 { place.scrollTo(y: y) }
        }
    }
}
