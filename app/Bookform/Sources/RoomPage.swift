import SwiftUI
import UIKit

// MARK: - Choose your room (Figma "2 · Choose your room")
//
// Closed rooms are one line. The tapped one opens in place: the card grows and its photos fade in where they stay, with
// move in, stay and move out in a list under them. One closes while the other opens on the same spring, so the page
// never changes height mid-move. With more than 5 rooms a button floats above the bar and opens the whole list.
// Closed, a room says "From" with its lowest price. Opened, a move-in date and a stay length are already picked,
// so it shows the exact price for them, and it follows every change.

enum RoomMotion {
    /// Opening a room, and the page following it. Quick, with no bounce.
    static var open: Animation { calm ?? .spring(response: 0.32, dampingFraction: 1) }
    /// Sheets, and the other places that move like one. No bounce.
    static var card: Animation { calm ?? .spring(response: 0.46, dampingFraction: 1) }
    /// The room list, the dates and the button.
    static var panel: Animation { calm ?? .spring(response: 0.48, dampingFraction: 0.92) }
    /// The white tile under the stay lengths.
    static var tile: Animation { calm ?? .spring(response: 0.38, dampingFraction: 0.88) }
    private static var calm: Animation? { UIAccessibility.isReduceMotionEnabled ? .easeOut(duration: 0.15) : nil }
}

// MARK: - Rooms and stays

struct RoomShot {
    let image: String
    var zoom: CGFloat = 1
    var anchor: UnitPoint = .center
}

struct RoomOption: Identifiable {
    let id: String
    let name: String
    let kind: String
    let icon: String
    let from: Int
    let size: Int
    let shots: [RoomShot]
    /// The first move-in date, then a later one that costs a little more.
    let starts: [Date]
}

struct RoomStay: Equatable {
    var length = 0
    var later = 0
    var moveIn: Date
}

@Observable final class RoomPicks {
    static let lengths = [51, 44, 39]
    static let rowHeight: CGFloat = 76
    /// Between the room boxes.
    var gap: CGFloat { 12 }
    /// The final card: photos, the room and its price, then the stay as a list.
    static let ticketHeight: CGFloat = 406
    static let ticketPhoto: CGFloat = 176

    let rooms: [RoomOption]
    var open: String
    /// The room whose opening has finished; its photos can be swiped from then on.
    var settled: String?
    var stays: [String: RoomStay]
    var listOpen = false
    /// They have opened the room list, so its button no longer needs to catch their eye.
    var compared = false
    var datesOpen = false
    /// The three stay lengths, in a card like the dates.
    var staysOpen = false
    /// They have moved on to the steps, so the photos rest.
    var away = false
    /// The final card, with the stay as a list.
    var ticket = false
    /// One page: the open card is on its way to being the ticket, so its photo and outline aren't drawn here.
    var lifted = false
    /// One page: how far up the room page is drawn. On the way to a form the picked card goes up under the top bar.
    var rise: CGFloat = 0
    /// Only the picked card is drawn, for while it goes up or comes back down.
    var alone = false
    /// The picked card was scrolled out of sight, so there is nothing to see going up.
    var unseen = false
    /// The card is up there, so the room page isn't drawn.
    var gone = false
    /// The photo the open room is on.
    @ObservationIgnored var face: RoomShot?
    var topGap: CGFloat { ticket ? 0 : gap }
    var position = ScrollPosition(edge: .top)
    var scrolled = false
    @ObservationIgnored var viewport: CGFloat = 0
    @ObservationIgnored var offsetY: CGFloat = 0

    init() {
        // -rooms 3 shows only Vega's own three rooms.
        let args = ProcessInfo.processInfo.arguments
        let three = args.firstIndex(of: "-rooms").map { $0 + 1 < args.count && args[$0 + 1] == "3" } ?? false
        let all = Self.vega
        rooms = three ? all.filter { ["deluxe", "bronze", "gold"].contains($0.id) } : all
        open = "deluxe"
        settled = "deluxe"
        stays = Dictionary(uniqueKeysWithValues: all.map { ($0.id, RoomStay(moveIn: $0.starts[0])) })
    }

    var current: RoomOption { rooms.first { $0.id == open } ?? rooms[0] }
    var stay: RoomStay { stays[current.id]! }
    /// The list button is only worth its space when the rooms don't fit a quick scroll.
    var many: Bool { rooms.count > 5 }

    func price(_ r: RoomOption, length: Int? = nil, later: Int? = nil) -> Int {
        let s = stays[r.id]!
        return r.from + (length ?? s.length) * 10 + (later ?? s.later) * 15
    }
    func moveOut(_ r: RoomOption, from date: Date? = nil, length: Int? = nil) -> Date {
        let s = stays[r.id]!
        return Self.calendar.date(byAdding: .day, value: Self.lengths[length ?? s.length] * 7 - 1, to: date ?? s.moveIn)!
    }

    /// Opens a room and brings it into view, with the room above it still showing.
    func choose(_ id: String) {
        guard let n = rooms.firstIndex(where: { $0.id == id }) else { return }
        settled = nil
        let y = offset(for: n)
        withAnimation(ticket ? RoomMotion.open : RoomMotion.card, completionCriteria: .logicallyComplete) {
            open = id
            position.scrollTo(y: y)
        } completion: {
            if self.open == id { self.settled = id }
        }
    }
    func offset(for n: Int) -> CGFloat {
        max(0, min(farthest, CGFloat(n - 1) * (Self.rowHeight + gap)))
    }
    var openHeight: CGFloat { ticket ? Self.ticketHeight : 428 }
    /// How far down the page can scroll.
    var farthest: CGFloat {
        let rows = CGFloat(rooms.count) * (Self.rowHeight + gap)
        return max(0, rows - gap + topGap + openHeight - Self.rowHeight + bottomRoom - viewport)
    }
    var bottomRoom: CGFloat { many ? 76 : (ticket ? 0 : 20) }

