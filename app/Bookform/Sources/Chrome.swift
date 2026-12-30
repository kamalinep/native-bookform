import SwiftUI

// MARK: - Big property photo (enquire, step 1, property page)

struct HeroImage: View {
    @Environment(Booking.self) var booking
    var height: CGFloat
    var pull: CGFloat
    var textBottom: CGFloat = 50

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Size from a clear box so the wide photo can't push the layout past the screen edge.
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: height + pull)
                .overlay { Image("RoomPhoto").resizable().scaledToFill() }
                .clipped()
                .overlay {
                    LinearGradient(stops: [
                        .init(color: .black.opacity(0.4), location: 0),
                        .init(color: .clear, location: 0.24),
                        .init(color: Theme.night.opacity(0.12), location: 0.5),
                        .init(color: Theme.night.opacity(0.88), location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    VerifiedTick(size: 14)
                    Text("Verified by Amber").font(.sauce(size: 12, weight: .semibold))
                }
                Text(booking.propertyName).font(.sauce(size: 30, weight: .bold)).tracking(-0.9)
                HStack {
                    HStack(spacing: 5) {
                        Image(systemName: "mappin.and.ellipse").font(.system(size: 13))
                        Text(booking.propertyAddress).font(.sauce(size: 14))
                    }
                    .opacity(0.88)
                    Spacer()
                    HStack(spacing: 4) {
                        Capsule().fill(.white).frame(width: 16, height: 6)
                        ForEach(0..<4, id: \.self) { _ in Circle().fill(.white.opacity(0.45)).frame(width: 6, height: 6) }
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.bottom, textBottom)
        }
        .frame(height: height, alignment: .bottom)
    }
}

enum HeroLeading { case none, back, close }

/// A screen with the big photo on top that shrinks into the pinned property bar as you scroll.
struct HeroScrollScreen<Content: View, Footer: View>: View {
    let leading: HeroLeading
    let heroHeight: CGFloat
    let textBottom: CGFloat
    let content: (ScrollViewProxy) -> Content
    let footer: (ScrollViewProxy) -> Footer
    @Environment(\.dismiss) var dismiss
    @State var offset: CGFloat = 0
    @State var liked = false

    init(leading: HeroLeading, heroHeight: CGFloat = 300, textBottom: CGFloat = 50,
         @ViewBuilder content: @escaping (ScrollViewProxy) -> Content,
         @ViewBuilder footer: @escaping (ScrollViewProxy) -> Footer) {
        self.leading = leading
        self.heroHeight = heroHeight
        self.textBottom = textBottom
        self.content = content
        self.footer = footer
    }

    var body: some View {
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            ScrollViewReader { proxy in
                ZStack(alignment: .top) {
                    ScrollView {
                        VStack(spacing: 0) {
                            HeroImage(height: heroHeight + top, pull: max(0, -offset), textBottom: textBottom)
                            content(proxy)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.white, in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous))
                                .padding(.top, -28)
                        }
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onScrollGeometryChange(for: CGFloat.self) { g in
                        g.contentOffset.y + g.contentInsets.top
                    } action: { _, value in
                        offset = value
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) { footer(proxy) }
                    .ignoresSafeArea(edges: .top)

                    chrome(collapsed: offset > heroHeight - 70)
                }
            }
        }
        .background(Color.white)
        .toolbar(.hidden, for: .navigationBar)
    }

    func chrome(collapsed: Bool) -> some View {
        ZStack(alignment: .top) {
            if collapsed {
                PropertyBar(leadingIcon: leading == .close ? "xmark" : "arrow.left", showLeading: leading != .none, cap: false)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            } else {
                HStack(spacing: 10) {
                    switch leading {
                    case .none: EmptyView()
                    case .back: GlassButton(icon: "arrow.left") { dismiss() }
                    case .close: GlassButton(icon: "xmark") { dismiss() }
                    }
                    Spacer()
                    ShareLink(item: "Have a look at \(Prototype.property), London on Amber") { GlassIcon(icon: "square.and.arrow.up") }
                    GlassButton(icon: liked ? "heart.fill" : "heart", tint: liked ? Theme.brand : .white) {
                        withAnimation(.spring(duration: 0.3)) { liked.toggle() }
                    }
                    .symbolEffect(.bounce, value: liked)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: collapsed)
    }
}

// MARK: - Pinned property bar (steps 2–6)

struct PropertyBar: View {
    @Environment(\.dismiss) var dismiss
    @Environment(Booking.self) var booking
    var leadingIcon = "arrow.left"
    var showLeading = true
    var cap = true
    /// How many answers sit as pills under the property: one per finished step (steps 2–5 only).
    var answers = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                if showLeading {
                    Button { dismiss() } label: {
                        Image(systemName: leadingIcon)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .contentShape(Rectangle())
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(booking.propertyName).font(.sauce(size: 17, weight: .bold))
                    Text("\(booking.room) · \(booking.moveIn) – \(booking.moveOut)")
                        .font(.sauce(size: 12))
                        .opacity(0.8)
                        .lineLimit(1)
                }
                .foregroundStyle(.white)
                Spacer(minLength: 8)
                Image("RoomPhoto")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(.white.opacity(0.7), lineWidth: 1.5))
            }
            .padding(.leading, showLeading ? 8 : 16)
            .padding(.trailing, 16)
            .padding(.top, 2)
            .padding(.bottom, answers > 0 ? 8 : 12)
            if answers > 0 {
                AnswerPills(count: answers).padding(.bottom, 12)
            }
            if cap {
                UnevenRoundedRectangle(topLeadingRadius: 22, topTrailingRadius: 22, style: .continuous)
                    .fill(Color.white)
                    .frame(height: 22)
            }
        }
        .background(alignment: .top) {
            Theme.night
                .overlay { Image("RoomPhoto").resizable().scaledToFill().blur(radius: 18) }
                .overlay { Theme.night.opacity(0.7) }
                .clipped()
                .ignoresSafeArea(edges: .top)
        }
    }
}

