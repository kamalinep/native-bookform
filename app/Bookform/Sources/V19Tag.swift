import SwiftUI

// MARK: - A tag on the door (after payment, while the booking is being processed)
//
// The payment page fades to a close-up of the door handle that fills the screen. A paper tag slips onto it and swings
// to a stop: Processing your booking, with one short line under it that changes once. Nothing else is on the screen.
// Then the camera draws back and the page comes up under the tag in one piece. The ticket never moves again: what they saved
// comes up from behind it as one line, with a green edge under it, and last the tag turns over to say Sit back and relax.
// Nothing here says the booking is confirmed. The door that opens (V19Door.swift) is kept for confirmed bookings.
// Everything is worked out from one clock, so each move starts before the last one ends.

private enum TagClock {
    /// Milliseconds since the payment went through.
    static let on = 350.0, line = 2500.0, rest = 3600.0, up = 4500.0, lift = 5280.0, flip = 6100.0, steam = 7250.0, end = 11310.0

    static let slips = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.22, y: 0.8), endControlPoint: UnitPoint(x: 0.3, y: 1))
    static let turns = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.45, y: 0.05), endControlPoint: UnitPoint(x: 0.2, y: 1))
    static let glides = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.36, y: 0.02), endControlPoint: UnitPoint(x: 0.14, y: 1))
    static let rolls = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.24, y: 0.4), endControlPoint: UnitPoint(x: 0.2, y: 1))

    static let ticks = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.4, y: 0.1), endControlPoint: UnitPoint(x: 0.3, y: 1))
    /// The long hand of the clock on the tag goes round twice and comes to rest at 12, before the page moves.
    static func hand(_ t: Double) -> Double { 720 * ticks.value(at: DoorClock.ramp(t, on, 3000)) }

    /// While the tag hangs still, the finished page stands behind the door for a moment, where nobody sees it.
    /// Everything on it is drawn by then, so nothing has to be drawn for the first time while it moves.
    static func behind(_ t: Double) -> Bool { t > rest + 100 && t < up - 200 }

    /// The door drawing back and the page coming up are one move.
    static func rise(_ t: Double) -> Double { DoorClock.ease((t - up) / 1100, 6.6) }

    /// The line and the green edge coming up from behind the page: both follow this one move.
    static func glide(_ t: Double) -> Double { glides.value(at: DoorClock.ramp(t, lift, 900)) }
    /// How far each digit has rolled. They stop one after the other, left to right, as the line comes to rest.
    static func roll(_ t: Double, _ digit: Int) -> Double { rolls.value(at: DoorClock.ramp(t, lift + 70 * Double(digit), 760 + 70 * Double(digit))) }

    /// How far the tag is along the handle, and how much of it has appeared.
    static func slide(_ t: Double) -> (x: Double, shown: Double) {
        let p = slips.value(at: DoorClock.ramp(t, on, 820))
        return p < 0.3 ? (-52 + 12 * p / 0.3, p / 0.3) : (-40 + 40 * (p - 0.3) / 0.7, 1)
    }
    /// Swings and comes to rest, in degrees.
    static func swing(_ t: Double) -> Double {
        let s = max(0, t - on - 350) / 1000
        return -11 * exp(-1.7 * s) * cos(2 * .pi * s / 1.05) * (1 - min(1, s / 2.6))
    }
    /// The short line under the heading: the first one leaves, the second takes its place, and both are gone before the page moves.
    static func words(_ t: Double, _ i: Int) -> (shown: Double, y: Double) {
        let gone = DoorClock.soft(DoorClock.ramp(t, up - 140, 240))
        if i == 0 {
            let p = DoorClock.soft(DoorClock.ramp(t, line, 300))
            return ((1 - p) * (1 - gone), -8 * p)
        }
        let p = DoorClock.ease((t - line - 180) / 520, 7)
        return (p * (1 - gone), 8 * (1 - p))
    }
    /// 0 shows Processing, 180 shows the back.
    static func turn(_ t: Double) -> Double { 180 * turns.value(at: DoorClock.ramp(t, flip, 1150)) }

    /// One slow breath of steam, 0 to 1 and back.
    static func steam(_ t: Double, _ line: Int) -> Double {
        let p = UnitCurve.easeInOut.value(at: DoorClock.ramp(t, steam + Double(line) * 420, 3600))
        return 1 - abs(2 * p - 1)
    }
}

