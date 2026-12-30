import SwiftUI

// MARK: - The door opens (kept for confirmed bookings)
//
// Not shown yet: after payment the booking is still being processed, so the student sees the tag on the door (V19Tag.swift).
//
// While the payment goes through, an oak door stands ajar with light behind it. Then it swings open, we walk in,
// the real room settles at the top and the ticket comes up with a Processing stamp.
// Nothing here says the booking is confirmed: Amber's team still processes it and gets in touch.
// Everything is worked out from one clock, so each move starts before the last one ends and it reads as one glide.

enum DoorClock {
    /// Milliseconds since they tapped Pay.
    static let ajar = 520.0, open = 5220.0, walk = 5420.0, up = 5700.0, stamp = 6940.0, end = 8300.0

    /// A spring with no bounce: 0 at the start, 1 at the end, still at both.
    static func ease(_ x: Double, _ w: Double = 7.5) -> Double {
        x <= 0 ? 0 : x >= 1 ? 1 : (1 - (1 + w * x) * exp(-w * x)) / (1 - (1 + w) * exp(-w))
    }
    static func ramp(_ t: Double, _ from: Double, _ length: Double) -> Double { min(1, max(0, (t - from) / length)) }
    static func soft(_ x: Double) -> Double { x * x * (3 - 2 * x) }

    /// How far the door has swung, in degrees: ajar while it loads, then wide open.
    static func swing(_ t: Double) -> Double {
        let s = (t - ajar) / 1000
        let c = t < ajar ? 0 : 20 * (1 - (1 + s) * exp(-s))
        return c + (87 - c) * ease((t - open) / 1900, 7)
    }
    static func walked(_ t: Double) -> Double { ease((t - walk) / 1900, 6.2) }
    static func settled(_ t: Double) -> Double { ease((t - up) / 1600, 7) }
}

/// Decoded ahead of time, while they type their card, so the door has nothing left to load when it appears.
@MainActor enum DoorArt {
    private static var ready: [String: UIImage] = [:]
    static func prepare(room: String) {
        prepare(["DoorWall", "DoorLeaf", "ProcessingStamp", "AmberPlus", room])
    }
    static func prepareTag() { prepare(["TagDoor", "TagPaper", "TagCordBack", "TagCordFront", "AmberPlus",
                                              "Plus-Kit", "Plus-Flights", "Plus-Forex", "Plus-Pickup", "Plus-Sim"]) }
    private static func prepare(_ names: [String]) {
        for name in names where ready[name] == nil {
            guard let image = UIImage(named: name) else { continue }
            ready[name] = image
            image.prepareForDisplay { done in
                guard let done else { return }
                Task { @MainActor in ready[name] = done }
            }
        }
    }
    static func image(_ name: String) -> UIImage { ready[name] ?? UIImage(named: name) ?? UIImage() }
}