/// Steps 2–6: pinned property bar, a scrolling form, sticky price footer.
struct StepScreen<Content: View>: View {
    let title: String
    let subtitle: String
    let cta: String
    let ctaIcon: String?
    let ctaLeadingIcon: String?
    let hint: String?
    let progress: Int?
    let plainTop: Bool
    let onContinue: (ScrollViewProxy) -> Void
    let content: (ScrollViewProxy) -> Content

    init(title: String, subtitle: String, cta: String = "Continue", ctaIcon: String? = "arrow.right",
         ctaLeadingIcon: String? = nil, hint: String? = nil, progress: Int? = nil, plainTop: Bool = false,
         onContinue: @escaping (ScrollViewProxy) -> Void,
         @ViewBuilder content: @escaping (ScrollViewProxy) -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.cta = cta
        self.ctaIcon = ctaIcon
        self.ctaLeadingIcon = ctaLeadingIcon
        self.hint = hint
        self.progress = progress
        self.plainTop = plainTop
        self.onContinue = onContinue
        self.content = content
    }

    @Environment(\.inBookSheet) var inSheet
    @Environment(\.v10Look) var v10
    @Environment(\.v19Look) var v19
    @Environment(\.v19OnePage) var grouped
    @Environment(\.v19Section) var section
    @Environment(\.v19Final) var final
    @Environment(\.v19Folding) var folding
    @Environment(\.v19Editing) var editing
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.stepInset) var inset
    @Environment(Nav.self) var nav
    @Environment(Look.self) var look

    var body: some View {
        if editing { editBody } else if folding { foldBody } else if section { sectionBody } else if inSheet { sheetBody } else { pageBody }
    }

    /// Heading and fields sit 24 apart in the newest version: a filled field has its name on the border, which takes 7 of the
    /// gap above it. Payment has cards, not fields, so it stays at 16.
    var blockGap: CGFloat { final ? (progress == 6 ? 16 : V19.fieldGap) : (grouped && !plainTop ? 20 : 16) }

    /// One section of the one-page bookform: no scroll or footer of its own; the page scrolls them all.
    var sectionBody: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: blockGap) {
                StepTitle(title: title, subtitle: V19.subtitle(for: title) ?? subtitle)
                content(proxy)
            }
            .padding(.horizontal, inset)
            .padding(.top, progress == 1 ? 16 : 28)   // the first one sits right under the step bar
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// One section of the page that folds: the page scrolls, holds the outline and has the margins.
    var foldBody: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: blockGap) { content(proxy) }
                // The outline glides inside its own section, under the heading.
                .modifier(V19RingLayer())
                .padding(.top, FoldHeading.height + 8)
                .padding(.bottom, FoldHeading.under)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { FoldHeading(title: title, step: progress.map { $0 + 1 } ?? 0) }
            .onChange(of: nav.continueTick) { _, _ in
                if nav.sheetStep == (progress ?? -9) + 1 { onContinue(proxy) }
            }
        }
    }

    /// A finished part, opened to change something: the sheet scrolls, and holds the heading and Save.
    var editBody: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: blockGap) { content(proxy) }
                .modifier(V19RingLayer())
                .padding(.horizontal, inset)
                .padding(.top, 12)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .onChange(of: nav.continueTick) { _, _ in onContinue(proxy) }
        }
    }

    /// Inside the booking sheet: only the step's own content scrolls; the sheet draws the header and footer.
    var sheetBody: some View {
        let step = (progress ?? 0) + 1
        // Payment has no step row above it, so its heading sits closer: 12 above and 16 below, like Check your details.
        let paying = progress == 6
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: v19 ? blockGap : 28) {
                    StepTitle(title: title, subtitle: v19 ? (V19.subtitle(for: title) ?? subtitle) : subtitle).id("top")
                    content(proxy)
                }
                .modifier(V19RingLayer(on: grouped))
                .padding(.horizontal, inset)
                .padding(.top, v19 ? (final ? (paying ? 12 : 24) : (grouped ? 16 : 12)) : 22)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: nav.continueTick) { _, _ in
                if nav.sheetStep == step { onContinue(proxy) }
            }
            .onChange(of: guide?.wrongAt) { _, t in
                guard let t, nav.sheetStep == step else { return }
                DispatchQueue.main.async { withAnimation(.smooth(duration: 0.45)) { proxy.scrollTo(LiveRules.onTop.contains(t.key) ? "top" : t.key, anchor: FormGuide.wrongAnchor) } }
            }
            .onChange(of: guide?.target) { _, t in
                guard let t, nav.sheetStep == step else { return }
                DispatchQueue.main.async {
                    withAnimation(.smooth(duration: 0.45)) {
                        guide?.noted = t.key
                        proxy.scrollTo(t.key, anchor: UnitPoint(x: 0.5, y: 0.06))
                    }
                }
            }
        }
    }

    var pageBody: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: v10 ? 28 : 24) {
                    StepTitle(title: title, subtitle: subtitle).id("top")
                    content(proxy)
                }
                .padding(.horizontal, v10 ? 24 : 16)
                .padding(.top, v10 ? (blueSheet ? 24 : 12) : 4)
                .padding(.bottom, 28)
                .background(alignment: .top) {
                    if blueSheet {
                        UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                            .fill(Color.white)
                            .padding(.bottom, -1200)
                    }
                }
                .padding(.top, blueSheet ? 8 : 0)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .top, spacing: 0) {
                if plainTop { PlainTopBar(onBlue: blueSheet) } else { PropertyBar(answers: progress ?? 0) }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PayFooter(cta: cta, icon: ctaIcon, leadingIcon: ctaLeadingIcon, hint: hint, progress: progress) { onContinue(proxy) }
            }
        }
        .background { if blueSheet { BlueprintBackground() } else { Color.white.ignoresSafeArea() } }
        .toolbar(.hidden, for: .navigationBar)
    }

    var blueSheet: Bool { plainTop && v10 && look.direction.onBlue }
}