    func pick(length: Int) {
        withAnimation(RoomMotion.tile) { stays[current.id]!.length = length }
        withAnimation(RoomMotion.panel) { staysOpen = false }
    }
    func pick(date: Date, later: Int) {
        withAnimation(RoomMotion.tile) {
            stays[current.id]!.moveIn = date
            stays[current.id]!.later = later
        }
        withAnimation(RoomMotion.panel) { datesOpen = false }
    }
    func toggleList() { compared = true; withAnimation(RoomMotion.panel) { listOpen.toggle() } }
    func closePanels() { withAnimation(RoomMotion.panel) { listOpen = false; datesOpen = false; staysOpen = false } }

    /// What the rest of the bookform needs: this room with the stay they picked.
    var booked: RoomType {
        let r = current
        return RoomType(id: r.id, name: r.name, kind: r.kind, images: r.shots.map(\.image), weekly: price(r), availableFrom: "",
                        weeks: Self.lengths[stay.length], moveIn: Self.text(stay.moveIn), moveOut: Self.text(moveOut(r)), features: [])
    }

    // MARK: Dates

    static let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        c.firstWeekday = 2
        return c
    }()
    private static func formatter(_ f: String) -> DateFormatter {
        let d = DateFormatter()
        d.locale = Locale(identifier: "en_US_POSIX"); d.timeZone = TimeZone(identifier: "UTC"); d.dateFormat = f
        return d
    }
    private static let day = formatter("d MMM yyyy")
    private static let month = formatter("MMMM yyyy")
    static func text(_ d: Date) -> String { day.string(from: d) }
    static func monthText(_ d: Date) -> String { month.string(from: d) }
    static func date(_ y: Int, _ m: Int, _ d: Int) -> Date { calendar.date(from: DateComponents(year: y, month: m, day: d))! }

    // MARK: Rooms

    /// Deluxe Ensuite, Bronze Studio and Gold Studio are Vega's own. The other five are samples, so the long list can be tried.
    /// So are the 44 and 39 week prices and the later dates.
    static let vega: [RoomOption] = {
        let autumn = [date(2025, 10, 15), date(2026, 1, 5)]
        let a = RoomShot(image: "Room-deluxe1"), b = RoomShot(image: "Room-deluxe2")
        let c = RoomShot(image: "Room-bronze"), d = RoomShot(image: "Room-gold")
        let desk = RoomShot(image: "Room-deluxe1", zoom: 1.7, anchor: UnitPoint(x: 0.96, y: 0.86))
        let table = RoomShot(image: "Room-bronze", zoom: 1.6, anchor: UnitPoint(x: 0.06, y: 0.92))
        let bed = RoomShot(image: "Room-gold", zoom: 1.6, anchor: UnitPoint(x: 0.7, y: 0.4))
        let kitchen = "Private kitchen", fork = "fork.knife"
        return [
            RoomOption(id: "deluxe", name: "Deluxe Ensuite", kind: "Private room", icon: "bed.double", from: 395, size: 18, shots: [a, b, desk], starts: autumn),
            RoomOption(id: "premium", name: "Premium Ensuite", kind: "Private room", icon: "bed.double", from: 410, size: 20, shots: [b, a], starts: autumn),
            RoomOption(id: "bronze", name: "Bronze Studio", kind: "Entire studio", icon: "house", from: 480, size: 15, shots: [c, table],
                       starts: [date(2025, 12, 1), date(2026, 1, 12)]),
            RoomOption(id: "gold", name: "Gold Studio", kind: kitchen, icon: fork, from: 505, size: 22, shots: [d, bed],
                       starts: [date(2026, 10, 1), date(2027, 1, 4)]),
            RoomOption(id: "premiumStudio", name: "Premium Studio", kind: kitchen, icon: fork, from: 525, size: 24, shots: [d, b], starts: autumn),
            RoomOption(id: "platinum", name: "Platinum Studio", kind: kitchen, icon: fork, from: 540, size: 26, shots: [c, bed], starts: autumn),
            RoomOption(id: "duplex", name: "Duplex Studio", kind: kitchen, icon: fork, from: 560, size: 28, shots: [b, d], starts: autumn),
            RoomOption(id: "penthouse", name: "Penthouse Studio", kind: kitchen, icon: fork, from: 590, size: 32, shots: [c, d], starts: autumn),
        ]
    }()
}

// MARK: - The page

/// Choosing the room is a full page under the same header, above the same bar.
struct V19RoomPage: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(V19Bar.self) var bar
    @Environment(RoomPicks.self) var picks
    let pick: (RoomType) -> Void
    /// False while the page waits behind the steps, ready for Edit.
    var here = true
    @State var gone = false

    var body: some View {
        @Bindable var picks = picks
        GeometryReader { g in
            ScrollView {
                VStack(spacing: picks.gap) {
                    ForEach(picks.rooms) { r in RoomRow(room: r, width: g.size.width - 2 * V19.side(picks.ticket)) }
                }
                .padding(.horizontal, V19.side(picks.ticket))
                .padding(.top, picks.topGap)
                .padding(.bottom, picks.bottomRoom)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollPosition($picks.position)
            .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y > 4 } action: { _, s in
                withAnimation(.easeOut(duration: 0.2)) { picks.scrolled = s }
            }
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, y in picks.offsetY = y }
            .onChange(of: g.size.height, initial: true) { _, h in picks.viewport = h }
        }
        .overlay(alignment: .top) {
            Rectangle().fill(Color(hex: 0xE9EBEE)).frame(height: 1).opacity(picks.scrolled ? 1 : 0)
        }
        .overlay(alignment: .bottom) {
            // Rooms fade out under the floating button.
            LinearGradient(colors: [.white.opacity(0), .white], startPoint: .top, endPoint: .bottom)
                .frame(height: 72)
                .opacity(picks.many ? 1 : 0)
                .allowsHitTesting(false)
        }
        .padding(.bottom, V19Footer.clear(pay: false))
        .background(Color.white)
        .onAppear(perform: arrive)
        .onChange(of: here) { _, h in if h { arrive() } else { picks.away = true } }
        .onChange(of: picks.price(picks.current), initial: true) { _, p in bar.roomPrice = "£\(p)" }
        .onChange(of: picks.booked.weeks, initial: true) { _, w in bar.roomWeeks = w }
        .onChange(of: bar.nextTick) {
            guard !gone, nav.sheetStep == 1 else { return }
            gone = true
            pick(picks.booked)
        }
    }

    func arrive() {
        gone = false
        picks.away = !here
        // Opened from a room on the property page, or from Edit: that room is the open one.
        if let r = picks.rooms.first(where: { $0.name == booking.room }), r.id != picks.open {
            picks.open = r.id
            picks.settled = r.id
        }
        if let n = picks.rooms.firstIndex(where: { $0.id == picks.open }) {
            DispatchQueue.main.async { picks.position.scrollTo(y: picks.offset(for: n)) }
        }
    }
}