struct V19Door: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    let safeTop: CGFloat
    @State private var began = Date.now
    /// Set when the clock stands still: at the end, or for people who turned motion off.
    @State private var still: Double?

    var body: some View {
        GeometryReader { g in
            let size = DoorSize(size: g.size)
            TimelineView(.animation(paused: still != nil)) { ctx in
                scene(still ?? max(0, ctx.date.timeIntervalSince(began) * 1000), size)
            }
        }
        .ignoresSafeArea()
        .background(Color.white.ignoresSafeArea())
        .task { await run() }
    }

    func run() async {
        DoorArt.prepare(room: booking.roomImage)
        let args = ProcessInfo.processInfo.arguments
        // -doorAt N holds the door at N milliseconds, for checking one moment up close.
        if let i = args.firstIndex(of: "-doorAt"), i + 1 < args.count, let n = Double(args[i + 1]) { still = n; return }
        if nav.sheetStep == 9 { still = DoorClock.end; return }
        Haptics.soft()
        began = .now
        if reduceMotion {
            still = 2600
            try? await Task.sleep(for: .seconds(3.2))
            guard !Task.isCancelled else { return }
            still = DoorClock.end
            nav.goSheet(9)
            Haptics.success()
            return
        }
        try? await Task.sleep(for: .milliseconds(DoorClock.up))
        guard !Task.isCancelled, nav.sheetStep == 8 else { return }
        nav.goSheet(9)
        try? await Task.sleep(for: .milliseconds(DoorClock.stamp + 280 - DoorClock.up))
        guard !Task.isCancelled else { return }
        Haptics.success()
        try? await Task.sleep(for: .milliseconds(DoorClock.end - DoorClock.stamp - 200))
        guard !Task.isCancelled else { return }
        still = DoorClock.end
    }

    private func scene(_ t: Double, _ m: DoorSize) -> some View {
        let rise = DoorClock.settled(t)
        let below = 238 * (1 - DoorClock.ease((t - 20) / 900))
        let sheetY = m.sheetTop + (m.loadingTop - m.sheetTop) * (1 - rise) + below
        let bar = DoorClock.ease((t - DoorClock.up - 300) / 1000)
        let close = DoorClock.ease((t - DoorClock.up - 420) / 600)
        return ZStack(alignment: .topLeading) {
            DoorHall(t: t, m: m, room: booking.roomImage)
                .scaleEffect(1.05 - 0.05 * DoorClock.ease(t / 1300))
            ZStack(alignment: .topLeading) {
                UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: V19.trayShadow.opacity(0.10), radius: 14, y: -6)
                DoorWords(t: t)
                DoorBooked(t: t, m: m)
            }
            .frame(width: m.size.width, height: m.size.height - m.sheetTop + 40, alignment: .topLeading)
            .offset(y: sheetY)
            Button { Haptics.tap(); finish() } label: {
                Pika("close", 20).foregroundStyle(V19.ink)
                    .frame(width: 40, height: 40)
                    .background(Color.white, in: Circle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Close")
            .scaleEffect(0.9 + 0.1 * close)
            .opacity(close)
            .offset(x: 16, y: safeTop + 8)
            DoorButtons()
                .frame(width: m.size.width, height: m.bar, alignment: .top)
                .background { Rectangle().fill(Color.white).modifier(V19BarShadow()) }
                .offset(y: m.size.height - m.bar + (m.bar + 12) * (1 - bar))
        }
        .frame(width: m.size.width, height: m.size.height, alignment: .topLeading)
        .clipped()
    }

    func finish() {
        nav.closeSheet()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { nav.restart() }
    }
}