// MARK: - Sticky footer with the amount due today

struct PayFooter: View {
    @Environment(Booking.self) var booking
    let cta: String
    let icon: String?
    let leadingIcon: String?
    let hint: String?
    let progress: Int?
    let action: () -> Void
    @State var showDetails = false

    init(cta: String = "Continue", icon: String? = "arrow.right", leadingIcon: String? = nil, hint: String? = nil, progress: Int? = nil, action: @escaping () -> Void) {
        self.cta = cta
        self.icon = icon
        self.leadingIcon = leadingIcon
        self.hint = hint
        self.progress = progress
        self.action = action
    }

    @Environment(\.v10Look) var v10

    var body: some View {
        if v10 { v10Body } else { classicBody }
    }

    /// v10: the amount line, one full-width Amber button, then the hint under it.
    var v10Body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 5) {
                Text(booking.dueToday).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                Text("due today").font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
            }
            PrimaryButton(title: cta, icon: icon, leadingIcon: leadingIcon) {
                Haptics.tap()
                action()
            }
            if let hint {
                HStack(spacing: 5) {
                    Image(systemName: "lock.fill").font(.system(size: 10))
                    Text(hint).font(.sauce(size: 12))
                }
                .foregroundStyle(Theme.v10Grey)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 6)
        .background(Color.white.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Theme.v10Hair).frame(height: 1) }
    }

    var classicBody: some View {
        VStack(spacing: 10) {
            if let hint {
                HStack(spacing: 6) {
                    Image(systemName: "lock.fill").font(.system(size: 11))
                    Text(hint).font(.sauce(size: 13))
                }
                .foregroundStyle(Theme.ink3)
            }
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(booking.dueToday).font(.sauce(size: 20, weight: .bold)).tracking(-0.5).foregroundStyle(Theme.ink)
                    HStack(spacing: 4) {
                        Text("Due today ·").foregroundStyle(Theme.ink3)
                        Button("View details") { showDetails = true }
                            .foregroundStyle(Theme.ink2)
                            .fontWeight(.medium)
                            .underline()
                    }
                    .font(.sauce(size: 13))
                    .lineLimit(1)
                }
                .fixedSize()
                Spacer(minLength: 8)
                // A longer label (Pay £1,036.27) takes the rest of the row instead of squeezing the amount.
                PrimaryButton(title: cta, icon: icon, leadingIcon: leadingIcon) {
                    Haptics.tap()
                    action()
                }
                .frame(maxWidth: cta.count > 10 ? .infinity : 164)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 6)
        .background(Color.white.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            // On the steps, the progress bar is the footer's top line, edge to edge, like the divider it replaces.
            if let progress { StepProgress(step: progress) } else { Rectangle().fill(Theme.line).frame(height: 1) }
        }
        .sheet(isPresented: $showDetails) { PriceSheet() }
    }
}

