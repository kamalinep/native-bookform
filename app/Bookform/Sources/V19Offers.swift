import SwiftUI

// MARK: - Offers for this booking
//
// The strip on Check your details opens this page. What they can use has a pink Apply, the rest is greyed out with
// the reason. Applying one says so for two seconds, then goes by itself and Payment is there.
// Which offers this booking can use is sample data: the real rules come from Amber.

enum V19Deal: String, CaseIterable, Identifiable {
    case cashback, amberfest, loyalty, earlyBird
    var id: String { rawValue }

    var value: String {
        switch self {
        case .cashback: "Up to £500 back"
        case .amberfest: "Up to £200 of perks"
        case .loyalty: "£250 bonus"
        case .earlyBird: "Save £20 a week"
        }
    }
    var name: String {
        switch self {
        case .cashback: "Property cashback"
        case .amberfest: "Amberfest"
        case .loyalty: "Loyalty bonus"
        case .earlyBird: "Early bird"
        }
    }
    /// What it needs. For one they can't use, this is the reason.
    var rule: String {
        switch self {
        case .cashback: "£400, plus £100 extra while it lasts"
        case .amberfest: "For stays of 40 weeks or more"
        case .loyalty: "Only if you’ve booked with amber before"
        case .earlyBird: "Only on some rooms, not this one"
        }
    }
    var about: String {
        switch self {
        case .cashback: "Get up to £400 back on this booking, plus an extra £100 while it lasts."
        case .amberfest: "Up to £200 worth of perks when you book a stay of 40 weeks or more."
        case .loyalty: "A £250 bonus when you book your next stay with amber again."
        case .earlyBird: "£20 off every week when you book one of the early bird rooms."
        }
    }
    var applied: String {
        switch self {
        case .cashback: "Up to £500 cashback applied"
        case .amberfest: "Up to £200 of perks applied"
        default: "\(value) applied"
        }
    }
    /// On the Payment page, where it stands alone.
    var short: String { self == .cashback ? "Up to £500 cashback" : value }
    var works: Bool { self == .cashback || self == .amberfest }
    var symbol: String? {
        switch self {
        case .cashback: nil
        case .amberfest: "gift"
        case .loyalty: "refresh"
        case .earlyBird: "clock"
        }
    }
}

extension V19Bar {
    /// Something is over the page and it's dimmed.
    var dimmed: Bool { front || sheet == .policy || sheet == .price }

    func apply(_ d: V19Deal) {
        guard popping == nil else { return }
        Haptics.success()
        withAnimation(.easeOut(duration: 0.3)) { front = true }
        popping = d
        withAnimation(.easeOut(duration: 0.2)) { offer = d }
        leave?.cancel()
        leave = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled { toPay() }
        }
    }

    /// The pop-up goes, the offers page slides away and the payment gateway is under it, all in one move.
    /// The pop-up stays up until then, so there is never an empty grey screen.
    func toPay() {
        guard popping != nil else { return }
        leave?.cancel()
        pay()
    }

    func clearOffers() {
        leave?.cancel()
        popping = nil
        front = false
        offer = nil
    }
}

// MARK: - The page

struct V19OffersPage: View {
    @Environment(V19Bar.self) var bar
    @Environment(Nav.self) var nav
    let safeTop: CGFloat
    /// The offer whose details are open. The last one stays in the sheet while it goes down.
    @State private var detail = false
    @State private var shown = V19Deal.cashback
    @State private var drag: CGFloat = 0
    /// Taps on a greyed-out Apply: its reason moves a little.
    @State private var nudges: [V19Deal: Int] = [:]