/// Chat and View bookings, the same on both pages after payment.
struct DoorButtons: View {
    @Environment(ToastCenter.self) var toast
    var body: some View {
        HStack(spacing: 12) {
            Button { Haptics.tap(); toast.show("Chat opens here in the app", icon: "bubble.left.fill") } label: {
                Pika("chat", 24).foregroundStyle(V19.ink)
                    .frame(width: 48, height: 48)
                    .overlay(Circle().strokeBorder(V19.border, lineWidth: 1))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Chat")
            Button { Haptics.tap(); toast.show("My bookings opens here in the app", icon: "doc.text.fill") } label: {
                Text("View bookings").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(V19.cta, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(PressStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
    }
}

/// Where things sit on this phone. The hall is drawn 402 wide and scaled to fit.
struct DoorSize {
    let size: CGSize
    static let ticket: CGFloat = 236
    /// How tall this page's ticket is, and how much of the picture shows below the clock.
    var ticket: CGFloat = 236
    var photo: CGFloat = 128
    let bar = V19Footer.tray + V19.safeBottom
    /// Everything on the booked page always fits above the button bar.
    /// The photo is a short picture, and the room that's left goes to air and slightly taller boxes.
    /// Phones too short for that keep the closer spacing, and the shortest ones a tighter one still.
    var close: CGFloat { 16 + ticket + 24 + 24 + 12 + 96 + 8 + 80 + 16 }
    var open: CGFloat { 24 + ticket + 32 + 24 + 16 + 116 + 8 + 100 + 20 }
    var room: CGFloat { size.height - bar - V19.safeTop - photo }
    /// 0 close, 1 open.
    var air: CGFloat { min(1, max(0, (room - close) / (open - close))) }
    /// Very tall phones: the boxes take a little more before the photo does.
    var spare: CGFloat { min(16, max(0, (room - open) / 2)).rounded() }
    var tight: Bool { size.height - bar - close < 96 }
    private func fit(_ least: CGFloat, _ close: CGFloat, _ open: CGFloat) -> CGFloat {
        tight ? least : (close + (open - close) * air).rounded()
    }
    var top: CGFloat { fit(16, 16, 24) }
    var gap: CGFloat { fit(16, 24, 32) }
    var headGap: CGFloat { fit(8, 12, 16) }
    var bigTile: CGFloat { fit(88, 96, 116) + spare }
    var smallTile: CGFloat { fit(72, 80, 100) + spare }
    var foot: CGFloat { fit(12, 16, 20) }
    /// Narrow phones (375 wide) give the names a little more room, so none is cut short.
    var side: CGFloat { size.width < 385 ? 8 : 12 }
    var content: CGFloat { top + ticket + gap + 24 + headGap + bigTile + 8 + smallTile }
    var sheetTop: CGFloat { size.height - bar - foot - content }
    var loadingTop: CGFloat { size.height - 224 }
    var scale: CGFloat { max(size.width / 402, (loadingTop + 30) / 680) }
    var left: CGFloat { (size.width - 402 * scale) / 2 }
}

// MARK: The hall, the door and the room behind it

private struct DoorHall: View {
    let t: Double
    let m: DoorSize
    let room: String

    // The doorway in the wall picture (1024 x 1536), at 453 x 680.
    static let hall = CGSize(width: 453, height: 680)
    static let door = CGRect(x: 127.5, y: 64.2, width: 193, height: 509.6)

    var body: some View {
        let s = m.scale
        let hall = CGSize(width: Self.hall.width * s, height: Self.hall.height * s)
        let door = CGRect(x: Self.door.minX * s, y: Self.door.minY * s, width: Self.door.width * s, height: Self.door.height * s)
        let hallX = m.left - 25 * s
        let zoom = 1 / (1 - 0.71 * DoorClock.walked(t))
        let anchor = UnitPoint(x: door.midX / hall.width, y: door.midY / hall.height)
        let middle = CGPoint(x: hallX + door.midX, y: door.midY)
        let way = CGRect(x: middle.x - door.width * zoom / 2, y: middle.y - door.height * zoom / 2,
                         width: door.width * zoom, height: door.height * zoom)
        let swing = DoorClock.swing(t)
        ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                Image(uiImage: DoorArt.image("DoorWall")).resizable().frame(width: hall.width, height: hall.height)
                spill(swing, door, hall)
            }
            .frame(width: hall.width, height: hall.height, alignment: .topLeading)
            .scaleEffect(zoom, anchor: anchor)
            .offset(x: hallX)

            behind(way)

            ZStack {
                DoorFrameShade(s: s)
                Image(uiImage: DoorArt.image("DoorLeaf")).resizable()
                    .overlay {
                        LinearGradient(colors: [Color(hex: 0x281A0E).opacity(0.72), Color(hex: 0x281A0E).opacity(0.36)], startPoint: .leading, endPoint: .trailing)
                            .opacity(min(1, swing / 80) * 0.9)
                    }
                    .frame(width: door.width, height: door.height)
                    .modifier(DoorSwing(degrees: swing, depth: 1300 * s))
            }
            .frame(width: door.width, height: door.height)
            .clipped()
            .scaleEffect(zoom)
            .offset(x: hallX + door.minX, y: door.minY)

            // A line of warm light under the door while it loads.
            Ellipse()
                .fill(EllipticalGradient(colors: [Color(hex: 0xFFE2A8).opacity(0.95), Color(hex: 0xFFE2A8).opacity(0)], center: .center))
                .frame(width: door.width - 8 * s, height: 14 * s)
                .opacity(glow)
                .offset(x: hallX + door.minX + 4 * s, y: door.maxY - 8 * s)
                .allowsHitTesting(false)
        }
        .frame(width: m.size.width, height: m.size.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    /// Up as the door comes ajar, gone as it opens.
    var glow: Double {
        DoorClock.soft(DoorClock.ramp(t, DoorClock.ajar, 2300)) * (1 - DoorClock.soft(DoorClock.ramp(t, DoorClock.open - 400, 700)))
    }

    /// The real room photo fills the doorway, then settles into the picture at the top as the sheet comes up.
    func behind(_ way: CGRect) -> some View {
        let image = DoorArt.image(room)
        let ratio = image.size.height > 0 ? image.size.width / image.size.height : 1.95
        // The best view of the Deluxe photo is right of its middle: the desk and the chair.
        let deluxe = room == "Room-deluxe1"
        let p = DoorClock.settled(t), s = m.scale
        let tall = 684 * s
        let shown = m.sheetTop + 28
        let ends = max(shown * 1.36, m.size.width / ratio * 1.02)
        let height = tall + (ends - tall) * p
        let look = (deluxe ? 690 / 1170.0 : 0.5) * (1 - p) + (deluxe ? 546 / 1170.0 : 0.5) * p
        let x0 = m.left + 199 * s
        let mid = x0 + (m.size.width / 2 - x0) * p
        let y = -22 * s * (1 - p) - (ends - shown) / 2 * p
        // Settled, the photo always reaches both edges of the screen.
        let x = mid - look * height * ratio
        let edge = min(0, max(m.size.width - height * ratio, x))
        return ZStack(alignment: .topLeading) {
            Image(uiImage: image).resizable()
                .frame(width: tall * ratio, height: tall)
                .scaleEffect(height / tall, anchor: .topLeading)
                .offset(x: x + (edge - x) * p - way.minX, y: y - way.minY)
            Color(hex: 0xFFF3DC).opacity(0.5 * (1 - DoorClock.soft(DoorClock.ramp(t, DoorClock.open + 200, 1700))))
        }
        .frame(width: way.width, height: way.height, alignment: .topLeading)
        .clipped()
        .offset(x: way.minX, y: way.minY)
    }

    /// Light on the floor that widens with the door.
    func spill(_ swing: Double, _ door: CGRect, _ hall: CGSize) -> some View {
        let s = m.scale
        return LinearGradient(colors: [Color(hex: 0xFFF0D0).opacity(0.62), Color(hex: 0xFFF0D0).opacity(0.10)], startPoint: .top, endPoint: .bottom)
            .frame(width: door.width + 74 * s, height: hall.height - door.maxY)
            .clipShape(DoorSpill())
            .opacity(min(1, swing / 62) * 0.62)
            .offset(x: door.minX - 24 * s, y: door.maxY)
    }
}

private struct DoorSpill: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.width * 0.09, y: 0))
            p.addLine(to: CGPoint(x: r.width * 0.75, y: 0))
            p.addLine(to: CGPoint(x: r.width, y: r.height))
            p.addLine(to: CGPoint(x: 0, y: r.height))
            p.closeSubpath()
        }
    }
}