// MARK: - One room, closed or open

struct RoomRow: View {
    @Environment(RoomPicks.self) var picks
    @Environment(V19Bar.self) private var openBar: V19Bar?
    let room: RoomOption
    let width: CGFloat
    /// The place on the row of photos they're on. The row goes round and round, so it can be far to either side of 0.
    @State var shot: Int? = 0
    @State var touching = false
    /// Goes up when they swipe, so the photos wait before they move on again.
    @State var swiped = 0
    /// The next photo while it comes up over this one, and whether it's up.
    @State var next: Int?
    /// When the photo changes next, and the last swipe that was allowed for.
    @State var turn = Date()
    @State var counted = 0
    @State var shown = false
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var open: Bool { picks.open == room.id }
    var shotNow: Int { shotAt(shot ?? 0) }
    /// Which photo hangs at a place on the row, also left of the first.
    func shotAt(_ place: Int) -> Int { let n = room.shots.count; return (place % n + n) % n }
    /// How many times round there is on each side. After every swipe the row is quietly back in the middle, so nobody gets to an end.
    static let rounds = 60
    /// Photos play while this room is the open one and nothing covers it.
    var plays: Bool {
        picks.ticket && open && picks.settled == room.id && !touching && !reduceMotion
            && !picks.listOpen && !picks.datesOpen && !picks.staysOpen && !picks.away && room.shots.count > 1
    }
    /// The words that belong to one state are gone before the other state's arrive, so they never overlap.
    func fade(in entering: Bool) -> Animation {
        if picks.ticket { return entering ? .easeOut(duration: 0.16).delay(0.1) : .easeOut(duration: 0.09) }
        return entering ? .easeOut(duration: 0.24).delay(0.14) : .easeOut(duration: 0.1)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            closedLine
                .opacity(open ? 0 : 1)
                .animation(fade(in: !open), value: open)
            if picks.ticket { stillPhoto.opacity(open && picks.lifted ? 0 : 1) } else { photo }
            details
                .frame(width: width)
                // Final: the words wait in their place and the card uncovers them.
                .offset(y: picks.ticket ? RoomPicks.ticketPhoto : open ? 192 : 92)
                .opacity(open ? 1 : 0)
                .animation(fade(in: open), value: open)
                .allowsHitTesting(open)
                .accessibilityHidden(!open)
            if !open {
                Button { Haptics.tap(); picks.choose(room.id) } label: { Color.clear.contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .frame(width: width, height: RoomPicks.rowHeight)
                    .accessibilityLabel("\(room.name), \(room.size) square metres, from £\(room.from) a week")
            }
        }
        .frame(width: width, height: open ? picks.openHeight : RoomPicks.rowHeight, alignment: .topLeading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            ZStack {
                if picks.ticket {
                    // Every room is a box with the light line. The picked one has the darker line a tapped field has.
                    RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.border, lineWidth: 1)
                    RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.fieldOn, lineWidth: 4 / 3)
                        .opacity(open ? 1 : 0)
                        .animation(.easeOut(duration: open ? 0.2 : 0.28), value: open)
                } else {
                    RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color(hex: 0xDFE2E7), lineWidth: 1)
                    RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.ink, lineWidth: 2).opacity(open ? 1 : 0)
                }
            }
            .opacity(open && picks.lifted ? 0 : 1)
            .allowsHitTesting(false)
        }
        .onChange(of: open ? shotNow : -1, initial: true) { _, n in if n >= 0 { picks.face = room.shots[n] } }
        // The card moves as one piece. Without this the words and the photo follow their own fade's timing and drift inside it.
        .geometryGroup()
        // The other rooms are gone before the form comes to where they were, and only return once it has left.
        .animation(picks.alone ? .easeOut(duration: 0.12) : .easeOut(duration: 0.24).delay(0.3)) {
            $0.opacity(picks.alone && (!open || picks.unseen) ? 0 : 1)
        }
    }

    @ViewBuilder var closedLine: some View {
        if picks.ticket { calmLine } else { firstLine }
    }

    /// Final: the name steps back. "From" sits on top of the price, both on one left edge that is the same in every row.
    var calmLine: some View {
        HStack(spacing: 12) {
            shotView(room.shots[0])
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(room.name).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.selected).frame(height: 18)
                Text("\(room.size) sqm · 39–51 weeks").font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: 14)
            }
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 4) {
                Text("From").font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: 18)
                (Text("£\(room.from)").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                 + Text("/week").font(.sauce(size: 12)).foregroundStyle(V19.grey))
                    .monospacedDigit()
                    .frame(height: 14)
            }
            .fixedSize()
        }
        .lineLimit(1)
        .padding(.leading, 10)
        .padding(.trailing, 16)
        .frame(width: width, height: RoomPicks.rowHeight)
        .accessibilityHidden(true)
    }

    var firstLine: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(room.name).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
                Text("\(room.size) sqm · 39–51 weeks").font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14))
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 0) {
                (Text("From ").font(.sauce(size: 14)).foregroundStyle(V19.grey)
                 + Text("£\(room.from)").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)).frame(height: Sauce.line(16))
                Text("a week").font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14))
            }
        }
        .lineLimit(1)
        .padding(.leading, 78)
        .padding(.trailing, 16)
        .frame(width: width, height: RoomPicks.rowHeight)
        .accessibilityHidden(true)
    }

    // MARK: Photo

    /// Final: the photos are always in their place at full width. They only fade, and the card uncovers them.
    var stillPhoto: some View {
        ZStack {
            shotView(room.shots[shotNow])
            if open, picks.settled == room.id { strip(RoomPicks.ticketPhoto) }
            if let next { shotView(room.shots[next]).opacity(shown ? 1 : 0).allowsHitTesting(false) }
        }
        .frame(width: width, height: RoomPicks.ticketPhoto)
        .clipped()
        .overlay(alignment: .bottom) { dots }
        .opacity(open ? 1 : 0)
        .animation(open ? .easeOut(duration: 0.2).delay(0.02) : .easeOut(duration: 0.1), value: open)
        .allowsHitTesting(open)
        .accessibilityHidden(!open)
    }

    /// One picture grows from the thumbnail to the full width. Once it has landed, the swipeable photos take its place.
    var photo: some View {
        ZStack {
            shotView(room.shots[shotNow])
            if open, picks.settled == room.id { strip(192) }
        }
        .frame(width: open ? width : 56, height: open ? 192 : 56)
        .clipShape(RoundedRectangle(cornerRadius: open ? 0 : 8, style: .continuous))
        .overlay(alignment: .bottom) {
            dots
                .opacity(open ? 1 : 0)
                .animation(fade(in: open), value: open)
        }
        .offset(x: open ? 0 : 10, y: open ? 0 : 10)
    }

    func strip(_ height: CGFloat) -> some View {
        let around = picks.ticket && room.shots.count > 1 ? room.shots.count * Self.rounds : 0
        return ScrollView(.horizontal) {
            // Only the photos next to the one they see are drawn.
            LazyHStack(spacing: 0) {
                ForEach(-around..<max(around, room.shots.count), id: \.self) { i in
                    shotView(room.shots[shotAt(i)]).frame(width: width, height: height).id(i)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $shot)
        .onScrollPhaseChange { _, phase in
            if phase == .interacting { touching = true; swiped += 1; withAnimation(.easeOut(duration: 0.15)) { shown = false } }
            if phase == .idle { touching = false; loop() }
        }
        .task(id: PlayKey(on: plays, swiped: swiped)) { await play() }
        .accessibilityLabel("Photos of \(room.name)")
    }

    var dots: some View {
        // By itself the dot changes as softly as the photo; after a swipe it answers at once.
        let now = shown ? (next ?? shotNow) : shotNow
        return HStack(spacing: 6) {
            ForEach(room.shots.indices, id: \.self) { i in
                Circle().fill(.white).frame(width: 6, height: 6).opacity(i == now ? 1 : 0.5)
            }
        }
        .animation(.easeOut(duration: shown ? 1.2 : 0.3), value: now)
        .padding(.bottom, 12)
        .allowsHitTesting(false)
    }

    struct PlayKey: Equatable { let on: Bool; let swiped: Int }

    /// Nothing travels: the next photo comes up softly over this one, about every 8 seconds, so it never pulls the eye
    /// from what they're reading. That is also the rhythm of the line round the room types button, so the two never
    /// play together. After they swipe, it waits before it goes on.
    func play() async {
        guard plays else { return }
        // The cashback lands first, then the line runs round the button, then a photo changes: each has its own turn,
        // kept by the clock so they never drift into each other.
        let now = Date()
        if swiped == counted {
            turn = max(now.addingTimeInterval(7), (openBar?.opened ?? now).addingTimeInterval(7.6))
        } else {
            counted = swiped
            while turn < now.addingTimeInterval(6) { turn += 8.2 }
        }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(max(turn.timeIntervalSinceNow, 0)))
            guard !Task.isCancelled else { return }
            fade(to: (shotNow + 1) % room.shots.count)
            turn += 8.2
        }
    }

    /// Once begun it always finishes, whatever they open meanwhile, unless they swipe.
    func fade(to coming: Int) {
        quietly { next = coming; shown = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            guard !touching else { next = nil; return }
            withAnimation(.easeInOut(duration: 1.6)) { shown = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.65) {
                guard shown else { next = nil; return }
                // The swipeable photos move to the same picture underneath, then the one on top goes. Nothing is seen.
                quietly { shot = (shot ?? 0) + 1 }
                loop()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { quietly { next = nil; shown = false } }
            }
        }
    }

    func quietly(_ change: () -> Void) {
        var quiet = Transaction()
        quiet.disablesAnimations = true
        withTransaction(quiet, change)
    }

    /// They went some way round: back to the same photo in the middle of the row. It looks the same, so nothing is seen.
    func loop() {
        guard let s = shot, abs(s) > room.shots.count * 10 else { return }
        quietly { shot = shotNow }
    }

    func shotView(_ s: RoomShot) -> some View {
        Color(hex: 0xE9EBEE)
            .overlay { Image(s.image).resizable().scaledToFill().scaleEffect(s.zoom, anchor: s.anchor) }
            .clipped()
    }

    // MARK: Details

    var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            if picks.ticket {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    // The price leads; the name is there to confirm the room.
                    Text(room.name).font(.sauce(size: 16, weight: .medium)).foregroundStyle(V19.selected)
                    Spacer(minLength: 0)
                    (Text("£\(picks.price(room))").font(.sauce(size: 20, weight: .semibold)).foregroundStyle(V19.ink)
                     + Text("/week").font(.sauce(size: 14)).foregroundStyle(V19.grey))
                        .monospacedDigit()
                        // Only the digits that change roll over, together with the price on the bar.
                        .contentTransition(.numericText())
                        .animation(.smooth(duration: 0.35), value: picks.price(room))
                }
                .lineLimit(1)
                .frame(height: 24)
                Text("\(room.size) sqm · \(room.kind) · Private bath").font(.sauce(size: 14)).foregroundStyle(V19.grey)
                    .lineLimit(1).minimumScaleFactor(0.85).frame(height: 18)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
            } else {
            HStack(alignment: .firstTextBaseline) {
                Text(room.name).font(.sauce(size: 18, weight: .semibold)).foregroundStyle(V19.ink)
                Spacer(minLength: 8)
                Text("From ").font(.sauce(size: 14)).foregroundStyle(V19.grey)
                + Text("£\(room.from)").font(.sauce(size: 18, weight: .semibold)).foregroundStyle(V19.ink)
                + Text("/week").font(.sauce(size: 14)).foregroundStyle(V19.grey)
            }
            .lineLimit(1)
            .frame(height: Sauce.line(18))
            // End to end: the first starts at the left edge, the last ends at the right one.
            HStack(spacing: 0) {
                fact("ruler", "\(room.size) sqm")
                Spacer(minLength: 8)
                fact(room.icon, room.kind)
                Spacer(minLength: 8)
                fact("bathtub", "Private bath")
            }
            .frame(height: Sauce.line(14))
            .padding(.top, 14)
            .padding(.bottom, 16)
            }
            if picks.ticket {
                stay
            } else {
                StayLengths(room: room, width: width - 32)
                dates.padding(.top, 12)
            }
        }
        .padding(16)
    }

    // MARK: Final card: from move in to move out

    /// Two open dots and a hairline say "from here to there"; the two raised buttons get the attention.
    /// Move out follows them, so it is plain grey.
    var stay: some View {
        let s = picks.stays[room.id]!
        return HStack(alignment: .top, spacing: 12) {
            StayLine().padding(.top, 16)
            VStack(spacing: 12) {
                stayRow("Move in", RoomPicks.text(s.moveIn), on: picks.datesOpen, hint: "Changes the move-in date") { picks.datesOpen = true }
                stayRow("Stay", "\(RoomPicks.lengths[s.length]) weeks", on: picks.staysOpen, hint: "Shows the other lengths and their prices") { picks.staysOpen = true }
                HStack(spacing: 0) {
                    Text("Move out")
                    Spacer(minLength: 4)
                    Text(RoomPicks.text(picks.moveOut(room))).monospacedDigit()
                        .contentTransition(.numericText())
                        // Starts where the answers in the two buttons start.
                        .padding(.leading, 16)
                        .frame(width: StayRowStyle.pill, alignment: .leading)
                }
                .font(.sauce(size: 14))
                .foregroundStyle(V19.grey)
                .frame(height: 28)
                .accessibilityElement(children: .combine)
            }
        }
        .lineLimit(1)
    }

    func stayRow(_ label: String, _ value: String, on: Bool, hint: String, show: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(RoomMotion.panel) { show() }
        } label: {
            HStack(spacing: 4) {
                Text(value).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink).monospacedDigit()
                    .contentTransition(.numericText())
                Spacer(minLength: 0)
                Pika("chevron-down", 16).foregroundStyle(V19.value)
                    .frame(width: 12)
            }
        }
        .buttonStyle(StayRowStyle(label: label, on: on))
        .accessibilityLabel("\(label), \(value)")
        .accessibilityHint(hint)
    }

    func fact(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 14)).frame(width: 18)
            Text(text).font(.sauce(size: 14)).lineLimit(1).minimumScaleFactor(0.85)
        }
        .foregroundStyle(V19.ink)
    }

    var dates: some View {
        HStack(spacing: 0) {
            Button {
                Haptics.tap()
                withAnimation(RoomMotion.panel) { picks.datesOpen = true }
            } label: {
                HStack(spacing: 0) {
                    dateCell("Move in", RoomPicks.text(picks.stays[room.id]!.moveIn))
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .medium)).foregroundStyle(V19.ink)
                        .padding(.trailing, 14)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Rectangle().fill(V19.muted).frame(width: 1)
            dateCell("Move out", RoomPicks.text(picks.moveOut(room)))
        }
        .frame(height: 56)
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(V19.muted, lineWidth: 1))
    }

    func dateCell(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
            Text(value).font(.sauce(size: 16)).foregroundStyle(V19.ink).monospacedDigit()
                .contentTransition(.numericText())
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(height: 20)
        }
        .padding(.leading, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The row goes grey under a finger and lets go softly.
/// The name on the left, a raised button on the right. The whole row can be tapped; only the button goes in.
struct StayRowStyle: ButtonStyle {
    static let pill: CGFloat = 148
    let label: String
    let on: Bool
    func makeBody(configuration: Configuration) -> some View {
        let down = on || configuration.isPressed
        HStack(spacing: 0) {
            Text(label).font(.sauce(size: 14)).foregroundStyle(V19.value)
            Spacer(minLength: 4)
            configuration.label
                .padding(.leading, 16)
                .padding(.trailing, 12)
                .frame(width: Self.pill, height: 40)
                .background { RaisedButton(down: down) }
                .animation(.easeOut(duration: configuration.isPressed ? 0.1 : 0.24), value: down)
        }
        .contentShape(Rectangle().inset(by: -4))
    }
}

/// Where the stay starts and ends. Light grey outlines, never filled.
struct StayLine: View {
    var body: some View {
        VStack(spacing: 0) {
            dot
            Rectangle().fill(V19.border).frame(width: 1, height: 90)
            dot
        }
        .frame(width: 8)
        .accessibilityHidden(true)
    }

    var dot: some View {
        Circle().strokeBorder(Color(hex: 0xB9C0CB), lineWidth: 1.2).frame(width: 8, height: 8)
    }
}

struct StayDash: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in p.move(to: CGPoint(x: r.minX, y: r.midY)); p.addLine(to: CGPoint(x: r.maxX, y: r.midY)) }
    }
}