    private var open: Bool { bar.sheet == .offers }
    /// A whole page travels further than a sheet, so it takes a touch longer to settle.
    static var move: Animation { UIAccessibility.isReduceMotionEnabled ? .easeOut(duration: 0.15) : .spring(response: 0.52, dampingFraction: 1) }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Check your details goes a little darker as this page comes up over it, so the two white pages never run
            // into each other. It clears again as the page goes down.
            Color(hex: 0x111827)
                .opacity(open ? 0.32 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(open)
                .accessibilityHidden(true)
            page
                // On Check your details it's drawn already, waiting under the screen, so a tap starts the move at once.
                .opacity(open || nav.sheetStep == V19.check ? 1 : 0)
                .animation(open ? .linear(duration: 0.01) : .linear(duration: 0.01).delay(0.6), value: open)
                // The page slides as one piece. Without this it borrows the timing of the line above and jumps instead.
                .geometryGroup()
                .offset(y: open ? 0 : UIScreen.main.bounds.height + 40)
                .allowsHitTesting(open)
                .accessibilityHidden(!open || detail || bar.popping != nil)
            Color(hex: 0x111827)
                .opacity(detail ? 0.48 * (1 - max(0, min(1, drag / 600))) : 0)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { hide() }
                .allowsHitTesting(detail)
                .accessibilityHidden(true)
            RisingSheet(on: detail, drag: drag, close: hide, content: about)
                .gesture(
                    DragGesture(minimumDistance: 10)
                        .onChanged { v in drag = v.translation.height > 0 ? v.translation.height : v.translation.height * 0.12 }
                        .onEnded { v in
                            if v.translation.height > 100 || v.velocity.height > 500 { hide() } else { withAnimation(RoomMotion.card) { drag = 0 } }
                        }
                )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onChange(of: open) { _, on in if !on { detail = false } }
    }

    private func hide() {
        Haptics.tap()
        withAnimation(RoomMotion.card) { drag = 0; detail = false }
    }

    private var page: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: safeTop)
            Text("Applicable offers").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.heading)
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .accessibilityAddTraits(.isHeader)
                .overlay(alignment: .trailing) {
                    Button {
                        Haptics.tap()
                        withAnimation(Self.move) { bar.sheet = nil }
                    } label: {
                        Pika("close", 16).foregroundStyle(V19.ink)
                            .frame(width: 32, height: 32)
                            .background(V19.soft, in: Circle())
                            .contentShape(Circle().inset(by: -6))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Close")
                    .padding(.trailing, 16)
                }
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(V19Deal.allCases) { card($0) }
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            // The screen's own round corners hide these once the page is up.
            UnevenRoundedRectangle(topLeadingRadius: safeTop > 30 ? 36 : 0, topTrailingRadius: safeTop > 30 ? 36 : 0, style: .continuous)
                .fill(Color.white)
                .padding(.bottom, -60)
        }
    }

    private func card(_ d: V19Deal) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                V19DealPicture(deal: d, size: 40)
                    .opacity(d.works ? 1 : 0.7)
                VStack(alignment: .leading, spacing: 4) {
                    Text(d.value).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
                    Text(d.name).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
                }
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                applyButton(d)
            }
            .frame(height: 40)
            DashLine()
                .stroke(V19.border, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [3, 5]))
                .frame(height: 1)
                .padding(.top, 12)
                .accessibilityHidden(true)
            HStack(spacing: 12) {
                Text(d.rule).font(.sauce(size: 12)).foregroundStyle(d.works ? V19.grey : V19.value)
                    .lineLimit(1).minimumScaleFactor(0.85)
                    .keyframeAnimator(initialValue: CGFloat.zero, trigger: nudges[d] ?? 0) { text, x in
                        text.offset(x: x)
                    } keyframes: { _ in
                        CubicKeyframe(3, duration: 0.14)
                        CubicKeyframe(-2, duration: 0.18)
                        CubicKeyframe(1, duration: 0.18)
                        CubicKeyframe(0, duration: 0.2)
                    }
                Spacer(minLength: 0)
                Button {
                    Haptics.tap()
                    shown = d
                    withAnimation(RoomMotion.card) { detail = true }
                } label: {
                    Text("Details").font(.sauce(size: 12, weight: .medium)).foregroundStyle(V19.link).fixedSize()
                        .contentShape(Rectangle().inset(by: -14))
                }
                .buttonStyle(QuietPress())
                .accessibilityLabel("Details of \(d.name)")
            }
            .frame(height: 44)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .modifier(CheckCard())
    }

    /// Pink when it can be used, grey when it can't. Once it's on, the same button takes it off again.
    private func applyButton(_ d: V19Deal) -> some View {
        let on = bar.offer == d
        return Button {
            if !d.works {
                Haptics.soft()
                nudges[d, default: 0] += 1
            } else if on {
                Haptics.tap()
                withAnimation(.easeOut(duration: 0.24)) { bar.offer = nil }
            } else {
                bar.apply(d)
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(d.works ? AnyShapeStyle(V19.cta) : AnyShapeStyle(Color(hex: 0xF2F2F3)))
                RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(V19.softBorder, lineWidth: 1))
                    .opacity(on ? 1 : 0)
                Text("Apply").foregroundStyle(d.works ? Color.white : Color(hex: 0x9CA3AF)).opacity(on ? 0 : 1)
                Text("Remove").foregroundStyle(V19.ink).opacity(on ? 1 : 0)
            }
            .font(.sauce(size: 14, weight: .semibold))
            .frame(width: 76, height: 36)
            .contentShape(Rectangle().inset(by: -4))
        }
        .buttonStyle(DealPress(works: d.works))
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(d.works ? (on ? "Remove \(d.name)" : "Apply \(d.name)") : "\(d.name) can’t be used")
        .accessibilityHint(d.works ? "" : d.rule)
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHead(title: shown.name)
            HStack(spacing: 12) {
                V19DealPicture(deal: shown, size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(shown.value).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
                    Text(shown.rule).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
                }
                .lineLimit(1).minimumScaleFactor(0.85)
            }
            Text(shown.about).font(.sauce(size: 14)).foregroundStyle(V19.value).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: hide) {
                Text("Got it").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(hex: 0xF2F2F3), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(PressStyle())
        }
        .padding(.bottom, 8)
    }
}

