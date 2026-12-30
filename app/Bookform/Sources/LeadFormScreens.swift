import SwiftUI
import UIKit

// MARK: - Lead form · pinned notes (Figma v14), in code
//
// One card per step. A step moves on by itself once its answer is filled in and correct:
// name → Next on the keyboard, email + mobile → when the 10th digit goes in, reach → shortly after a tap.
// Then all three come together on one card to check, with a single Confirm.
// Swipe a card left to move on (in this prototype it always lets you, to walk the flow quickly), right to go back.

enum LeadTheme {
    static let blue = Color(hex: 0x2D58A0)
    static let ink = Color(hex: 0x1F2A37)
    static let hairline = Color(hex: 0xEBEBEB)
    static let tray = Color(hex: 0xFBF7F0)
    static let grey = Color(hex: 0x6B7280)
    static let mute = Color(hex: 0x9CA3AF)
    static let rest = Color(hex: 0xA9B0BA)
    static let tile = Color(hex: 0xDDE1E6)
    static let hair = Color(hex: 0xEEF0F3)
    static let ok = Color(hex: 0x0E9F6E)
    static let error = Color(hex: 0xDC2626)
    static let navy = Color(red: 0.02, green: 0.07, blue: 0.22)
    static let guaranteeBrown = Color(hex: 0x7A4E17)
}

enum LeadMotion {
    /// Testing only: launch with LEAD_SLOWMO=6 to watch every move in slow motion.
    static let slow = Double(ProcessInfo.processInfo.environment["LEAD_SLOWMO"] ?? "") ?? 1
    /// Cards: a soft, slightly heavy spring, like a sheet of paper.
    static let card = Animation.spring(response: 0.56 * slow, dampingFraction: 0.86)
    /// Field states: quick and settled.
    static let field = Animation.spring(response: 0.32 * slow, dampingFraction: 0.9)
    /// The ring around the step badge.
    static let ring = Animation.spring(response: 0.7 * slow, dampingFraction: 0.92)
    /// A finished card sliding out to the side of the stack.
    static let tuckOut = Animation.spring(response: 0.42 * slow, dampingFraction: 0.9)
    /// …and sliding back in at the back of the stack.
    static let tuckIn = Animation.spring(response: 0.56 * slow, dampingFraction: 0.84)
    /// Letting go of a drag that didn't go far enough.
    static let snapBack = Animation.spring(response: 0.42 * slow, dampingFraction: 0.72)
}

// MARK: - Screen