/// The depth of the wall inside the doorway.
private struct DoorFrameShade: View {
    let s: CGFloat
    var body: some View {
        let dark = Color(hex: 0x342414)
        ZStack {
            HStack(spacing: 0) {
                LinearGradient(colors: [dark.opacity(0.30), dark.opacity(0)], startPoint: .leading, endPoint: .trailing).frame(width: 26 * s)
                Spacer(minLength: 0)
                LinearGradient(colors: [dark.opacity(0), dark.opacity(0.26)], startPoint: .leading, endPoint: .trailing).frame(width: 26 * s)
            }
            VStack(spacing: 0) {
                LinearGradient(colors: [dark.opacity(0.34), dark.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 28 * s)
                Spacer(minLength: 0)
            }
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                LinearGradient(colors: [Color(hex: 0xB9B0A5), Color(hex: 0xE9E4DD)], startPoint: .leading, endPoint: .trailing).frame(width: 7 * s)
            }
            VStack(spacing: 0) {
                LinearGradient(colors: [Color(hex: 0xCFC7BD), Color(hex: 0xA99F93)], startPoint: .top, endPoint: .bottom).frame(height: 6 * s)
                Spacer(minLength: 0)
            }
        }
    }
}

/// Turns on its left edge, away from us, seen from straight in front of the middle of the door.
private struct DoorSwing: GeometryEffect {
    let degrees: Double
    let depth: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        var eye = CATransform3DIdentity
        eye.m34 = -1 / depth
        var t = CATransform3DMakeTranslation(0, -size.height / 2, 0)
        t = CATransform3DConcat(t, CATransform3DMakeRotation(degrees * .pi / 180, 0, 1, 0))
        t = CATransform3DConcat(t, CATransform3DMakeTranslation(-size.width / 2, 0, 0))
        t = CATransform3DConcat(t, eye)
        t = CATransform3DConcat(t, CATransform3DMakeTranslation(size.width / 2, size.height / 2, 0))
        return ProjectionTransform(t)
    }
}