private struct DashLine: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in p.move(to: CGPoint(x: 0.5, y: r.midY)); p.addLine(to: CGPoint(x: r.maxX - 0.5, y: r.midY)) }
    }
}

/// A greyed-out button doesn't sink when it's pressed.
private struct DealPress: ButtonStyle {
    let works: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(works && configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

/// The house coin for cashback, a plain line icon for the others.
struct V19DealPicture: View {
    let deal: V19Deal
    let size: CGFloat
    var body: some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(hex: 0xF6F7F9))
            .frame(width: size, height: size)
            .overlay {
                if let s = deal.symbol {
                    Pika(s, size * 0.5).foregroundStyle(V19.value)
                } else {
                    Image("HouseCoin").resizable().scaledToFit().frame(width: size * 0.8, height: size * 0.8)
                }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Applied

/// Over the offers for two seconds. A tap anywhere, or "Yay!", skips the wait.
struct V19AppliedPop: View {
    @Environment(V19Bar.self) var bar
    /// What the pop-up shows. It outlives `bar.popping` by the length of the fade.
    @State private var shown: V19Deal?
    @State private var gone: Task<Void, Never>?
    static let fade = 0.12

    var body: some View {
        ZStack {
            if let d = shown {
                Color.clear.contentShape(Rectangle())
                    .ignoresSafeArea()
                    .onTapGesture { bar.toPay() }
                    .accessibilityHidden(true)
                Card(deal: d) { Haptics.tap(); bar.toPay() }
                    .opacity(bar.popping == nil ? 0 : 1)
                    .animation(bar.popping == nil ? .easeOut(duration: Self.fade) : nil, value: bar.popping)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(bar.popping != nil)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        // It goes in the same moment the number keys load, and a removal transition can get stuck in that.
        // So it fades by itself and is then taken away for certain.
        .onChange(of: bar.popping) { _, d in
            gone?.cancel()
            if let d { shown = d; return }
            gone = Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.3))
                if !Task.isCancelled { shown = nil }
            }
        }
    }

    private struct Card: View {
        let deal: V19Deal
        let next: () -> Void
        @State private var arrived = false
        @State private var landed = false
        @State private var burst = false
        @Environment(\.accessibilityReduceMotion) var reduceMotion

        private static let dots: [(Color, CGFloat, CGFloat, CGFloat)] = [
            (Color(hex: 0x8FD9AE), -62, -20, 6), (Color(hex: 0xF2CF7E), -46, -50, 5), (Color(hex: 0xFFB3C1), -14, -58, 6),
            (Color(hex: 0x8FD9AE), 24, -56, 5), (Color(hex: 0xF2CF7E), 54, -40, 6), (Color(hex: 0xFFB3C1), 66, -8, 5),
            (Color(hex: 0xF2CF7E), -66, 14, 4), (Color(hex: 0x8FD9AE), 60, 24, 4),
        ]

        var body: some View {
            VStack(spacing: 0) {
                ZStack {
                    ForEach(Array(Self.dots.enumerated()), id: \.offset) { _, d in
                        Circle().fill(d.0).frame(width: d.3, height: d.3)
                            .scaleEffect(burst ? 1 : 0.2)
                            .offset(x: burst ? d.1 : 0, y: burst ? d.2 : 0)
                            .opacity(burst ? 1 : 0)
                    }
                    if let s = deal.symbol {
                        Circle().fill(Color(hex: 0xF6F7F9)).frame(width: 80, height: 80)
                            .overlay { Pika(s, 36).foregroundStyle(V19.value) }
                            .scaleEffect(landed ? 1 : 0.6)
                            .opacity(landed ? 1 : 0)
                    } else {
                        Image("HouseCoin").resizable().scaledToFit().frame(width: 80, height: 80)
                            .rotationEffect(.degrees(landed ? 0 : -300))
                            .offset(x: landed ? 0 : -96)
                            .opacity(landed ? 1 : 0)
                    }
                }
                .frame(height: 120)
                .accessibilityHidden(true)
                Text("\(deal.name) applied").font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14)).padding(.top, 4)
                Text(deal.value).font(.sauce(size: 24, weight: .bold)).foregroundStyle(V19.heading).frame(height: Sauce.line(24)).padding(.top, 8)
                Text("Taking you to payment").font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14)).padding(.top, 8)
                Button(action: next) {
                    Text("Yay!").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Color(hex: 0xE63B63))
                        .frame(width: 120, height: 48)
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color(hex: 0xF5A9B5), lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(QuietPress())
                .accessibilityLabel("Go to payment")
                .padding(.top, 16)
            }
            .padding(.top, 20)
            .padding(.bottom, 16)
            .frame(width: 310)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .scaleEffect(arrived || reduceMotion ? 1 : 0.92)
            .opacity(arrived ? 1 : 0)
            .onAppear {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.76)) { arrived = true }
                if reduceMotion { landed = true; burst = true; return }
                withAnimation(.timingCurve(0.22, 0.8, 0.3, 1, duration: 0.85).delay(0.06)) { landed = true }
                withAnimation(.timingCurve(0.15, 0.75, 0.3, 1, duration: 1.1).delay(0.5)) { burst = true }
            }
        }
    }
}