struct PinnedLeadView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @FocusState var focus: LeadField?
    enum LeadField: Hashable { case name, lastName, email, mobile, question }

    // Today's lead form fields, unchanged
    @State var name = ""
    @State var email = ""
    @State var mobile = ""
    @State var dial = Countries.india
    @State var reach: Set<String> = []

    // Flow
    @State var step = 0                 // 0 name · 1 email + mobile · 2 reach · 3 all together
    @State var outCard: Int?            // the card swinging out to the side on its way to the back (or front)
    @State var outOnTop = true          // forward: it leaves on top · back: it leaves underneath
    @State var tuck: DispatchWorkItem?
    @State var doneSteps: Set<Int> = []
    @State var celebrating = false      // the short ✓ moment before a card moves on
    @State var pending: DispatchWorkItem?
    @State var heights: [Int: CGFloat] = [:]
    @State var deckWidth: CGFloat = 354
    @State var drag: CGFloat = 0
    @State var shakes = [0, 0, 0]
    @State var emailError: String?
    @State var showDial = false
    @State var sending = false
    @State var sent = false

    var review: Bool { step == 3 }
    var nameValid: Bool { name.trimmingCharacters(in: .whitespaces).count >= 2 }
    var emailValid: Bool { Validate.email(email) }
    var phoneComplete: Bool { dial.dial == "+91" ? mobile.count == 10 : mobile.count >= 8 }
    var firstName: String { name.split(separator: " ").first.map(String.init) ?? "" }

    func stepValid(_ s: Int) -> Bool {
        switch s {
        case 0: nameValid
        case 1: emailValid && phoneComplete
        case 2: !reach.isEmpty
        default: true
        }
    }

    var body: some View {
        ZStack {
            BlueprintBackground()
            VStack(spacing: 0) {
                LeadTopBar(back: back, edit: { focus = nil; dismiss() })
                ScrollView {
                    VStack(spacing: 0) {
                        header
                        cardStack.padding(.top, review ? 44 : 40)
                    }
                    // When the keyboard comes or goes on its own (a tap, a drag), the subtext folding
                    // and the cards moving up share one spring. Moves already animated keep theirs.
                    .transaction(value: compact) { t in
                        if t.animation == nil { t.animation = LeadMotion.card }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 28)
                }
                .scrollDisabled(!review)
                .scrollClipDisabled()
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .scrollIndicators(.hidden)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if review { footer.transition(.move(edge: .bottom).combined(with: .opacity)) }
        }
        .ignoresSafeArea(.keyboard, edges: review ? [] : .bottom)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showDial) { DialSheet(selection: $dial) }
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-fillLead") {
                name = "Priya Sharma"; email = "priya.sharma@gmail.com"; mobile = "9876543210"; reach = ["WhatsApp"]
                doneSteps = [0, 1, 2]; step = 3
                return
            }
            // Keyboard comes up as the screen slides in, so they can start typing straight away.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { if step == 0 { focus = .name } }
        }
        .onChange(of: mobile) { _, _ in mobileChanged() }
        .onChange(of: email) { _, _ in if emailError != nil { withAnimation(LeadMotion.field) { emailError = nil } } }
    }

    // MARK: Header

    var header: some View {
        VStack(spacing: 0) {
            LaurelRating()
                .frame(height: review ? 0 : 20)
                .opacity(review ? 0 : 1)
                .scaleEffect(review ? 0.9 : 1)
                .padding(.top, review ? 8 : 20)
                .padding(.bottom, review ? 0 : 12)
            Text(review ? (firstName.isEmpty ? "Almost there" : "Almost there, \(firstName)") : "\(Prototype.property)’s a great pick\nWe’ll take it from here")
                .font(.sauce(size: 28, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .contentTransition(.opacity)
            Text(review ? "Check your details below.\nAn Amber expert will be in touch soon." : "Share your details and an Amber expert\nwill get back to you.")
                .font(.sauce(size: 15))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.82))
                .contentTransition(.opacity)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                // While typing, the subtext folds away so the card glides up clear of the keyboard
                .frame(height: compact ? 0 : nil, alignment: .top)
                .opacity(compact ? 0 : 1)
                .clipped()
        }
        .frame(maxWidth: .infinity)
    }

    var compact: Bool { focus != nil && !review }

    // MARK: Cards

    var frontHeight: CGFloat { heights[min(step, 2)] ?? 152 }

    /// The three cards are one stack. A finished card slides out to the side and tucks in at the back,
    /// so the next one is always on top; on review they come together as one card.
    var cardStack: some View {
        ZStack(alignment: .top) {
            if review {
                reviewCard
                    .compositingGroup()
                    .shadow(color: LeadTheme.navy.opacity(0.28), radius: 16, y: 14)
                    .shadow(color: LeadTheme.navy.opacity(0.12), radius: 2, y: 2)
                    .transition(.asymmetric(insertion: .leadCardsTogether, removal: .opacity))
                    .zIndex(60)
            } else {
                ForEach(0..<3, id: \.self) { c in deckCard(c) }
            }
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { w in deckWidth = w }
        // The notch: a round bite out of the card's top edge, so the badge sits in the blue
        .mask {
            ZStack(alignment: .top) {
                Rectangle().padding(-900)
                Circle().frame(width: 46, height: 46).offset(y: -23).blendMode(.destinationOut)
            }
            .compositingGroup()
        }
        // The badge and its progress ring stay put while the cards move under it
        .overlay(alignment: .top) {
            StepMedal(icon: ["person", "envelope", "bubble.left", "checkmark"][step],
                      done: celebrating || review,
                      progress: review ? 1 : CGFloat(doneSteps.count) / 3)
                .offset(y: -22)
        }
    }

    func deckCard(_ c: Int) -> some View {
        let pos = (c - step + 3) % 3                    // 0 front · 1 just behind · 2 at the back
        let isOut = outCard == c
        let front = pos == 0 && !isOut
        let showContent = front || isOut
        let pose = isOut
            ? LeadCardPose(x: -(deckWidth + 40), y: 18, rotation: -7, scale: 0.96)
            : [LeadCardPose(),
               LeadCardPose(x: 3, y: 8, rotation: 2.2, scale: 0.97),
               LeadCardPose(x: -3, y: 13, rotation: -1.6, scale: 0.94)][pos]
        // Order only flips while the moving card is clear of the stack, so it never pops through.
        let z: Double = isOut ? (outOnTop ? 100 : 5) : [50, 40, 30][pos]

        return RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.white)
            // Cards behind are blank sheets the size of the front card
            .frame(height: showContent ? (heights[c] ?? 152) : frontHeight)
            .overlay(alignment: .top) {
                card(for: c)
                    .fixedSize(horizontal: false, vertical: true)
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { h in
                        guard h > 0, abs(h - (heights[c] ?? 0)) > 0.5 else { return }
                        withAnimation(LeadMotion.card) { heights[c] = h }
                    }
                    .opacity(showContent ? 1 : 0)
                    .allowsHitTesting(front)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .compositingGroup()
            .shadow(color: LeadTheme.navy.opacity(pos == 0 || isOut ? 0.28 : 0.2), radius: 16, y: 14)
            .shadow(color: LeadTheme.navy.opacity(0.12), radius: 2, y: 2)
            .modifier(Shake(animatableData: CGFloat(shakes[c])))
            .rotationEffect(.degrees(front ? Double(drag / 26) : 0), anchor: .bottom)
            .offset(x: front ? drag : 0)
            .modifier(pose)
            .zIndex(z)
            .accessibilityHidden(!front)
            .gesture(swipe, including: front ? .all : .subviews)
            .transition(.opacity)
    }

    @ViewBuilder
    func card(for s: Int) -> some View {
        switch s {
        case 0:
            LeadCard(title: "Your name") { nameField }
        case 1:
            LeadCard(title: "Your contact details") {
                VStack(spacing: 18) {
                    emailField
                    mobileField
                }
            }
        case 2:
            LeadCard(title: "Best way to reach you") {
                ReachTiles(selection: $reach) { reachChanged() }
            }
        default:
            reviewCard
        }
    }

    var reviewCard: some View {
        VStack(spacing: 20) {
            nameField
            Rectangle().fill(LeadTheme.hair).frame(height: 1)
            VStack(spacing: 18) {
                emailField
                mobileField
            }
            Rectangle().fill(LeadTheme.hair).frame(height: 1)
            VStack(alignment: .leading, spacing: 12) {
                Text("Best way to reach you").font(.sauce(size: 15, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                ReachTiles(selection: $reach) {}
            }
        }
        .padding(.top, 38)
        .padding(.horizontal, 20)
        .padding(.bottom, 22)
        .frame(maxWidth: .infinity)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: Fields

    var nameField: some View {
        FloatField(label: "Full name", text: $name, focus: $focus, id: .name,
                   contentType: .name, caps: .words, submit: review ? .done : .next,
                   valid: nameValid && (focus != .name || celebrating)) {
            if review { focus = nil } else { nameSubmitted() }
        }
    }

    var emailField: some View {
        FloatField(label: "Email", text: $email, focus: $focus, id: .email,
                   keyboard: .emailAddress, contentType: .emailAddress, caps: .never, autocorrect: false,
                   submit: .next, valid: emailValid, error: emailError) {
            emailSubmitted()
        }
    }

    var mobileField: some View {
        FloatField(label: "Mobile number", text: Fmt.phoneBinding($mobile, dial: dial.dial), focus: $focus, id: .mobile,
                   keyboard: .phonePad, contentType: .telephoneNumber, caps: .never, autocorrect: false,
                   valid: Validate.mobileTick(mobile),
                   leading: AnyView(DialButton(country: dial) { showDial = true }))
    }

    // MARK: Footer

    var footer: some View {
        PrimaryButton(title: "Confirm", loading: sending) { confirm() }
            .environment(\.v10Look, true)
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 6)
            .background {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: LeadTheme.navy.opacity(0.18), radius: 16, y: -2)
                    .ignoresSafeArea(edges: .bottom)
            }
    }

    // MARK: Flow

    func nameSubmitted() {
        if nameValid { complete(0) } else { keepFocus(.name); nudge() }
    }

    /// Sets focus now and again on the next run loop, after SwiftUI's own Return handling.
    func keepFocus(_ f: LeadField) {
        focus = f
        DispatchQueue.main.async { if focus != f { focus = f } }
    }

    func emailSubmitted() {
        if emailValid {
            if step == 1 && phoneComplete { complete(1) } else { keepFocus(.mobile) }
        } else if !email.isEmpty {
            withAnimation(LeadMotion.field) { emailError = "Check this email, it looks incomplete" }
            keepFocus(.email)
            nudge()
        } else {
            keepFocus(.email)
            nudge()
        }
    }

    func mobileChanged() {
        guard step == 1, phoneComplete, focus == .mobile else { return }
        if emailValid {
            // Let the last digit land before the card moves on.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { if step == 1 && phoneComplete { complete(1) } }
        } else {
            if !email.isEmpty { withAnimation(LeadMotion.field) { emailError = "Check this email, it looks incomplete" } }
            focus = .email
        }
    }

    func reachChanged() {
        pending?.cancel()
        guard step == 2, !reach.isEmpty else { return }
        // A short pause, so they can tick a second way before the card moves on.
        let item = DispatchWorkItem { complete(2) }
        pending = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85, execute: item)
    }

    func complete(_ k: Int) {
        guard step == k, !celebrating else { return }
        pending?.cancel()
        Haptics.soft()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) { celebrating = true }
        withAnimation(LeadMotion.ring) { _ = doneSteps.insert(k) }
        // Return drops the keyboard in SwiftUI; hand focus straight to the next card's field
        // (already there, behind) so the keyboard stays up and only changes layout.
        if k == 0 { keepFocus(emailValid ? .mobile : .email) }
        let item = DispatchWorkItem { go(to: k + 1) }
        pending = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55 * LeadMotion.slow, execute: item)
    }

    func go(to s: Int) {
        guard s != step, (0...3).contains(s) else { return }
        pending?.cancel()
        // Finish any card still on its way round before starting the next move.
        tuck?.cancel()
        if outCard != nil { withAnimation(LeadMotion.tuckIn) { outCard = nil } }

        let from = step
        let forward = s > from
        let next: LeadField? = switch s {
        case 0: .name
        case 1: forward ? (emailValid ? .mobile : .email) : .mobile
        default: nil
        }

        // Into or out of review, the cards come together (or apart) rather than tuck.
        if s == 3 || from == 3 {
            withAnimation(LeadMotion.card) {
                if !forward { doneSteps = doneSteps.filter { $0 < s } }
                step = s
                celebrating = false
                drag = 0
                focus = next
            }
            return
        }

        if forward {
            // The finished card slides out on top while the next one lifts to the front.
            // Focus moves in the same update, so the keyboard stays up and only changes type.
            withAnimation(LeadMotion.tuckOut) {
                outOnTop = true
                outCard = from
                step = s
                celebrating = false
                drag = 0
                focus = next
            }
            if let next { DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) { if focus != next { focus = next } } }
            // Once it is clear of the stack, it tucks in at the back.
            afterTuck { withAnimation(LeadMotion.tuckIn) { outCard = nil } }
        } else {
            // Going back: the card at the back slides out underneath, then comes round to the front.
            withAnimation(LeadMotion.tuckOut) {
                outOnTop = false
                outCard = s
                doneSteps = doneSteps.filter { $0 < s }
                celebrating = false
                drag = 0
            }
            afterTuck {
                withAnimation(LeadMotion.tuckIn) {
                    outCard = nil
                    step = s
                    focus = next
                }
            }
        }
    }

    func afterTuck(_ work: @escaping () -> Void) {
        let item = DispatchWorkItem(block: work)
        tuck = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.27 * LeadMotion.slow, execute: item)
    }

    func back() {
        if step == 0 {
            focus = nil
            dismiss()
        } else {
            Haptics.tap()
            go(to: step - 1)
        }
    }

    func nudge() {
        Haptics.error()
        guard step < 3 else { return }
        withAnimation(.linear(duration: 0.42)) { shakes[step] += 1 }
    }

    func confirm() {
        focus = nil
        sending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            sending = false
            Haptics.success()
            LeadHandoff.toBookform(name: name, email: email, mobile: mobile, dial: dial, reach: reach,
                                   booking: booking, nav: nav, toast: toast)
        }
    }

    // Drag the card: left to move on, right to go back. It follows the finger and tilts a little.
    var swipe: some Gesture {
        DragGesture(minimumDistance: 16)
            .onChanged { v in
                guard !celebrating, abs(v.translation.width) > abs(v.translation.height) else { return }
                let x = v.translation.width
                let canForward = stepValid(step) || !Prototype.requireFields
                let canBack = step > 0
                drag = (x < 0 && !canForward) || (x > 0 && !canBack) ? x * 0.22 : x
            }
            .onEnded { v in
                let fling = v.translation.width + (v.predictedEndTranslation.width - v.translation.width) * 0.35
                let canForward = stepValid(step) || !Prototype.requireFields
                if fling < -110 && canForward {
                    Haptics.soft()
                    withAnimation(LeadMotion.ring) { _ = doneSteps.insert(step) }
                    go(to: step + 1)
                } else if fling > 110 && step > 0 {
                    Haptics.tap()
                    go(to: step - 1)
                } else {
                    withAnimation(LeadMotion.snapBack) { drag = 0 }
                }
            }
    }
}