// MARK: The words while it loads

private struct DoorWords: View {
    let t: Double
    static let lines: [(String, Double, Double)] = [
        ("Taking your payment", 240, 2600), ("Sending it to our team", 2600, 6100)
    ]
    var body: some View {
        let shown = DoorClock.ease((t - 240) / 700)
        let gone = DoorClock.soft(DoorClock.ramp(t, DoorClock.up - 60, 260))
        VStack(spacing: 12) {
            Text("Processing your booking").font(.sauce(size: 24, weight: .semibold)).foregroundStyle(V19.ink)
            ZStack {
                ForEach(Self.lines.indices, id: \.self) { i in
                    let (text, from, to) = Self.lines[i]
                    let comes = DoorClock.ease((t - from - (i == 0 ? 0 : 120)) / 520)
                    let goes = DoorClock.soft(DoorClock.ramp(t, to, 300))
                    Text(text).font(.sauce(size: 14)).foregroundStyle(V19.grey)
                        .opacity(comes * (1 - goes))
                        .offset(y: (i == 0 ? 0 : 8 * (1 - comes)) - 8 * goes)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 36)
        .opacity(shown * (1 - gone))
        .offset(y: 14 * (1 - shown) - 6 * gone)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Processing your booking. This takes a few seconds.")
        .accessibilityHidden(t > DoorClock.up)
    }
}

// MARK: The booked page

/// The booking is one ticket. amber+ sits open below it, so the two never read as one thing.
private struct DoorBooked: View {
    let t: Double
    let m: DoorSize

    func part(_ i: Int) -> Double { DoorClock.ease((t - DoorClock.up - 130 - Double(i) * 60) / 800) }
    func plus(_ i: Int) -> Double { DoorClock.ease((t - DoorClock.up - 520 - Double(i) * 70) / 900) }

    var body: some View {
        let hit = DoorClock.ramp(t, DoorClock.stamp, 560)
        // Comes down fast, lands with a tiny give, and the ticket feels it.
        let down = min(1, hit * 2), after = max(0, hit * 2 - 1)
        let press = pow(down, 2.4)
        let scale = hit < 0.5 ? 1.5 - 0.54 * press : 0.96 + 0.04 * (1 - pow(1 - after, 3))
        let give = DoorClock.ramp(t, DoorClock.stamp + 270, 460)
        let nudge = give < 0.28 ? give / 0.28 * 2 : 2 * (1 - DoorClock.soft((give - 0.28) / 0.72))
        VStack(spacing: m.gap) {
            ZStack(alignment: .topLeading) {
                DoorTicketShape().modifier(DoorRise(p: part(0)))
                DoorTicketWords().modifier(DoorRise(p: part(1)))
                DoorTicketDates().modifier(DoorRise(p: part(2))).offset(y: 140)
                Image(uiImage: DoorArt.image("ProcessingStamp")).resizable()
                    .frame(width: 120, height: 108)
                    .rotationEffect(.degrees(7 * (1 - press)))
                    .scaleEffect(scale)
                    .opacity(hit == 0 ? 0 : min(1, down * 2.5))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 4)
                    .offset(y: 12)
                    .accessibilityLabel("Booking being processed")
            }
            .frame(height: DoorSize.ticket)
            .offset(y: nudge)
            VStack(spacing: m.headGap) {
                DoorPlusHeader().modifier(DoorRise(p: plus(0), y: 28))
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        DoorOffer(image: "Plus-Kit", name: "Essential Kit", deal: "Save 70%", height: m.bigTile, side: m.side).modifier(DoorRise(p: plus(1), y: 28))
                        DoorOffer(image: "Plus-Flights", name: "Flights", deal: "Flat 7% Off", height: m.bigTile, side: m.side).modifier(DoorRise(p: plus(2), y: 28))
                    }
                    HStack(spacing: 8) {
                        DoorOffer(image: "Plus-Forex", name: "Forex Card", height: m.smallTile, side: m.side).modifier(DoorRise(p: plus(3), y: 28))
                        DoorOffer(image: "Plus-Pickup", name: "Airport Pickup", height: m.smallTile, side: m.side).modifier(DoorRise(p: plus(4), y: 28))
                        DoorOffer(image: "Plus-Sim", name: "SIM Card", height: m.smallTile, side: m.side).modifier(DoorRise(p: plus(5), y: 28))
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, m.top)
        .accessibilityHidden(t < DoorClock.up)
        .allowsHitTesting(t > DoorClock.up + 900)
    }
}

struct DoorRise: ViewModifier {
    let p: Double
    var y: CGFloat = 24
    func body(content: Content) -> some View { content.opacity(p).offset(y: y * (1 - p)) }
}

private struct DoorTicketShape: View {
    var body: some View {
        // The tear line sits 132 down.
        V19Ticket(inset: 0.5, below: DoorSize.ticket - 132).stroke(V19.border, lineWidth: 1)
            .overlay(alignment: .top) {
                StayDash().stroke(V19.softBorder, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [4, 4]))
                    .frame(height: 1).padding(.horizontal, 16).offset(y: 131.5)
            }
            .accessibilityHidden(true)
    }
}

/// The same message as the live page, shorter: it's being processed and the team will be in touch.
private struct DoorTicketWords: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("We’re processing\nyour booking!")
                .font(.sauce(size: 20, weight: .semibold)).foregroundStyle(V19.ink)
                .lineLimit(2).lineSpacing(0).minimumScaleFactor(0.8)
                .frame(height: 2 * Sauce.line(20), alignment: .leading)
            Text("Our team will connect with you in the next few hours.")
                .font(.sauce(size: 14)).foregroundStyle(V19.grey)
                .lineLimit(2).minimumScaleFactor(0.85)
                .frame(height: 2 * Sauce.line(14), alignment: .topLeading)
        }
        .frame(height: 108)
        .padding(.top, 12)
        .padding(.leading, 20)
        .padding(.trailing, 124)
        .accessibilityElement(children: .combine)
    }
}

