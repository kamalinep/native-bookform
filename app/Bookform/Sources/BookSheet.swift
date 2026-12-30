import SwiftUI

// MARK: - Steps 1–5 in one District-style sheet over the property page

/// True for views drawn inside the booking sheet, so fields switch to the sheet's look.
private struct InBookSheetKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var inBookSheet: Bool {
        get { self[InBookSheetKey.self] }
        set { self[InBookSheetKey.self] = newValue }
    }
}

/// The v10 look (clean, Airbnb-like): black and greys, Amber's gradient button. Set on the booking flow and Check and pay.
private struct V10LookKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var v10Look: Bool {
        get { self[V10LookKey.self] }
        set { self[V10LookKey.self] = newValue }
    }
}

extension Theme {
    // v10 tokens
    static let v10Ink = Color(hex: 0x222222)
    static let v10Grey = Color(hex: 0x717171)
    static let v10Field = Color(hex: 0xB0B0B0)
    static let v10Tile = Color(hex: 0xDDDDDD)
    static let v10Hair = Color(hex: 0xEBEBEB)
    static let v10Placeholder = Color(hex: 0xA3A3A3)
    static let amberPink = Color(hex: 0xE53863)
    static let amberCTA = LinearGradient(colors: [Color(hex: 0xE53863), Color(hex: 0xFF5771), Color(hex: 0xE53863)],
                                         startPoint: .bottomLeading, endPoint: .topTrailing)
    // Older sheet names, now pointing at v10 values
    static let sheetDivider = Color(hex: 0xEBEBEB)
    static let sheetBorder = Color(hex: 0xB0B0B0)
    static let sheetSelected = Color.white
}

struct BookSheet: View {
    @Environment(Nav.self) var nav
    @Environment(Look.self) var look
    @Environment(Booking.self) var booking
    @State var editingStay = false

    var body: some View {
        ZStack {
            if let step = nav.sheetStep, !look.direction.isSheet {
                page(step: step)
                    .transition(.move(edge: .bottom))
            }
        }
        .onChange(of: nav.sheetStep == nil) { _, closed in
            if !closed, nav.growth == .off { StatusBarHost.current?.lightContent = look.direction.onBlue }
        }
        .sheet(isPresented: $editingStay) { EditStaySheet() }
        .onChange(of: look.direction) { _, d in
            if nav.sheetStep != nil { StatusBarHost.current?.lightContent = d.onBlue }
        }
    }

    /// A full page: top bar, the answers so far, the step on its surface, then the pinned footer.
    /// The surface, top bar and background follow the direction picked; the steps and interactions don't change.
    func page(step: Int) -> some View {
        let d = look.direction
        return VStack(spacing: 0) {
            if d.onBlue {
                GlassNav(back: { nav.back(from: step) },
                         edit: { editingStay = true })
            } else {
                V10TopBar(step: step) { editingStay = true }
            }
            if step > 1 {
                SheetPills(count: step - 1, onBlue: d.onBlue)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            BookStepSurface(direction: d, step: step) {
                ZStack(alignment: .top) {
                    stepView(step)
                        .id(step)
                        .opacity(nav.sheetLoading ? 0 : 1)
                        .transition(.opacity.animation(.easeOut(duration: 0.12)))
                    if nav.sheetLoading {
                        SheetSkeleton(step: step)
                            .padding(.top, 10)
                            .transition(.opacity.animation(.easeOut(duration: 0.22)))
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .clipped()
            }
            .frame(maxHeight: .infinity, alignment: .top)
            SheetFooter(step: step) { nav.continueTick += 1 }
        }
        .background {
            if d.onBlue { BlueprintBackground() } else { Color.white.ignoresSafeArea() }
        }
        .environment(\.inBookSheet, true)
        .environment(\.v10Look, true)
    }

    @ViewBuilder func stepView(_ step: Int) -> some View {
        switch step {
        case 1: StayView(edit: false)
        case 2: PassportView(edit: false)
        case 3: StudiesView(edit: false)
        case 4: EmergencyView(edit: false)
        default: GuarantorView(edit: false)
        }
    }
}

/// Like a booking app's "Room Selection" bar: back, the property and dates centred, Modify on the right (steps 2–5).
struct V10TopBar: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    let step: Int
    let modify: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button {
                Haptics.tap()
                nav.back(from: step)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Theme.v10Ink)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .frame(width: 64, alignment: .leading)

            VStack(spacing: 2) {
                Text(booking.propertyName)
                    .font(.sauce(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.v10Ink)
                if step > 1 {
                    Text("\(booking.moveIn) – \(booking.moveOut)")
                        .font(.sauce(size: 13))
                        .foregroundStyle(Theme.v10Grey)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .transition(.opacity.combined(with: .offset(y: 6)))
                }
            }
            .frame(maxWidth: .infinity)

            ZStack(alignment: .trailing) {
                if step > 1 {
                    Button { Haptics.tap(); modify() } label: {
                        Text("Modify")
                            .font(.sauce(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.amberPink)
                            .frame(height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .transition(.opacity)
                }
            }
            .frame(width: 64, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(Color.white)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.v10Hair).frame(height: 1) }
    }
}

/// Step 1: the stay they picked, in one quiet card, with Edit (today's bookform: room · dates · weeks, Edit).
struct V10StayCard: View {
    @Environment(Booking.self) var booking
    @State var editing = false

    var body: some View {
        Button { Haptics.tap(); editing = true } label: {
            HStack(spacing: 12) {
                Image(booking.roomImage).resizable().scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(booking.room).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.v10Ink).lineLimit(1)
                    Text("\(booking.moveIn) – \(booking.moveOut)")
                        .font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey).lineLimit(1).minimumScaleFactor(0.85)
                    Text("\(booking.weeks) weeks").font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
                }
                Spacer(minLength: 8)
                Text("Edit").font(.sauce(size: 14, weight: .semibold)).underline().foregroundStyle(Theme.v10Ink)
            }
            .padding(12)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.v10Tile, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $editing) { EditStaySheet() }
    }
}

/// Edit opens today's three choices: room type, stay duration, move-in | move-out. Save applies them.
struct EditStaySheet: View {
    @Environment(Booking.self) var booking
    @Environment(\.dismiss) var dismiss
    @State var roomID = ""
    @State var weeks = 51