struct V19Tag: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(V19Bar.self) var bar
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    let safeTop: CGFloat
    /// The green edge that stays above the page, with what they saved on it.
    static let edge: CGFloat = 36
    /// Starts once the door is on screen, so a busy phone never skips the beginning.
    @State private var began = Date.distantFuture
    /// Set when the clock stands still: at the end, or for people who turned motion off.
    @State private var still: Double?

    var body: some View {
        GeometryReader { g in
            let size = DoorSize(size: g.size, ticket: TagTicket.height(booking, width: g.size.width), photo: 161 + Self.edge)
            TimelineView(.animation(paused: still != nil)) { ctx in
                scene(still ?? max(0, ctx.date.timeIntervalSince(began) * 1000), size)
            }
        }
        .ignoresSafeArea()
        .background(Color.white.ignoresSafeArea())
        .task { await run() }
    }

    func run() async {
        DoorArt.prepareTag()
        let args = ProcessInfo.processInfo.arguments
        // -doorAt N holds it at N milliseconds, for checking one moment up close.
        if let i = args.firstIndex(of: "-doorAt"), i + 1 < args.count, let n = Double(args[i + 1]) { still = n; return }
        if nav.sheetStep == 9 { still = TagClock.end; return }
        if reduceMotion {
            still = TagClock.up - 400
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            still = TagClock.end
            nav.goSheet(9)
            Haptics.success()
            return
        }
        try? await Task.sleep(for: .milliseconds(50))
        began = .now
        try? await Task.sleep(for: .milliseconds(TagClock.on + 330))
        guard !Task.isCancelled, nav.sheetStep == 8 else { return }
        Haptics.soft()
        // The app moves on to the last step while the tag hangs still. It redraws a lot, which would show as a stutter
        // once the page is moving.
        try? await Task.sleep(for: .milliseconds(TagClock.rest - TagClock.on - 330))
        guard !Task.isCancelled, nav.sheetStep == 8 else { return }
        nav.goSheet(9)
        // The line comes to rest.
        try? await Task.sleep(for: .milliseconds(TagClock.up + 1500 - TagClock.rest))
        guard !Task.isCancelled else { return }
        Haptics.soft()
        try? await Task.sleep(for: .milliseconds(TagClock.flip + 620 - TagClock.up - 1500))
        guard !Task.isCancelled else { return }
        Haptics.success()
        try? await Task.sleep(for: .milliseconds(TagClock.end - TagClock.flip - 620))
        guard !Task.isCancelled else { return }
        still = TagClock.end
    }

    private func scene(_ t: Double, _ m: DoorSize) -> some View {
        let rise = TagClock.rise(t)
        let behind = TagClock.behind(t)
        // While it loads the door has the whole screen; the page waits just below it.
        let waiting = m.size.height + 26
        let sheet = behind ? m.sheetTop : waiting + (m.sheetTop - waiting) * rise
        let glide = behind ? 1 : TagClock.glide(t)
        let tray = behind ? 1 : DoorClock.ease((t - TagClock.up - 140) / 960, 6.6)
        let close = behind ? 1 : DoorClock.soft(DoorClock.ramp(t, TagClock.up + 420, 420))
        return ZStack(alignment: .topLeading) {
            TagDoor(t: t, rise: rise, m: m, safeTop: safeTop)
            // Tucked behind the page until the line comes up. It travels with the page, so it never shows before its time.
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous).fill(Color(hex: 0xE4F5EB))
                .frame(width: m.size.width, height: 96)
                .offset(y: sheet - Self.edge + TagSaved.travel(m) * (1 - glide))
                .zIndex(behind ? -1 : 0)
            ZStack(alignment: .topLeading) {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous).fill(Color.white)
                // Behind the ticket, which is paper: the line comes out from under its top edge.
                TagSaved(t: t, glide: glide, amount: saved.amount, words: saved.words, m: m)
                TagPage(t: t, m: m)
            }
            .frame(width: m.size.width, height: m.size.height - m.sheetTop + 40, alignment: .topLeading)
            .offset(y: sheet)
            .zIndex(behind ? -1 : 0)
            Button { Haptics.tap(); finish() } label: {
                Pika("close", 20).foregroundStyle(V19.ink)
                    .frame(width: 40, height: 40)
                    .background(Color.white, in: Circle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Close")
            .opacity(close)
            .allowsHitTesting(close > 0.5 && !behind)
            .accessibilityHidden(close < 0.5 || behind)
            .offset(x: 16, y: safeTop + 8)
            .zIndex(behind ? -1 : 0)
            DoorButtons()
                .frame(width: m.size.width, height: m.bar, alignment: .top)
                .background { Rectangle().fill(Color.white).modifier(V19BarShadow()) }
                .offset(y: m.size.height - m.bar + (m.bar + 12) * (1 - tray))
                .allowsHitTesting(!behind)
                .accessibilityHidden(t < TagClock.up)
                .zIndex(behind ? -1 : 0)
        }
        .frame(width: m.size.width, height: m.size.height, alignment: .topLeading)
        .clipped()
    }

    /// Samples, like the offers themselves: £400 comes with the booking, the offer adds £100.
    var saved: (amount: Int, words: String) {
        switch bar.offer {
        case .cashback: (500, "saved with property cashback")
        case .amberfest: (200, "saved with Amberfest")
        default: (400, "saved with property cashback")
        }
    }

    func finish() {
        nav.closeSheet()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { nav.restart() }
    }
}