/// What they're booking: the room, then the stay on one line, the same way the room card shows it.
struct DoorTicketDates: View {
    var gap: CGFloat = 8
    var label: CGFloat = 2
    @Environment(Booking.self) var booking
    var property: String { Prototype.property }
    /// Whether the room and the property need a line each.
    static func wraps(_ booking: Booking, width: CGFloat) -> Bool {
        ceil(("\(booking.room) at \(Prototype.property)" as NSString).size(withAttributes: [.font: Sauce.ui(14, .medium)]).width) > width
    }
    var body: some View {
        VStack(alignment: .leading, spacing: gap) {
            ViewThatFits(in: .horizontal) {
                Text("\(booking.room) at \(property)").frame(height: Sauce.line(14))
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(booking.room) at").frame(height: Sauce.line(14))
                    Text(property).minimumScaleFactor(0.85).frame(height: Sauce.line(14))
                }
            }
            .font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.value)
            .lineLimit(1)
            HStack(alignment: .top, spacing: 12) {
                day("Move in", booking.moveIn, .leading)
                HStack(spacing: 8) {
                    rule
                    Text("\(booking.weeks) weeks").font(.sauce(size: 12)).foregroundStyle(V19.grey).fixedSize()
                    rule
                }
                .frame(height: 20)
                day("Move out", booking.moveOut, .trailing)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(booking.room) at \(property). Move in \(booking.moveIn), \(booking.weeks) weeks, move out \(booking.moveOut)")
    }
    var rule: some View { Capsule().fill(V19.border).frame(height: 1).frame(maxWidth: .infinity) }
    func day(_ name: String, _ date: String, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: label) {
            Text(date).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
            Text(name).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
        }
        .fixedSize()
    }
}