    struct Tenancy: Hashable { let weeks: Int; let moveIn: String; let moveOut: String }

    var rooms: [RoomType] { RoomType.vega.filter { !$0.soldOut } }
    var room: RoomType { rooms.first { $0.id == roomID } ?? rooms[0] }

    func tenancies(_ r: RoomType) -> [Tenancy] {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"; f.locale = Locale(identifier: "en_GB")
        var out = [Tenancy(weeks: r.weeks, moveIn: r.moveIn, moveOut: r.moveOut)]
        if let start = f.date(from: r.moveIn), let end = Calendar.current.date(byAdding: .day, value: 44 * 7 - 3, to: start) {
            out.append(Tenancy(weeks: 44, moveIn: r.moveIn, moveOut: f.string(from: end)))
        }
        return out
    }
    var tenancy: Tenancy { tenancies(room).first { $0.weeks == weeks } ?? tenancies(room)[0] }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    section("Room type") {
                        ForEach(rooms) { r in
                            choice(selected: r.id == room.id) {
                                withAnimation(.snappy) { roomID = r.id; if !tenancies(r).contains(where: { $0.weeks == weeks }) { weeks = r.weeks } }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(r.images[0]).resizable().scaledToFill().frame(width: 48, height: 48)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(r.name).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                                        Text("£\(r.weekly) / week · from \(r.moveIn)").font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
                                    }
                                }
                            }
                        }
                    }
                    section("Stay duration") {
                        ForEach(tenancies(room), id: \.self) { t in
                            choice(selected: t.weeks == tenancy.weeks) {
                                withAnimation(.snappy) { weeks = t.weeks }
                            } label: {
                                Text("\(t.weeks) weeks").font(.sauce(size: 15)).foregroundStyle(Theme.v10Ink)
                            }
                        }
                    }
                    section("Move-in | Move-out") {
                        choice(selected: true) {} label: {
                            Text("\(tenancy.moveIn) – \(tenancy.moveOut)").font(.sauce(size: 15)).foregroundStyle(Theme.v10Ink)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Save") {
                    Haptics.tap()
                    booking.room = room.name
                    booking.roomImage = room.images[0]
                    booking.weekly = "£\(room.weekly)"
                    booking.weeks = tenancy.weeks
                    booking.moveIn = tenancy.moveIn
                    booking.moveOut = tenancy.moveOut
                    dismiss()
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .background(Color.white.overlay(alignment: .top) { Rectangle().fill(Theme.v10Hair).frame(height: 1) })
            }
            .navigationTitle("Your stay")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Text("Close").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                            .padding(.horizontal, 12).frame(height: 30)
                            .background(Color(hex: 0xF2F2F2), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .environment(\.v10Look, true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear {
            roomID = rooms.first { $0.name == booking.room }?.id ?? rooms[0].id
            weeks = booking.weeks
        }
    }

    func section<C: View>(_ title: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.v10Ink)
            VStack(spacing: 10) { c() }
        }
    }

    func choice<L: View>(selected: Bool, action: @escaping () -> Void, @ViewBuilder label: () -> L) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                label()
                Spacer(minLength: 8)
                V10Radio(on: selected)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minHeight: 52)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(selected ? Theme.v10Ink : Theme.v10Tile, lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct GlassCircleLabel: View {
    let icon: String
    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .background(Color.white.opacity(0.16), in: Circle())
            .overlay(Circle().strokeBorder(Color.white.opacity(0.32), lineWidth: 1))
    }
}