// MARK: - Card

struct LeadCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 18) {
            Text(title)
                .font(.sauce(size: 20, weight: .bold))
                .foregroundStyle(LeadTheme.ink)
            content
        }
        .padding(.top, 34)
        .padding(.horizontal, 20)
        .padding(.bottom, 22)
        .frame(maxWidth: .infinity)
    }
}

struct LeadCardPose: ViewModifier {
    var x: CGFloat = 0
    var y: CGFloat = 0
    var rotation: Double = 0
    var scale: CGFloat = 1
    var opacity: Double = 1

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .rotationEffect(.degrees(rotation))
            .offset(x: x, y: y)
            .opacity(opacity)
    }
}

extension AnyTransition {
    /// Lifts off the pile behind: from the tilted back position to flat and in front.
    static var leadCardFromPile: AnyTransition {
        .modifier(active: LeadCardPose(x: 3, y: 9, rotation: 2.2, scale: 0.97, opacity: 0), identity: LeadCardPose())
    }
    /// The review card settling over the stack, as the three cards come together.
    static var leadCardsTogether: AnyTransition {
        .modifier(active: LeadCardPose(y: 10, scale: 0.97, opacity: 0), identity: LeadCardPose())
    }
    /// Slides off to the left with a small turn, like a note pulled off the board.
    static var leadCardAway: AnyTransition {
        .modifier(active: LeadCardPose(x: -470, y: -26, rotation: -11, scale: 1, opacity: 1), identity: LeadCardPose())
    }
}