// MARK: The handle, close up

/// The picture is 666 x 1000. The tag hangs from the handle at 318, 183 and ends 200 below that.
private struct TagDoor: View {
    let t: Double
    let rise: Double
    let m: DoorSize
    let safeTop: CGFloat
    static let size = CGSize(width: 666, height: 1000), hook = CGPoint(x: 318, y: 183), hang: CGFloat = 200

    var body: some View {
        // Close first, then drawn back until the tag fits between the clock and the page.
        let near = PaperTag.near
        let edge = m.sheetTop - V19Tag.edge
        let far = min(0.8, max(0.34, (edge - 21 - safeTop) / Self.hang))
        let p = CGFloat(rise)
        let scale = near + (far - near) * p
        let x = m.size.width / 2 - Self.hook.x * scale
        let nearY = m.size.height / 2 - 437
        let farY = edge - 8 - (Self.hook.y + Self.hang) * far
        let slide = TagClock.slide(t)
        ZStack(alignment: .topLeading) {
            door
            // Past the edge of the picture on tall or narrow phones, the wood and the wall simply carry on.
            door.scaleEffect(x: 1, y: -1).offset(y: 1 - Self.size.height)
            if x + Self.size.width * scale < m.size.width {
                door.scaleEffect(x: -1, y: 1).offset(x: Self.size.width - 1)
            }
            // Below the handle only, in the door's own space, so the edge stays level while the tag swings.
            Color.clear.frame(width: Self.size.width, height: 60)
                .overlay(alignment: .topLeading) {
                    TagCord(front: false)
                        .rotationEffect(.degrees(TagClock.swing(t)), anchor: PaperTag.pivot)
                        .offset(x: Self.hook.x - PaperTag.hook.x + slide.x, y: -PaperTag.hook.y - TagCord.under)
                }
                .clipped()
                .opacity(slide.shown)
                .offset(y: Self.hook.y + TagCord.under)
            PaperTag(t: t)
                .rotationEffect(.degrees(TagClock.swing(t)), anchor: PaperTag.pivot)
                .opacity(slide.shown)
                .offset(x: Self.hook.x - PaperTag.hook.x + slide.x, y: Self.hook.y - PaperTag.hook.y)
        }
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .scaleEffect(scale, anchor: .topLeading)
        .offset(x: x, y: nearY + (farY - nearY) * p)
        .frame(width: m.size.width, height: m.size.height, alignment: .topLeading)
        .overlay(alignment: .top) {
            // Keeps the clock and battery readable on the wood.
            LinearGradient(colors: [.white.opacity(0.5), .white.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: safeTop + 17)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(t < TagClock.flip ? "Processing your booking" : "Sit back and relax")
    }

    var door: some View {
        Image(uiImage: DoorArt.image("TagDoor")).resizable().frame(width: Self.size.width, height: Self.size.height)
    }
}

private struct PaperTag: View {
    let t: Double
    static let box = CGSize(width: 200, height: 240), hook = CGPoint(x: 100, y: 20), paper = CGSize(width: 133, height: 176)
    /// How close the camera is while it loads. The front is drawn at the size it has then, so its words stay sharp.
    static let near: CGFloat = 1.45
    static let pivot = UnitPoint(x: hook.x / box.width, y: hook.y / box.height)
    private let brown = Color(hex: 0x42280E)

    var body: some View {
        let turn = TagClock.turn(t)
        ZStack(alignment: .topLeading) {
            // Both sides are there from the start, so nothing has to be drawn in the middle of the turn.
            ZStack {
                side { back }.rotation3DEffect(.degrees(turn - 180), axis: (x: 0, y: 1, z: 0), perspective: Self.paper.height / 900)
                    .opacity(turn < 90 ? 0 : 1)
                side { front }.rotation3DEffect(.degrees(turn), axis: (x: 0, y: 1, z: 0), perspective: Self.paper.height / 900)
                    .opacity(turn < 90 ? 1 : 0)
            }
            .offset(x: Self.hook.x - Self.paper.width / 2, y: Self.hook.y + 24)
            TagCord(front: true)
        }
        .frame(width: Self.box.width, height: Self.box.height, alignment: .topLeading)
    }

    func side<Print: View>(@ViewBuilder _ print: () -> Print) -> some View {
        Image(uiImage: DoorArt.image("TagPaper")).resizable()
            .brightness(0.02)
            .frame(width: Self.paper.width, height: Self.paper.height)
            .shadow(color: brown.opacity(0.3), radius: 0.8, y: 1)
            .shadow(color: brown.opacity(0.34), radius: 5, x: 4, y: 6)
            .overlay(alignment: .top) { print() }
    }

    var front: some View {
        VStack(spacing: 0) {
            ZStack {
                TagClockFace().stroke(V19Tag.green, style: StrokeStyle(lineWidth: 2.8, lineCap: .round))
                TagLongHand().stroke(V19Tag.green, style: StrokeStyle(lineWidth: 2.8, lineCap: .round)).rotationEffect(.degrees(TagClock.hand(t)))
            }
            .frame(width: 52, height: 52)
            Text("Processing\nyour booking").font(.sauce(size: 24, weight: .semibold)).foregroundStyle(V19Tag.green)
                .multilineTextAlignment(.center).lineSpacing(0).fixedSize()
                .frame(height: 2 * Sauce.line(24))
                .padding(.top, 12)
            ZStack {
                ForEach(0..<2, id: \.self) { i in
                    let word = TagClock.words(t, i)
                    Text(i == 0 ? "Taking your payment" : "Sending it to our team")
                        .font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.value).fixedSize()
                        .opacity(word.shown)
                        .offset(y: word.y)
                }
            }
            .frame(height: Sauce.line(14))
            .padding(.top, 8)
        }
        .padding(.top, 75)
        .frame(width: Self.paper.width * Self.near, height: Self.paper.height * Self.near, alignment: .top)
        .scaleEffect(1 / Self.near)
        .frame(width: Self.paper.width, height: Self.paper.height)
    }

    /// Printed on the paper in one thin dark line, like the clock on the front.
    var back: some View {
        VStack(spacing: 10) {
            ZStack {
                TagMug().stroke(V19.ink, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                ForEach(0..<2, id: \.self) { i in
                    let breath = TagClock.steam(t, i)
                    TagSteam(x: i == 0 ? 22.5 : 32).stroke(V19.ink, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                        .opacity(1 - 0.65 * breath)
                        .offset(y: -2.4 * breath)
                }
            }
            .frame(width: 60, height: 54)
            Text("Sit back\nand relax").font(.sauce(size: 20, weight: .semibold)).foregroundStyle(V19.ink)
                .multilineTextAlignment(.center).lineSpacing(0).fixedSize()
                .frame(height: 2 * Sauce.line(20))
        }
        .padding(.top, 46)
    }
}

extension V19Tag { fileprivate static let green = Color(hex: 0x166534) }

/// The cotton cord over the handle, a picture in two parts: the strand behind the paper and the one in front, through the brass ring.
/// The one behind comes out from under the handle, so it only shows below its lower edge however the tag swings.
private struct TagCord: View {
    let front: Bool
    static let size = CGSize(width: 40, height: 65), under: CGFloat = 11
    var body: some View {
        Image(uiImage: DoorArt.image(front ? "TagCordFront" : "TagCordBack")).resizable()
            .frame(width: Self.size.width, height: Self.size.height)
            .offset(x: PaperTag.hook.x - 20, y: PaperTag.hook.y - 20)
            .frame(width: PaperTag.box.width, height: PaperTag.box.height, alignment: .topLeading)
    }
}

private struct TagClockFace: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.addEllipse(in: CGRect(x: 5.5, y: 5.5, width: 33, height: 33))
            p.move(to: CGPoint(x: 22, y: 22)); p.addLine(to: CGPoint(x: 27.4, y: 25.4))
        }
        .applying(CGAffineTransform(scaleX: r.width / 44, y: r.height / 44))
    }
}