// MARK: - The strip's shine

/// Every six seconds the tag moves a little and one light passes through the words, never over the strip itself.
struct V19OfferWords: View {
    let text: String
    let plays: Bool
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    private struct Shine { var angle = 0.0; var light = -0.3 }

    var body: some View {
        if plays, !reduceMotion {
            KeyframeAnimator(initialValue: Shine(), repeating: true) { s in
                row(s)
            } keyframes: { _ in
                KeyframeTrack(\.angle) {
                    LinearKeyframe(0, duration: 1)
                    CubicKeyframe(-13, duration: 0.3)
                    CubicKeyframe(9, duration: 0.3)
                    CubicKeyframe(-4, duration: 0.3)
                    CubicKeyframe(0, duration: 0.3)
                    LinearKeyframe(0, duration: 3.8)
                }
                KeyframeTrack(\.light) {
                    LinearKeyframe(-0.3, duration: 1.24)
                    LinearKeyframe(1.3, duration: 1.6, timingCurve: .easeInOut)
                    LinearKeyframe(1.3, duration: 3.16)
                }
            }
        } else {
            row(Shine())
        }
    }

    private func row(_ s: Shine) -> some View {
        HStack(spacing: 8) {
            Pika("tag", 16)
                .rotationEffect(.degrees(s.angle), anchor: UnitPoint(x: 0.28, y: 0.28))
                .foregroundStyle(V19Cashback.green)
            Text(text).font(.sauce(size: 14, weight: .semibold))
                .foregroundStyle(LinearGradient(
                    colors: [V19Cashback.green, Color(hex: 0xA5E6BF), V19Cashback.green],
                    startPoint: UnitPoint(x: s.light - 0.16, y: 0.35), endPoint: UnitPoint(x: s.light + 0.16, y: 0.65)))
        }
    }
}