struct Shake: GeometryEffect {
    var amount: CGFloat = 7
    var shakes: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: amount * sin(animatableData * .pi * shakes * 2), y: 0))
    }
}

// MARK: - Step badge

/// Sits in the notch on the card's top edge. The thin ring fills a third per finished step;
/// the disc turns pink with a tick for a moment when a step is done.
struct StepMedal: View {
    let icon: String
    let done: Bool
    let progress: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: max(progress, 0.001))
                .stroke(Color.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 37, height: 37)
                .opacity(progress > 0 ? 1 : 0)
            Circle()
                .fill(done ? Theme.amberPink : Color.white)
                .frame(width: 30, height: 30)
                .shadow(color: LeadTheme.navy.opacity(0.28), radius: 3, y: 2)
                .keyframeAnimator(initialValue: CGFloat(1), trigger: done) { view, scale in
                    view.scaleEffect(scale)
                } keyframes: { _ in
                    SpringKeyframe(1.16, duration: 0.16, spring: .snappy)
                    SpringKeyframe(1.0, duration: 0.4, spring: .bouncy)
                }
            Image(systemName: done ? "checkmark" : icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(done ? Color.white : Theme.amberPink)
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(width: 44, height: 44)
        .animation(LeadMotion.ring, value: progress)
        .animation(.easeOut(duration: 0.2), value: done)
    }
}