struct GlassCircle: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button { Haptics.tap(); action() } label: { GlassCircleLabel(icon: icon) }
            .buttonStyle(PressStyle())
    }
}

struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path(); p.move(to: CGPoint(x: 0, y: rect.midY)); p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY)); return p
    }
}

/// Shown for a moment while the sheet resizes to the next step, like District.
struct SheetSkeleton: View {
    let step: Int
    @State var phase: CGFloat = 0

    var rows: Int { [1: 5, 2: 6, 3: 4, 4: 5, 5: 3][step] ?? 4 }

    @ViewBuilder var shapes: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 7, style: .continuous).frame(width: 220, height: 26)
            RoundedRectangle(cornerRadius: 6, style: .continuous).frame(width: 270, height: 12)
                .padding(.bottom, 8)
            ForEach(0..<rows, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 12, style: .continuous).frame(height: 56)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        shapes
            .foregroundStyle(Color(hex: 0xF1F1F1))
            .overlay {
                GeometryReader { g in
                    LinearGradient(colors: [.clear, .white.opacity(0.75), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: g.size.width * 0.5)
                        .offset(x: -g.size.width * 0.5 + phase * g.size.width * 1.5)
                }
                .mask(shapes)
            }
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .onAppear {
                withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) { phase = 1 }
            }
            .allowsHitTesting(false)
    }
}

/// Pinned footer: progress along the top edge on steps 2–5, the amount due today, then Amber's button.
struct SheetFooter: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(Look.self) var look
    let step: Int
    let action: () -> Void

    /// On the pinned direction the footer is a white tray with rounded top over the blue.
    var tray: Bool { look.direction == .pinned }

    var body: some View {
        VStack(spacing: 0) {
            // One continuous hairline that fills as they go. It is also the footer's top edge, so it never shouts.
            SmoothProgress(fraction: CGFloat(step - 1) / 5)
                .padding(.horizontal, tray ? 24 : 0)
                .padding(.top, tray ? 14 : 0)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(booking.dueToday)
                        .font(.sauce(size: 18, weight: .semibold)).monospacedDigit()
                        .foregroundStyle(Theme.v10Ink)
                    Text("due today").font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
                }
                Spacer(minLength: 0)
                Button { Haptics.tap(); action() } label: {
                    HStack(spacing: 8) {
                        Text(nav.editingFromReview ? "Save" : "Continue").font(.sauce(size: 16, weight: .semibold))
                        Image(systemName: nav.editingFromReview ? "checkmark" : "arrow.right").font(.system(size: 14, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(minWidth: 176).frame(height: 52)
                    .padding(.horizontal, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.amberCTA)
                            // a soft top highlight and a pink glow make it feel pressable, not flat
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0)],
                                                             startPoint: .top, endPoint: .bottom), lineWidth: 1))
                            .shadow(color: Color(hex: 0xE53863).opacity(0.32), radius: 12, y: 6)
                    }
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, 6)
        }
        .background {
            if tray {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: LeadTheme.navy.opacity(0.18), radius: 16, y: -2)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                Color.white.ignoresSafeArea(edges: .bottom)
            }
        }
    }
}