struct PriceSheet: View {
    @Environment(Booking.self) var booking
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("What you pay").font(.sauce(size: 20, weight: .bold)).foregroundStyle(Theme.ink)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Theme.ink2)
                        .frame(width: 30, height: 30).background(Theme.soft, in: Circle())
                }
            }
            VStack(spacing: 0) {
                row("Due today", booking.dueToday, note: "Paid now to confirm your room", bold: true)
                Rectangle().fill(Theme.line).frame(height: 1).padding(.horizontal, 16)
                row("Rent", "\(booking.weekly) / week", note: "\(booking.weeks) weeks, paid to \(Prototype.property) as your contract sets out", bold: false)
            }
            .background(Theme.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            Text("Prototype: the line-by-line breakdown comes from pricing.")
                .font(.sauce(size: 12))
                .foregroundStyle(Theme.ink4)
            Spacer(minLength: 0)
        }
        .padding(20)
        .presentationDetents([.height(340)])
        // Solid, so the pink button behind never shows through.
        .presentationBackground(Color.white)
        .presentationDragIndicator(.visible)
    }

    func row(_ title: String, _ value: String, note: String, bold: Bool) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.ink)
                Text(note).font(.sauce(size: 13)).foregroundStyle(Theme.ink3)
            }
            Spacer(minLength: 12)
            Text(value).font(.sauce(size: 16, weight: bold ? .bold : .medium)).foregroundStyle(Theme.ink)
        }
        .padding(16)
    }
}


/// Four-part progress bar along the top edge of the footer on steps 2–5 (not on step 1, Check and pay or payment).
struct StepProgress: View {
    let step: Int
    var total = 4
    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...total, id: \.self) { i in
                Rectangle().fill(i <= step ? Theme.brand : Color(hex: 0xE2E8F0)).frame(height: 4)
            }
        }
        .animation(.snappy(duration: 0.25), value: step)
        .accessibilityElement()
        .accessibilityLabel("Step \(step) of \(total)")
    }
}