// MARK: - Field (outlined, label floats up into the border)

struct FloatField<F: Hashable>: View {
    let label: String
    @Binding var text: String
    var focus: FocusState<F?>.Binding
    let id: F
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType? = nil
    var caps: TextInputAutocapitalization = .words
    var autocorrect = true
    var submit: SubmitLabel = .next
    var valid = false
    var error: String? = nil
    var leading: AnyView? = nil
    /// Name fields leave out the green tick: any name is "valid", so it says nothing.
    var tick = true
    var onSubmit: () -> Void = {}

    var isFocused: Bool { focus.wrappedValue == id }
    var floated: Bool { isFocused || !text.isEmpty || leading != nil }
    /// Once the field is complete its tick takes the clear button's place.
    var showClear: Bool { isFocused && !text.isEmpty && leading == nil && !(tick && valid) }
    var showTick: Bool { tick && valid && !showClear }

    var borderColor: Color {
        if error != nil { return LeadTheme.error }
        if isFocused { return LeadTheme.ink }
        if valid { return LeadTheme.ok.opacity(0.6) }
        return LeadTheme.rest
    }

    var labelColor: Color {
        if error != nil { return LeadTheme.error }
        if isFocused { return LeadTheme.ink }
        if valid { return LeadTheme.ok }
        return LeadTheme.grey
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                if let leading { leading }
                CleanTextField(text: $text)
                    .font(.sauce(size: 16))
                    .foregroundStyle(LeadTheme.ink)
                    .tint(Theme.amberPink)
                    .keyboardType(keyboard)
                    .textContentType(contentType)
                    .textInputAutocapitalization(caps)
                    .autocorrectionDisabled(!autocorrect)
                    .submitLabel(submit)
                    .focused(focus, equals: id)
                    .onSubmit(onSubmit)
                ZStack {
                    if showClear {
                        Button {
                            Haptics.tap()
                            text = ""
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(LeadTheme.grey)
                                .frame(width: 28, height: 28)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .transition(.scale(scale: 0.5).combined(with: .opacity))
                    } else if showTick {
                        OutlinedTick()
                            .transition(.scale(scale: 0.3).combined(with: .opacity))
                    }
                }
                .frame(width: 28)
            }
            .padding(.leading, 14)
            .padding(.trailing, 8)
            .frame(height: 56)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isFocused || error != nil ? 1.6 : 1)
                    .allowsHitTesting(false)
            }
            // The label: sits in the box like a placeholder, then floats up and cuts into the border.
            .overlay(alignment: .leading) {
                Text(label)
                    .font(.sauce(size: 16, weight: floated ? .medium : .regular))
                    .foregroundStyle(labelColor)
                    .padding(.horizontal, 4)
                    .background(Color.white.opacity(floated ? 1 : 0))
                    .scaleEffect(floated ? 0.76 : 1, anchor: .leading)
                    .offset(x: 10, y: floated ? -28 : 0)
                    .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .onTapGesture { focus.wrappedValue = id }

            if let error {
                Text(error)
                    .font(.sauce(size: 12, weight: .medium))
                    .foregroundStyle(LeadTheme.error)
                    .padding(.leading, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(LeadMotion.field, value: floated)
        .animation(.easeOut(duration: 0.18), value: isFocused)
        .animation(LeadMotion.field, value: showClear)
        .animation(LeadMotion.field, value: showTick)
        .animation(LeadMotion.field, value: error)
    }
}

// MARK: - Best way to reach you (today's three options, multi-select)

struct ReachTiles: View {
    @Binding var selection: Set<String>
    var changed: () -> Void
    struct Option: Hashable { let name: String; let icon: String }
    static let options = [Option(name: "WhatsApp", icon: "Reach-WhatsApp"), Option(name: "Email", icon: "Reach-Email"), Option(name: "Call", icon: "Reach-Call")]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Self.options, id: \.self) { option in
                let on = selection.contains(option.name)
                Button {
                    Haptics.tap()
                    withAnimation(LeadMotion.field) {
                        if on { selection.remove(option.name) } else { selection.insert(option.name) }
                    }
                    changed()
                } label: {
                    VStack(spacing: 8) {
                        Image(option.icon).resizable().scaledToFit().frame(width: 24, height: 22)
                        Text(option.name).font(.sauce(size: 13, weight: on ? .semibold : .medium)).foregroundStyle(LeadTheme.ink)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 74)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(on ? LeadTheme.ink : LeadTheme.tile, lineWidth: on ? 1.6 : 1)
                    }
                    .overlay(alignment: .topTrailing) {
                        if on {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 17))
                                .foregroundStyle(.white, LeadTheme.ok)
                                .background(Circle().fill(.white).padding(1))
                                .offset(x: 6, y: -6)
                                .transition(.scale(scale: 0.2).combined(with: .opacity))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

// MARK: - Top bar and rating

struct LeadTopBar: View {
    let back: () -> Void
    let edit: () -> Void
    @Environment(Booking.self) var booking

    var body: some View {
        HStack(spacing: 6) {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 40, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            VStack(alignment: .leading, spacing: 2) {
                Text("\(booking.room) · \(booking.weekly)/week").font(.sauce(size: 14, weight: .semibold))
                Text("\(booking.moveIn) – \(booking.moveOut) · \(booking.weeks) weeks").font(.sauce(size: 12)).opacity(0.78)
            }
            Spacer(minLength: 8)
            Button { Haptics.tap(); edit() } label: {
                Text("Edit").font(.sauce(size: 14, weight: .semibold)).underline()
                    .frame(height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
        }
        .foregroundStyle(.white)
        .padding(.leading, 8)
        .padding(.trailing, 24)
        .padding(.top, 4)
    }
}

/// The property's own rating, between laurels.
struct LaurelRating: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "laurel.leading").font(.system(size: 19, weight: .regular))
            Text("5.0").font(.sauce(size: 15, weight: .bold))
            Text("·").font(.sauce(size: 15, weight: .bold)).opacity(0.55)
            Text("Excellent stay").font(.sauce(size: 15, weight: .medium))
            Image(systemName: "laurel.trailing").font(.system(size: 19, weight: .regular))
        }
        .foregroundStyle(.white)
    }
}