private struct TagLongHand: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in p.move(to: CGPoint(x: 22, y: 22)); p.addLine(to: CGPoint(x: 22, y: 13)) }
            .applying(CGAffineTransform(scaleX: r.width / 44, y: r.height / 44))
    }
}

/// Drawn 60 x 54.
private struct TagMug: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: 13, y: 21)); p.addLine(to: CGPoint(x: 41, y: 21)); p.addLine(to: CGPoint(x: 41, y: 40.5))
            p.addArc(tangent1End: CGPoint(x: 41, y: 46.5), tangent2End: CGPoint(x: 35, y: 46.5), radius: 6)
            p.addLine(to: CGPoint(x: 19, y: 46.5))
            p.addArc(tangent1End: CGPoint(x: 13, y: 46.5), tangent2End: CGPoint(x: 13, y: 40.5), radius: 6)
            p.closeSubpath()
            p.move(to: CGPoint(x: 41, y: 26.5)); p.addLine(to: CGPoint(x: 44.5, y: 26.5))
            p.addArc(tangent1End: CGPoint(x: 50.5, y: 26.5), tangent2End: CGPoint(x: 50.5, y: 32.5), radius: 6)
            p.addLine(to: CGPoint(x: 50.5, y: 35))
            p.addArc(tangent1End: CGPoint(x: 50.5, y: 41), tangent2End: CGPoint(x: 44.5, y: 41), radius: 6)
            p.addLine(to: CGPoint(x: 41, y: 41))
        }
    }
}