/// Your answers so far, in a frosted strip under the top bar. The newest has a black outline, like a selected option.
struct SheetPills: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    let count: Int
    var onBlue = false
    @State var rowW: CGFloat = 390
    @State var contentW: CGFloat = 0

    struct Pill: Identifiable {
        let id: Int
        let text: String
        let empty: Bool
    }

    var pills: [Pill] {
        let b = booking
        let home = [b.city, b.residence].filter { !$0.isEmpty }.joined(separator: ", ")
        let em = b.emName.isEmpty ? "" : (b.relation.isEmpty ? b.emName : "\(b.emName) (\(b.relation))")
        let all: [(String, String)] = [(b.fullName, "You"), (home, "Home"), (b.university, "Studies"), (em, "Emergency")]
        return all.prefix(count).enumerated().map { i, p in
            let v = p.0.count > 26 ? String(p.0.prefix(25)) + "…" : p.0
            return Pill(id: i, text: v.isEmpty ? p.1 : v, empty: v.isEmpty)
        }
    }

    var overflow: Bool { contentW > rowW + 1 }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(pills) { pill in
                    chip(pill, newest: pill.id == pills.count - 1)
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.55, anchor: .bottom).combined(with: .opacity).combined(with: .offset(y: 10)),
                            removal: .opacity.combined(with: .scale(scale: 0.8))))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { contentW = $0 }
            .frame(minWidth: rowW, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .defaultScrollAnchor(.trailing, for: .initialOffset)
        .defaultScrollAnchor(.trailing, for: .sizeChanges)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { rowW = $0 }
        .frame(height: 56)
        .mask {
            HStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                    .frame(width: overflow ? 48 : 0)
                Color.black
            }
        }
        .background {
            // Frosted glass strip (on the blue directions the chips sit straight on the paper)
            if !onBlue {
                ZStack {
                    Rectangle().fill(.ultraThinMaterial)
                    LinearGradient(colors: [Color(red: 0.98, green: 0.98, blue: 0.99).opacity(0.92),
                                            Color(red: 0.96, green: 0.965, blue: 0.975).opacity(0.78)],
                                   startPoint: .top, endPoint: .bottom)
                }
            }
        }
        .overlay(alignment: .bottom) { if !onBlue { Rectangle().fill(Color(hex: 0xE6E8EC)).frame(height: 1) } }
    }

    func chip(_ pill: Pill, newest: Bool) -> some View {
        let text: Color = onBlue ? (newest ? Theme.v10Ink : .white) : (pill.empty ? Theme.v10Grey : Theme.v10Ink)
        let fill: Color = onBlue ? (newest ? .white : Color.white.opacity(0.14)) : Color.white.opacity(newest ? 1 : 0.88)
        let border: Color = onBlue ? (newest ? .clear : Color.white.opacity(0.28)) : (newest ? Theme.v10Ink : Color(hex: 0xD3D7DE))
        return Button { nav.goSheet(pill.id + 1) } label: {
            HStack(spacing: 6) {
                Text(pill.text)
                    .font(.sauce(size: 14, weight: newest ? .semibold : .medium))
                    .foregroundStyle(text.opacity(pill.empty && onBlue ? 0.7 : 1))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(onBlue ? text.opacity(0.8) : (newest ? Theme.v10Ink : Theme.v10Grey))
            }
            .padding(.leading, 14)
            .padding(.trailing, 12)
            .frame(height: 36)
            .background(fill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(border, lineWidth: newest && !onBlue ? 1.5 : 1))
            .shadow(color: Color(red: 0.06, green: 0.08, blue: 0.15).opacity(onBlue ? 0.12 : 0.06), radius: 1.5, y: 1)
        }
        .buttonStyle(PressStyle())
    }
}

/// Segments that fill left to right as you move on, like Airbnb's step bar.
/// One thin continuous line, no segments. It glides to the new length on every step.
struct SmoothProgress: View {
    let fraction: CGFloat
    @State var shown: CGFloat = 0

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Rectangle().fill(Theme.v10Hair)
                Capsule().fill(Theme.amberCTA)
                    .frame(width: g.size.width * shown)
            }
        }
        .frame(height: 2)
        .onAppear {
            // Arriving from the lead form, it starts empty and fills to where they are.
            withAnimation(.smooth(duration: 1.1).delay(0.3)) { shown = fraction }
        }
        .onChange(of: fraction) { _, f in
            withAnimation(.smooth(duration: 0.9)) { shown = f }
        }
    }
}

/// Black radio, as in the v10 tiles.
struct V10Radio: View {
    let on: Bool
    var body: some View {
        Circle()
            .strokeBorder(on ? Theme.v10Ink : Theme.v10Field, lineWidth: on ? 7 : 1.5)
            .frame(width: 22, height: 22)
            .animation(.snappy(duration: 0.18), value: on)
    }
}