// MARK: - Blueprint background (blue paper, fine grid, grain), drawn once

enum Blueprint {
    static let size = CGSize(width: 440, height: 980)

    static let image: UIImage = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { r in
            let c = r.cgContext
            var g = LCG(seed: 20261220)
            UIColor(LeadTheme.blue).setFill()
            c.fill(CGRect(origin: .zero, size: size))

            // Soft light and dark patches, like printed paper
            let space = CGColorSpaceCreateDeviceRGB()
            for _ in 0..<34 {
                let radius = 50 + g.next() * 140
                let p = CGPoint(x: g.next() * size.width, y: g.next() * size.height)
                let light = g.next() > 0.45
                let colors = [UIColor(white: light ? 1 : 0, alpha: light ? 0.035 : 0.05).cgColor,
                              UIColor(white: light ? 1 : 0, alpha: 0).cgColor] as CFArray
                if let grad = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) {
                    c.drawRadialGradient(grad, startCenter: p, startRadius: 0, endCenter: p, endRadius: radius, options: [])
                }
            }

            // Grid: one faint line every 17pt
            c.setStrokeColor(UIColor(white: 1, alpha: 0.085).cgColor)
            c.setLineWidth(0.5)
            var x: CGFloat = 7
            while x < size.width { c.move(to: CGPoint(x: x, y: 0)); c.addLine(to: CGPoint(x: x, y: size.height)); x += 17 }
            var y: CGFloat = 5
            while y < size.height { c.move(to: CGPoint(x: 0, y: y)); c.addLine(to: CGPoint(x: size.width, y: y)); y += 17 }
            c.strokePath()

            // Fine grain
            for _ in 0..<30000 {
                let px = g.next() * size.width, py = g.next() * size.height
                let light = g.next() > 0.5
                c.setFillColor(UIColor(white: light ? 1 : 0, alpha: 0.04 + g.next() * 0.05).cgColor)
                c.fill(CGRect(x: px, y: py, width: 0.67, height: 0.67))
            }
        }
    }()

    struct LCG {
        var state: UInt64
        init(seed: UInt64) { state = seed }
        mutating func next() -> CGFloat {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return CGFloat((state >> 33) % 1_000_000) / 1_000_000
        }
    }
}

struct BlueprintBackground: View {
    var body: some View {
        LeadTheme.blue
            .overlay(alignment: .top) {
                // Unscaled, so the grid lines stay crisp
                Image(uiImage: Blueprint.image)
                    .frame(width: Blueprint.size.width, height: Blueprint.size.height)
            }
            .clipped()
            .ignoresSafeArea()
    }
}