private struct TagSteam: Shape {
    let x: CGFloat
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: x, y: 14.5))
            p.addCurve(to: CGPoint(x: x, y: 6.5), control1: CGPoint(x: x - 2.4, y: 11.7), control2: CGPoint(x: x + 2.4, y: 9.8))
        }
    }
}

// MARK: The page under it

/// Everything is on it from the start, so it comes up in one piece and stays where it is.
private struct TagPage: View {
    let t: Double
    let m: DoorSize

    var body: some View {
        VStack(spacing: m.gap) {
            TagTicket(height: m.ticket)
                .accessibilityHidden(t < TagClock.up)
            VStack(spacing: m.headGap) {
                DoorPlusHeader()
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        DoorOffer(image: "Plus-Kit", name: "Essential Kit", deal: "Save 70%", height: m.bigTile, side: m.side)
                        DoorOffer(image: "Plus-Flights", name: "Flights", deal: "Flat 7% Off", height: m.bigTile, side: m.side)
                    }
                    HStack(spacing: 8) {
                        DoorOffer(image: "Plus-Forex", name: "Forex Card", height: m.smallTile, side: m.side)
                        DoorOffer(image: "Plus-Pickup", name: "Airport Pickup", height: m.smallTile, side: m.side)
                        DoorOffer(image: "Plus-Sim", name: "SIM Card", height: m.smallTile, side: m.side)
                    }
                }
            }
            .accessibilityHidden(t < TagClock.up)
            .allowsHitTesting(t > TagClock.up + 900)
        }
        .padding(.horizontal, 16)
        .padding(.top, m.top)
    }
}

/// What they saved. The number and its words are one line from beginning to end. It waits behind the ticket, then comes up
/// and rests on the green edge while the number counts.
private struct TagSaved: View {
    let t: Double
    let glide: Double
    let amount: Int
    let words: String
    let m: DoorSize
    private static let size: CGFloat = 14

    /// How far it comes up: far enough to start fully behind the ticket.
    static func travel(_ m: DoorSize) -> CGFloat { m.top + 32 }

    var body: some View {
        let digits = String(amount).compactMap(\.wholeNumberValue)
        let high = TagType.high(Self.size), number = TagType.wide(digits, Self.size)
        let left = (m.size.width - number - 4 - TagType.wide(words, Self.size, .medium)) / 2
        HStack(spacing: 4) {
            TagNumber(digits: digits, size: Self.size, t: t).frame(width: number, height: high)
            Text(words).font(.sauce(size: Self.size, weight: .medium)).lineLimit(1).fixedSize()
                .frame(height: high)
        }
        .offset(x: left, y: -(V19Tag.edge + high) / 2 + Self.travel(m) * (1 - glide))
        .foregroundStyle(V19Tag.green)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("£\(amount) \(words)")
        .accessibilityHidden(t < TagClock.lift)
        .allowsHitTesting(false)
    }
}