// MARK: - Answer pills (District-style: each finished step leaves its answer up top)

struct AnswerPills: View {
    let count: Int
    @Environment(Booking.self) var booking
    @Environment(Nav.self) var nav
    @State var revealed = true
    @State var scrolled = false

    struct Pill: Identifiable {
        let id: Int
        let text: String
        let filled: Bool
        let route: Route
    }

    /// The same answers the Check and pay rows show (You, Home, Studies, Emergency).
    var pills: [Pill] {
        let home = [booking.city, booking.residence].filter { !$0.isEmpty }.joined(separator: ", ")
        let emergency = booking.emName.isEmpty ? "" : (booking.relation.isEmpty ? booking.emName : "\(booking.emName) (\(booking.relation))")
        let all: [(String, String, Route)] = [
            (booking.fullName, "You", .stay(edit: true)),
            (home, "Home", .passport(edit: true)),
            (booking.university, "Studies", .studies(edit: true)),
            (emergency, "Emergency", .emergency(edit: true)),
        ]
        return all.prefix(count).enumerated().map { i, item in
            let value = item.0.trimmingCharacters(in: .whitespaces)
            let text = value.isEmpty ? item.1 : (value.count > 26 ? String(value.prefix(25)) + "…" : value)
            return Pill(id: i, text: text, filled: !value.isEmpty, route: item.2)
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(pills) { pill in
                        let isNew = pill.id == count - 1 && !revealed
                        pillView(pill)
                            .id(pill.id)
                            .scaleEffect(isNew ? 0.55 : 1, anchor: .bottom)
                            .offset(y: isNew ? 18 : 0)
                            .opacity(isNew ? 0 : 1)
                            .blur(radius: isNew ? 4 : 0)
                    }
                    // End marker, so scrolling to the newest answer keeps the same 16 pt edge as the left side.
                    Color.clear.frame(width: 10, height: 1).id("end")
                }
                .padding(.leading, 16)
            }
            .defaultScrollAnchor(.trailing, for: .initialOffset)
            .defaultScrollAnchor(.trailing, for: .sizeChanges)
            .defaultScrollAnchor(.leading, for: .alignment)
            .onScrollGeometryChange(for: Bool.self) { g in g.contentOffset.x + g.contentInsets.leading > 1 } action: { _, value in
                withAnimation(.easeOut(duration: 0.15)) { scrolled = value }
            }
            // Older answers fade off the left edge once the row is longer than the screen.
            .mask {
                HStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                        .frame(width: scrolled ? 36 : 0)
                    Color.black
                }
            }
            .frame(height: 28)
            .onAppear {
                // A new answer pops up into the bar just after the screen slides in; on the way back it's already there.
                guard count > booking.pillsShown else { return }
                booking.pillsShown = count
                revealed = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.34) {
                    withAnimation(.spring(response: 0.46, dampingFraction: 0.66)) { revealed = true }
                    withAnimation(.smooth(duration: 0.35)) { proxy.scrollTo("end", anchor: .trailing) }
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                }
            }
        }
    }

    func pillView(_ pill: Pill) -> some View {
        Button {
            Haptics.tap()
            nav.push(pill.route)
        } label: {
            HStack(spacing: 5) {
                Text(pill.text).font(.sauce(size: 12, weight: .medium)).lineLimit(1).fixedSize()
                Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold)).opacity(0.75)
            }
            .foregroundStyle(.white.opacity(pill.filled ? 1 : 0.7))
            .padding(.leading, 11)
            .padding(.trailing, 9)
            .frame(height: 28)
            .background(.white.opacity(0.14), in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(pill.text). Change")
    }
}

/// A plain white top: just a back button, no property header.
struct PlainTopBar: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.v10Look) var v10
    var onBlue = false
    var body: some View {
        HStack {
            Button { Haptics.tap(); dismiss() } label: {
                if v10 {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(onBlue ? Color.white : Theme.v10Ink)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                } else {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 44, height: 44)
                        .background(Color(hex: 0xF2F3F5), in: Circle())
                }
            }
            .buttonStyle(PressStyle())
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .background(onBlue ? Color.clear : Color.white)
    }
}