/// 51, 44 or 39 weeks, each with its price. A white tile slides to the one they tap.
struct StayLengths: View {
    @Environment(RoomPicks.self) var picks
    let room: RoomOption
    let width: CGFloat

    var body: some View {
        let on = picks.stays[room.id]!.length
        let part = (width - 8) / 3
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white)
                .shadow(color: V19.trayShadow.opacity(0.12), radius: 2, y: 1)
                .frame(width: part, height: 48)
                .offset(x: CGFloat(on) * part)
            HStack(spacing: 0) {
                ForEach(RoomPicks.lengths.indices, id: \.self) { i in
                    Button { Haptics.tap(); picks.pick(length: i) } label: {
                        VStack(spacing: 0) {
                            Text("\(RoomPicks.lengths[i]) weeks").font(.sauce(size: 14, weight: i == on ? .semibold : .medium))
                                .foregroundStyle(i == on ? V19.ink : V19.grey)
                                .frame(height: 20)
                            Text("£\(picks.price(room, length: i))/week").font(.sauce(size: 12)).foregroundStyle(V19.grey)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .frame(height: 16)
                        }
                        .frame(width: part, height: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(i == on ? .isSelected : [])
                }
            }
        }
        .padding(4)
        .background(Color(hex: 0xF3F4F6), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - A thin line that runs round the list button

/// Grows out of the edge beside the arrow, runs once round the button and closes back into the same spot, so
/// people see there is something to tap. Between runs the button looks as it always did.
struct V19EdgeLine: View {
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    let plays: Bool
    /// The cashback strip is up, lifting the button. The line waits until both have come to rest.
    let cashback: Bool
    @State private var progress: CGFloat = 0
    @State private var landed = false

    struct Key: Equatable { let plays: Bool; let cashback: Bool }

    var body: some View {
        Color.clear
            .modifier(V19EdgeRun(progress: progress))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onChange(of: cashback) { _, up in if up { landed = true } }
            .task(id: Key(plays: plays, cashback: cashback)) { await run() }
    }

    /// Again every 8 seconds until they have opened the list. Each run falls between two photo changes, so only
    /// one thing moves at a time.
    func run() async {
        guard plays, !cashback, !reduceMotion else { return }
        try? await Task.sleep(for: .seconds(landed ? 2.35 : 1.8))
        while !Task.isCancelled {
            progress = 0
            withAnimation(.linear(duration: 1.5)) { progress = 1 }
            try? await Task.sleep(for: .seconds(8.2))
        }
    }
}

/// The same line, round the "Check your details" button, once: when the button has opened.
struct V19EdgeOnce: View {
    let plays: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    var body: some View {
        Color.clear
            .modifier(V19EdgeRun(progress: progress, radius: 10))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task(id: plays) {
                progress = 0
                guard plays, !reduceMotion else { return }
                try? await Task.sleep(for: .seconds(0.9))
                guard !Task.isCancelled else { return }
                withAnimation(.linear(duration: 1.6)) { progress = 1 }
            }
    }
}

struct V19EdgeRun: ViewModifier, Animatable {
    var progress: CGFloat
    /// The button's corners. Fully round when left out.
    var radius: CGFloat?
    nonisolated var animatableData: CGFloat { get { progress } set { progress = newValue } }

    /// Sets off and arrives gently.
    static func ease(_ x: CGFloat) -> CGFloat { let c = min(max(x, 0), 1); return c * c * (3 - 2 * c) }

    func body(content: Content) -> some View {
        // The front leaves first and the back follows, so the line is nothing at both ends of its run.
        let front = Self.ease(progress / 0.82), back = Self.ease((progress - 0.18) / 0.82)
        let length = max(front - back, 0), parts = 20
        // Plain shapes, so there is nothing to set up the first time and the first run is as smooth as the rest.
        content.overlay {
            ForEach(0..<parts, id: \.self) { i in
                let a = back + length * CGFloat(i) / CGFloat(parts)
                let b = min(a + length * 1.04 / CGFloat(parts), max(front, back))
                V19Edge(radius: radius).trim(from: a, to: b)
                    // Soft at the tail, full at the front.
                    .stroke(Color(hex: 0xF0486A).opacity(pow(Double(i + 1) / Double(parts), 1.6)),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: i == parts - 1 && length > 0.002 ? .round : .butt))
            }
        }
    }
}

/// The button's outline from beside the arrow, along the bottom, round the left end and back over the top.
struct V19Edge: Shape {
    var radius: CGFloat?
    nonisolated func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: 0.75, dy: 0.75), k = min(radius.map { $0 - 0.75 } ?? .infinity, r.height / 2)
        return Path { p in
            p.move(to: CGPoint(x: r.maxX, y: r.midY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - k))
            p.addArc(center: CGPoint(x: r.maxX - k, y: r.maxY - k), radius: k, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
            p.addLine(to: CGPoint(x: r.minX + k, y: r.maxY))
            p.addArc(center: CGPoint(x: r.minX + k, y: r.maxY - k), radius: k, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
            p.addLine(to: CGPoint(x: r.minX, y: r.minY + k))
            p.addArc(center: CGPoint(x: r.minX + k, y: r.minY + k), radius: k, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
            p.addLine(to: CGPoint(x: r.maxX - k, y: r.minY))
            p.addArc(center: CGPoint(x: r.maxX - k, y: r.minY + k), radius: k, startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false)
            p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        }
    }
}

// MARK: - Over the page: the list button, all rooms, move-in dates

struct V19RoomOverlays: View {
    @Environment(RoomPicks.self) var picks
    @Environment(V19Bar.self) var bar
    @State var listDrag: CGFloat = 0
    @State var datesDrag: CGFloat = 0
    @State var staysDrag: CGFloat = 0
    @State var month: Date?
    @State var monthForward = true

    /// As long as its words need: 20, the words, 8, the arrow, 16.
    var pill: CGFloat { picks.rooms.count > 9 ? 160 : 152 }
    var width: CGFloat { UIScreen.main.bounds.width - 2 * V19.side(picks.ticket) }
    /// 12 above the bar.
    var base: CGFloat { V19Footer.tray + V19.safeBottom + 12 }
    var listHeight: CGFloat { 60 + CGFloat(picks.rooms.count) * 56 }

    var body: some View {
        ZStack(alignment: .bottom) {
            dim(picks.listOpen, pulled: listDrag)
            if picks.many {
                list.padding(.bottom, base + 44 + 12)
                button
                    .padding(.bottom, base)
                    // The cashback strip rises off the bar when the page opens; the button waits above it.
                    .offset(y: bar.stripUp ? -V19Footer.strip : 0)
                    .animation(bar.stripUp ? .timingCurve(0.32, 0.72, 0, 1, duration: 0.36) : V19Cashback.down, value: bar.stripUp)
            }
            dim(picks.datesOpen, pulled: datesDrag)
            dates
            dim(picks.staysOpen, pulled: staysDrag)
            stays
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
        .onChange(of: picks.datesOpen) { _, o in if o { month = nil } }
    }

    func dim(_ on: Bool, pulled: CGFloat) -> some View {
        Color(hex: 0x111827)
            .opacity(on ? 0.48 * (1 - max(0, min(1, pulled / 600))) : 0)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture { picks.closePanels() }
            .allowsHitTesting(on)
            .accessibilityHidden(true)
    }

    /// Down follows the finger, up resists. A long pull or a quick flick closes it.
    func pull(_ amount: Binding<CGFloat>, close: @escaping () -> Void) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { v in amount.wrappedValue = v.translation.height > 0 ? v.translation.height : v.translation.height * 0.15 }
            .onEnded { v in
                let shut = v.translation.height > 90 || v.velocity.height > 500
                withAnimation(RoomMotion.panel) {
                    amount.wrappedValue = 0
                    if shut { close() }
                }
            }
    }

    // MARK: All rooms

    /// "8 room types" shrinks into the round X while the list grows out of it.
    var button: some View {
        let open = picks.listOpen
        return Button { Haptics.tap(); picks.toggleList() } label: {
            ZStack {
                HStack(spacing: 8) {
                    Text("\(picks.rooms.count) room types").font(.sauce(size: 14, weight: .semibold))
                    Pika("chevron-up", 16)
                }
                .fixedSize()
                .padding(.leading, 20).padding(.trailing, 16)
                .opacity(open ? 0 : 1)
                .animation(open ? .easeOut(duration: 0.1) : .easeOut(duration: 0.2).delay(0.18), value: open)
                Pika("close", 20)
                    .rotationEffect(.degrees(open ? 0 : -90))
                    .opacity(open ? 1 : 0)
                    .animation(open ? .easeOut(duration: 0.24).delay(0.12) : .easeOut(duration: 0.1), value: open)
            }
            .foregroundStyle(V19.ink)
            .frame(width: open ? 44 : pill, height: 44)
            .background(Color.white)
            .clipShape(Capsule())
            .overlay {
                V19EdgeLine(plays: !picks.compared && !picks.datesOpen && !picks.staysOpen, cashback: bar.stripUp)
                    .opacity(open ? 0 : 1)
                    .animation(.easeOut(duration: 0.1), value: open)
            }
            .shadow(color: V19.trayShadow.opacity(0.16), radius: 6, y: 2)
            .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(open ? "Close the room list" : "See all \(picks.rooms.count) room types")
    }

    var list: some View {
        let open = picks.listOpen
        return VStack(spacing: 0) {
            Text("\(picks.rooms.count) room types at \(Prototype.property)")
                .font(.sauce(size: 18, weight: .semibold)).foregroundStyle(V19.heading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .frame(height: 44)
            ForEach(picks.rooms) { r in
                Button {
                    Haptics.tap()
                    picks.toggleList()
                    if r.id != picks.open { picks.choose(r.id) }
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(r.name).font(.sauce(size: 16, weight: .medium)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
                            Text("\(r.kind) · \(r.size) sqm").font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14))
                        }
                        Spacer(minLength: 0)
                        Text("From ").font(.sauce(size: 14)).foregroundStyle(V19.grey)
                        + Text("£\(r.from)").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                    }
                    .lineLimit(1)
                }
                .buttonStyle(PanelRowStyle(on: r.id == picks.open))
            }
        }
        .padding(8)
        .opacity(open ? 1 : 0)
        .animation(open ? .easeOut(duration: 0.26).delay(0.1) : .easeOut(duration: 0.12), value: open)
        .frame(width: width, height: listHeight, alignment: .top)
        .background(Color.white)
        .mask(alignment: .bottom) {
            RoundedRectangle(cornerRadius: open ? 24 : 22, style: .continuous)
                .frame(width: open ? width : pill, height: open ? listHeight : 44)
        }
        .offset(y: open ? listDrag : 56)
        // Closed, it sits exactly behind the button, so it can switch off unseen.
        .opacity(open ? 1 : 0)
        .animation(open ? .linear(duration: 0.01) : .linear(duration: 0.01).delay(0.36), value: open)
        .highPriorityGesture(pull($listDrag) { picks.listOpen = false })
        .allowsHitTesting(open)
        .accessibilityHidden(!open)
    }

    // MARK: Move-in dates

    var datesHeight: CGFloat {
        guard let month else { return Self.sheetTop + 56 * 3 + sheetFoot }
        return Self.sheetTop + 68 + 44 * CGFloat(weeks(month)) + sheetFoot
    }

    var dates: some View {
        let open = picks.datesOpen
        return sheet(datesHeight, open: open, drag: $datesDrag, close: { picks.datesOpen = false }) {
            ZStack(alignment: .top) {
                if let month {
                    calendarCard(month).transition(swap)
                } else {
                    dateList.transition(swap)
                }
            }
        }
    }

    var swap: AnyTransition {
        .asymmetric(insertion: .offset(y: 12).combined(with: .opacity).animation(.easeOut(duration: 0.3).delay(0.1)),
                    removal: .opacity.animation(.easeOut(duration: 0.1)))
    }

    /// What both sheets have round their rows: the grab line and the title on top, the home line's room below.
    static let sheetTop: CGFloat = 20 + 44 + 8
    var sheetFoot: CGFloat { max(V19.safeBottom, 16) + 8 }

    /// A sheet that stands on the bottom edge. The white goes on below the screen, so pulling it up shows no gap.
    func sheet<C: View>(_ height: CGFloat, open: Bool, drag: Binding<CGFloat>, close: @escaping () -> Void,
                        @ViewBuilder _ content: () -> C) -> some View {
        content()
            .frame(width: UIScreen.main.bounds.width, height: height, alignment: .top)
            .background { Color.white.padding(.bottom, -120) }
            .overlay(alignment: .top) {
                Capsule().fill(Color(hex: 0xD1D5DB)).frame(width: 36, height: 4).padding(.top, 8).accessibilityHidden(true)
            }
            .mask {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous).padding(.bottom, -120)
            }
            .crossAbove { picks.closePanels() }
            .offset(y: open ? drag.wrappedValue : height + 20 + SheetCross.room)
            .highPriorityGesture(pull(drag, close: close))
            .allowsHitTesting(open)
            .accessibilityHidden(!open)
    }

    func title(_ text: String) -> some View {
        HStack(spacing: 0) {
            Text(text).font(.sauce(size: 18, weight: .semibold)).foregroundStyle(V19.heading)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8)
        .frame(height: 44)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    var dateList: some View {
        let r = picks.current, s = picks.stay
        return VStack(spacing: 0) {
            title("When do you move in?")
            ForEach(r.starts.indices, id: \.self) { i in
                Button { Haptics.tap(); picks.pick(date: r.starts[i], later: i) } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(RoomPicks.text(r.starts[i])).font(.sauce(size: 16, weight: .medium)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
                            Text("Move out \(RoomPicks.text(picks.moveOut(r, from: r.starts[i])))")
                                .font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14))
                        }
                        Spacer(minLength: 0)
                        Text("£\(picks.price(r, later: i))").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                        + Text("/week").font(.sauce(size: 14)).foregroundStyle(V19.grey)
                    }
                    .lineLimit(1)
                }
                .buttonStyle(PanelRowStyle(on: s.moveIn == r.starts[i], side: 8))
            }
            Button {
                Haptics.tap()
                let first = RoomPicks.calendar.dateInterval(of: .month, for: s.moveIn)!.start
                withAnimation(RoomMotion.panel) { month = first }
            } label: {
                HStack {
                    Text("Another date").font(.sauce(size: 16, weight: .medium)).foregroundStyle(V19.ink)
                    Spacer()
                    Pika("calendar", 20).foregroundStyle(V19.ink)
                }
            }
            .buttonStyle(PanelRowStyle(on: false, side: 8))
        }
        .padding(.horizontal, 8)
    }

    // MARK: Stay lengths

    var staysHeight: CGFloat { Self.sheetTop + 56 * CGFloat(RoomPicks.lengths.count) + sheetFoot }

    /// The same sheet as the dates: each length, when it ends, and what it costs.
    var stays: some View {
        let open = picks.staysOpen, r = picks.current
        return sheet(staysHeight, open: open, drag: $staysDrag, close: { picks.staysOpen = false }) { VStack(spacing: 0) {
            title("How long will you stay?")
            ForEach(RoomPicks.lengths.indices, id: \.self) { i in
                Button { Haptics.tap(); picks.pick(length: i) } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("\(RoomPicks.lengths[i]) weeks").font(.sauce(size: 16, weight: .medium)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
                            Text("Move out \(RoomPicks.text(picks.moveOut(r, length: i)))")
                                .font(.sauce(size: 14)).foregroundStyle(V19.grey).frame(height: Sauce.line(14))
                        }
                        Spacer(minLength: 0)
                        Text("£\(picks.price(r, length: i))").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                        + Text("/week").font(.sauce(size: 14)).foregroundStyle(V19.grey)
                    }
                    .lineLimit(1)
                }
                .buttonStyle(PanelRowStyle(on: picks.stay.length == i, side: 8))
            }
        }
        .padding(.horizontal, 8) }
    }

    // MARK: Calendar

    func lead(_ m: Date) -> Int { (RoomPicks.calendar.component(.weekday, from: m) + 5) % 7 }
    func days(_ m: Date) -> Int { RoomPicks.calendar.range(of: .day, in: .month, for: m)!.count }
    func weeks(_ m: Date) -> Int { (lead(m) + days(m) + 6) / 7 }

    func turn(_ by: Int) {
        guard let m = month else { return }
        Haptics.tap()
        monthForward = by > 0
        withAnimation(RoomMotion.panel) { month = RoomPicks.calendar.date(byAdding: .month, value: by, to: m) }
    }

    func calendarCard(_ m: Date) -> some View {
        VStack(spacing: 0) {
            title("Pick your move-in date")
            HStack(spacing: 0) {
                Text(RoomPicks.monthText(m)).font(.sauce(size: 16, weight: .medium)).foregroundStyle(V19.ink)
                    .contentTransition(.opacity)
                Spacer(minLength: 0)
                arrow("chevron-left", "Earlier month") { turn(-1) }
                arrow("chevron-right", "Later month") { turn(1) }
            }
            .padding(.leading, 8)
            .padding(.trailing, -4)
            .frame(height: 36)
            HStack(spacing: 0) {
                ForEach(Array("MTWTFSS".enumerated()), id: \.offset) { _, d in
                    Text(String(d)).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(maxWidth: .infinity)
                }
            }
            .frame(height: 32)
            .padding(.horizontal, 8)
            ZStack(alignment: .top) {
                grid(m).id(m)
                    .transition(.asymmetric(insertion: .offset(x: monthForward ? 48 : -48).combined(with: .opacity),
                                            removal: .offset(x: monthForward ? -48 : 48).combined(with: .opacity)))
            }
            .padding(.horizontal, 8)
        }
        .padding(.horizontal, 8)
    }

    func arrow(_ icon: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Pika(icon, 20).foregroundStyle(V19.ink)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    func grid(_ m: Date) -> some View {
        let first = picks.current.starts[0], chosen = picks.stay.moveIn
        return VStack(spacing: 0) {
            ForEach(0..<weeks(m), id: \.self) { w in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { c in
                        let n = w * 7 + c - lead(m) + 1
                        if n >= 1, n <= days(m) {
                            let d = RoomPicks.calendar.date(byAdding: .day, value: n - 1, to: m)!
                            let on = d == chosen
                            // From the later date on, any day costs what that date costs.
                            Button { Haptics.tap(); picks.pick(date: d, later: d < picks.current.starts[1] ? 0 : 1) } label: {
                                Text("\(n)").font(.sauce(size: 16, weight: on ? .semibold : .regular))
                                    .foregroundStyle(on ? .white : d < first ? V19.muted : V19.ink)
                                    .frame(width: 40, height: 40)
                                    .background { if on { Circle().fill(V19.ink) } }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .disabled(d < first)
                            .accessibilityLabel(RoomPicks.text(d))
                        } else {
                            Color.clear.frame(maxWidth: .infinity).frame(height: 44)
                        }
                    }
                }
            }
        }
    }
}

/// A row in the list or the dates: 56 tall, grey when it's the picked one or under a finger.
struct PanelRowStyle: ButtonStyle {
    let on: Bool
    var side: CGFloat = 16
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, side)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 56)
            .background((on || configuration.isPressed) ? Color(hex: 0xF3F4F6) : .clear,
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
            .accessibilityAddTraits(on ? .isSelected : [])
    }
}