/// Each digit has its own window and rolls up to its place. Only the two that show are drawn.
private struct TagNumber: View {
    let digits: [Int]
    let size: CGFloat
    let t: Double

    var body: some View {
        let high = TagType.high(size)
        HStack(spacing: 0) {
            digit("£").frame(width: TagType.wide("£", size, .bold), height: high)
            HStack(spacing: 0) {
                ForEach(digits.indices, id: \.self) { i in
                    // The first one counts up to its number, the others come round to theirs from five before it.
                    let r = TagClock.roll(t, i)
                    let at = i == 0 ? Double(digits[i]) * r : Double(digits[i]) + 5 + 5 * r
                    let now = Int(at), part = CGFloat(at - Double(now))
                    ZStack {
                        digit("\(now % 10)").offset(y: -part * high)
                        if part > 0.001 { digit("\((now + 1) % 10)").offset(y: (1 - part) * high) }
                    }
                    .frame(width: TagType.wide("\(digits[i])", size, .bold), height: high)
                }
            }
            .padding(.horizontal, 3)
            .mask {
                LinearGradient(stops: [.init(color: .clear, location: 0.04), .init(color: .black, location: 0.2),
                                       .init(color: .black, location: 0.8), .init(color: .clear, location: 0.96)],
                               startPoint: .top, endPoint: .bottom)
            }
            .padding(.horizontal, -3)
        }
    }

    func digit(_ s: String) -> some View { Text(s).font(.sauce(size: size, weight: .bold)).lineLimit(1).fixedSize() }
}

/// Widths in Open Sauce One, measured once. The line can then be placed before it's drawn.
private enum TagType {
    private static var known: [String: CGFloat] = [:]
    static func high(_ size: CGFloat) -> CGFloat { size * 18 / 14 }
    static func wide(_ s: String, _ size: CGFloat, _ weight: Font.Weight) -> CGFloat {
        let key = "\(weight == .bold)" + s
        if let w = known[key] { return w * size / 100 }
        let w = (s as NSString).size(withAttributes: [.font: Sauce.ui(100, weight)]).width
        known[key] = w
        return w * size / 100
    }
    static func wide(_ digits: [Int], _ size: CGFloat) -> CGFloat {
        digits.reduce(wide("£", size, .bold)) { $0 + wide("\($1)", size, .bold) }
    }
}

/// The same message as the live page, shorter: it's being processed and the team will be in touch.
private struct TagTicket: View {
    static let tear: CGFloat = 104
    /// A long property name runs on to a second line, and the ticket is that line taller.
    static func height(_ booking: Booking, width: CGFloat) -> CGFloat {
        211 + (DoorTicketDates.wraps(booking, width: width - 72) ? Sauce.line(14) : 0)
    }
    let height: CGFloat
    var body: some View {
        ZStack(alignment: .topLeading) {
            V19Ticket(inset: 0.5, below: height - Self.tear).fill(Color.white)
                .overlay { V19Ticket(inset: 0.5, below: height - Self.tear).stroke(V19.border, lineWidth: 1) }
                .frame(height: height)
                .overlay(alignment: .top) {
                    StayDash().stroke(V19.softBorder, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [4, 4]))
                        .frame(height: 1).padding(.horizontal, 16).offset(y: Self.tear - 0.5)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text("We’re processing your booking!").font(.sauce(size: 18, weight: .semibold)).foregroundStyle(V19.heading)
                    .lineLimit(1).minimumScaleFactor(0.85)
                    .frame(height: Sauce.line(18))
                Text("Our team will connect with you in\nthe next few hours.").font(.sauce(size: 14)).foregroundStyle(V19.value)
                    .lineLimit(2).lineSpacing(0).minimumScaleFactor(0.85)
                    .frame(height: 2 * Sauce.line(14), alignment: .topLeading)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .accessibilityElement(children: .combine)
            DoorTicketDates(gap: 12, label: 4).offset(y: Self.tear + 8)
        }
        .frame(height: height, alignment: .top)
    }
}