struct DoorPlusHeader: View {
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text("Move-In Ready").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.heading)
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 4) {
                Text("Powered by").font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
                    .padding(.bottom, 2)
                Image(uiImage: DoorArt.image("AmberPlus")).resizable().frame(width: 80, height: 21.6)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Powered by amber plus")
        }
        .frame(height: 24)
    }
}

/// One amber+ offer, as a box with an arrow so it reads as a button. Nothing is ticked or picked for them.
struct DoorOffer: View {
    @Environment(ToastCenter.self) var toast
    let image: String
    let name: String
    var deal: String?
    let height: CGFloat
    let side: CGFloat

    var body: some View {
        let big = deal != nil
        Button { Haptics.tap(); toast.show("\(name) opens here in the app", icon: "sparkles") } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 4) {
                    Image(uiImage: DoorArt.image(image)).resizable().scaledToFit()
                        .frame(width: big ? 52 : 44, height: big ? 40 : 32, alignment: .leading)
                    Spacer(minLength: 0)
                    if let deal {
                        Text(deal).font(.sauce(size: 12, weight: .semibold)).foregroundStyle(.white)
                            .lineLimit(1).fixedSize()
                            .frame(height: Sauce.line(12))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(V19.okGreen, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }
                }
                Spacer(minLength: 0)
                HStack(spacing: 0) {
                    Text(name).font(.sauce(size: big ? 14 : 12, weight: .semibold))
                        .lineLimit(1).minimumScaleFactor(0.85)
                        .frame(height: Sauce.line(big ? 14 : 12))
                    Spacer(minLength: 4)
                    Pika("chevron-right", 16)
                }
                .foregroundStyle(V19.ink)
            }
            .padding(.horizontal, side).padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .frame(height: height)
        }
        .buttonStyle(DoorTileStyle())
        .accessibilityLabel([name, deal].compactMap { $0 }.joined(separator: ", "))
    }
}

/// White box, thin border, no shadow. It dips and greys a little under the finger.
private struct DoorTileStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        configuration.label
            .background { shape.fill(configuration.isPressed ? Color(hex: 0xF7F8F9) : .white) }
            .overlay(shape.strokeBorder(V19.border, lineWidth: 1))
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.smooth(duration: 0.25), value: configuration.isPressed)
    }
}
