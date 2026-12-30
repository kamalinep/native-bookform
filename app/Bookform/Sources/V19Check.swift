import SwiftUI

// MARK: - Check your details, at a glance (Figma "7 · Check your details")
//
// The room on a ticket, their details, the people they named, Amber Guarantee and the small print, on one page that scrolls.
// How the price adds up is the last thing on it. What they pay and their offers stay on the bar.
// Tapping a detail opens the page it was filled in on; Save there brings them back here.
// The offers and the policy rise over this page. Payment is the page after it (V19Pay.swift).

/// What can rise over Check your details. The offers rise over Payment too.
enum CheckSheet { case offers, policy, price }

struct V19Glance: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(V19Bar.self) var bar
    @State private var scrolled = false
    @State private var place = ScrollPosition(edge: .top)
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    private struct Row: Identifiable {
        /// The step it was filled in on. 0 is their own details.
        let step: Int
        let id: String
        let icon: String
        let value: String
        let edit: () -> Void
    }

    /// One row for each page they filled in.
    private var rows: [Row] {
        let b = booking
        return [
            Row(step: 0, id: b.email.isEmpty ? "Your personal details" : b.email, icon: "Check-User", value: b.fullName.trimmingCharacters(in: .whitespaces)) { nav.enquirySheet = true },
            Row(step: 2, id: "Home address", icon: "Check-Home", value: [b.city, b.residence].filter { !$0.isEmpty }.joined(separator: ", ")) { nav.change(2) },
            Row(step: 3, id: "Studies", icon: "Check-School", value: b.university) { nav.change(3) },
            Row(step: 4, id: "Emergency contact", icon: "Check-Emergency",
                value: b.relation.isEmpty || b.emName.isEmpty ? b.emName : "\(b.emName) (\(b.relation))") { nav.change(4) },
            Row(step: 5, id: "Guarantor", icon: "Check-Guarantor", value: b.guarantorName) { nav.change(5) },
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                V19RoomTicket()
                // Theirs first, then the two people they named, each in a card of its own.
                details(rows.prefix(3))
                details(rows.suffix(2))
                V19Guarantee()
                V19GoodToKnow()
                V19PriceBreakdown()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .scrollPosition($place)
        // "Price breakdown" on the bar: the page glides down to it. A finger on the page takes over at any point.
        .onChange(of: bar.priceTick) {
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.8)) { place.scrollTo(edge: .bottom) }
        }
        .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y > 4 } action: { _, on in scrolled = on }
        .overlay(alignment: .top) {
            Rectangle().fill(Color(hex: 0xE9EBEE)).frame(height: 1)
                .opacity(scrolled ? 1 : 0)
                .animation(.easeOut(duration: 0.2), value: scrolled)
        }
        // The door's pictures load while they read, so nothing is left to load when they pay.
        .onAppear { DoorArt.prepareTag() }
    }

    // MARK: Their details

    private func details(_ rows: ArraySlice<Row>) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.icon) { i, row in
                Button { Haptics.tap(); row.edit() } label: {
                    HStack(spacing: 12) {
                        Image(row.icon).frame(width: 24, height: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.value.isEmpty ? "Not added yet" : row.value)
                                .font(.sauce(size: 14, weight: .semibold)).foregroundStyle(row.value.isEmpty ? V19.muted : V19.ink)
                                .modifier(FreshWords(step: row.step, words: row.value))
                                .frame(height: Sauce.line(14))
                            Text(row.id).font(.sauce(size: 12)).foregroundStyle(V19.grey)
                                .modifier(FreshWords(step: row.step, words: row.id))
                                .frame(height: Sauce.line(12))
                        }
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        RowPen(step: row.step)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(QuietPress())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.id): \(row.value.isEmpty ? "not added yet" : row.value)")
                .accessibilityHint("Opens it to change")
                .accessibilityAddTraits(.isButton)
                .overlay(alignment: .top) { if i > 0 { V19CardLine() } }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .modifier(CheckCard())
    }
}

// MARK: - The room on a ticket

/// The room above the tear line, the stay below it, on one ticket.
struct V19RoomTicket: View {
    static let card: CGFloat = 159
    /// The card, and the 16 below it that Change hangs into.
    static let height: CGFloat = card + 16
    static let photo: CGFloat = 60
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    /// Without its photo and outline, for when those two are still on their way.
    var bare = false

    var body: some View {
        VStack(spacing: 32) {
            HStack(spacing: 12) {
                Image(booking.roomImage).resizable().scaledToFill()
                    .frame(width: Self.photo, height: Self.photo)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .opacity(bare ? 0 : 1)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    // The property leads, as in My bookings. A long name takes a second line and is never cut off.
                    ViewThatFits(in: .horizontal) {
                        Text(Prototype.property).frame(height: 20)
                        Text(Prototype.property).lineLimit(2).lineSpacing(1).fixedSize(horizontal: false, vertical: true).frame(height: 40)
                    }
                    .font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.heading)
                    HStack(spacing: 10) {
                        Text("\(booking.room) · \(booking.weekly)/week").font(.sauce(size: 12))
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill").font(.system(size: 9.5))
                            Text("5.0").font(.sauce(size: 12, weight: .medium))
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Rated 5.0 out of 5")
                    }
                    .foregroundStyle(V19.ink).frame(height: Sauce.line(12))
                }
                .lineLimit(1).minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: Self.photo)
            HStack(alignment: .top, spacing: 8) {
                day(booking.moveIn, "Move in", .leading)
                HStack(spacing: 8) {
                    Capsule().fill(V19.border).frame(height: 1)
                    Text("\(booking.weeks) weeks").font(.sauce(size: 12)).foregroundStyle(V19.grey).fixedSize()
                    Capsule().fill(V19.border).frame(height: 1)
                }
                .frame(height: 20)
                day(booking.moveOut, "Move out", .trailing)
            }
            .frame(height: 33)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .frame(height: Self.card, alignment: .top)
        .background(alignment: .top) {
            // The tear line and its two holes sit 93 down.
            V19Ticket(inset: 0.5, below: 66).stroke(V19.border, lineWidth: 1).opacity(bare ? 0 : 1)
                .overlay(alignment: .top) {
                    // Where the ticket tears: dashed, like the ticket after paying.
                    StayDash().stroke(V19.border, style: StrokeStyle(lineWidth: 1, dash: [4, 4])).frame(height: 1).padding(.horizontal, 16).offset(y: 92.5)
                }
                .accessibilityHidden(true)
        }
        // Half on the card, half below it, so the next card starts 16 under the button.
        .overlay(alignment: .bottom) { change.offset(y: 16) }
        .padding(.bottom, 16)
    }

    private func day(_ date: String, _ label: String, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 0) {
            Text(date).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink).frame(height: Sauce.line(16))
            Text(label).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
    }

    /// Sits on the card's bottom edge and opens the room page.
    private var change: some View {
        Button { Haptics.tap(); nav.goSheet(1) } label: {
            HStack(spacing: 4) {
                Text("Change").font(.sauce(size: 14, weight: .semibold)).fixedSize()
                Path { p in
                    p.move(to: CGPoint(x: 4.5, y: 2.5))
                    p.addLine(to: CGPoint(x: 8, y: 6))
                    p.addLine(to: CGPoint(x: 4.5, y: 9.5))
                }
                .stroke(V19.link, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .frame(width: 12, height: 12)
            }
            .foregroundStyle(V19.link)
            .padding(.leading, 16).padding(.trailing, 12)
            .frame(height: 32)
            .background(Color.white, in: Capsule())
            .overlay(Capsule().strokeBorder(Color(hex: 0xF5A9B5), lineWidth: 1))
            // 44 to tap.
            .contentShape(Rectangle().inset(by: -6))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Change the room or dates")
    }
}

// MARK: - Good to know

struct V19GoodToKnow: View {
    @Environment(V19Bar.self) var bar

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Good to know").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.heading).frame(height: Sauce.line(16))
                .accessibilityAddTraits(.isHeader)
            fact("Know-Cancellation", "Free cancellation", "Within 48 hours of booking")
            V19CardLine()
            fact("Check-Terms", "No Visa, No Pay", "Also covers No Place, No Pay") {
                Button { Haptics.tap(); bar.rise(.policy) } label: {
                    Text("Read policy").font(.sauce(size: 12, weight: .semibold)).underline().foregroundStyle(V19.link).fixedSize()
                        .contentShape(Rectangle().inset(by: -14))
                }
                .buttonStyle(QuietPress())
            }
            V19CardLine()
            fact("Know-Globe", "International payments", "Must be enabled on your card")
            V19CardLine()
            fact("Know-Receipt", "Processing fee", "Charged by the payment gateway")
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 4)
        .modifier(CheckCard())
    }

    private func fact(_ icon: String, _ title: String, _ text: String, @ViewBuilder _ more: () -> some View = { EmptyView() }) -> some View {
        HStack(spacing: 16) {
            Image(icon).resizable().frame(width: 20, height: 20).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink).frame(height: Sauce.line(14))
                Text(text).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
            }
            .lineLimit(1).minimumScaleFactor(0.85)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            more()
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Price breakdown

struct V19PriceBreakdown: View {
    @Environment(Booking.self) var booking
    /// In the sheet the arrow beside the price opens, not on Check your details itself.
    var sheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Price breakdown").font(.sauce(size: sheet ? 20 : 16, weight: .semibold)).foregroundStyle(V19.heading).frame(height: Sauce.line(sheet ? 20 : 16))
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 12) {
                sum("Rent", "\(booking.weekly)/week")
                sum("Stay", "\(booking.weeks) weeks")
                sum("Total rent", booking.totalRent)
            }
            V19CardLine()
            VStack(spacing: 12) {
                sum("Deposit amount", booking.deposit)
                sum("Processing fee", booking.processingFee)
            }
            V19CardLine()
            HStack(spacing: 8) {
                Text("Payable now")
                Spacer(minLength: 0)
                Text(booking.dueToday).monospacedDigit()
            }
            .font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
            .frame(height: Sauce.line(16))
            .accessibilityElement(children: .combine)
        }
        // The sums stand on the page itself, not in a card.
        .padding(sheet ? .bottom : .top, 8)
    }

    private func sum(_ label: String, _ value: String) -> some View {
        HStack(spacing: 8) {
            Text(label).font(.sauce(size: 14)).foregroundStyle(V19.value)
            Spacer(minLength: 0)
            Text(value).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.ink).monospacedDigit()
        }
        .frame(height: Sauce.line(14))
        .accessibilityElement(children: .combine)
    }
}

/// The full, round-ended line inside a card.
struct V19CardLine: View {
    // Drawn on the edge between two rows, so it never pushes them apart.
    var body: some View { Capsule().fill(V19.border).frame(height: 1).padding(.vertical, -0.5).accessibilityHidden(true) }
}

struct CheckCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
    }
}

/// The small pencil on everything they can edit.
struct EditPen: View {
    var body: some View {
        Pika("edit", 20).foregroundStyle(V19.grey)
        .accessibilityHidden(true)
    }
}

/// A full-width row only dims a little when pressed, so its text never shrinks under the finger.
struct QuietPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.5 : 1)
            .animation(.easeOut(duration: configuration.isPressed ? 0.08 : 0.24), value: configuration.isPressed)
    }
}

// MARK: - On the bar

/// "Applicable offers · £500", sitting on the bar while they check their details. Once one is applied, it says so.
struct V19OffersStrip: View {
    let up: Bool
    let deal: V19Deal?
    let action: () -> Void
    var body: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 8) {
                V19OfferWords(text: deal?.applied ?? "Applicable offers · £500", plays: up && deal == nil)
                Spacer(minLength: 0)
                Pika("chevron-right", 16)
            }
            .foregroundStyle(V19Cashback.green)
            .padding(.horizontal, 16)
            .frame(height: V19Footer.offers)
            .background { Rectangle().fill(V19.okSoft).modifier(V19BarShadow()) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .offset(y: up ? 0 : V19Footer.offers + 4)
        // Comes up from behind the bar once the page has arrived, and is gone before the next page does.
        .animation(up ? .timingCurve(0.32, 0.72, 0, 1, duration: 0.5).delay(0.14) : .smooth(duration: 0.26), value: up)
        .mask(Rectangle().padding(.top, -8))
        .allowsHitTesting(up)
        .accessibilityHidden(!up)
    }
}

// MARK: - Sheets over the page

/// The policy, and the dimming behind it and the applied pop-up. It waits ready below the screen, so opening it is a single move.
struct V19CheckSheets: View {
    @Environment(V19Bar.self) var bar
    @State private var drag: CGFloat = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(hex: 0x111827)
                .opacity(bar.dimmed ? 0.48 * (1 - max(0, min(1, drag / 600))) : 0)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { close() }
                .allowsHitTesting(bar.dimmed)
                .accessibilityHidden(true)
            rising(.policy) { policy }
            rising(.price) { V19PriceBreakdown(sheet: true) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

    private func close() {
        Haptics.tap()
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation(RoomMotion.card) { drag = 0; bar.sheet = nil }
    }

    private func rising(_ which: CheckSheet, @ViewBuilder _ content: () -> some View) -> some View {
        RisingSheet(on: bar.sheet == which, drag: drag, close: close, content: content())
            .gesture(
                DragGesture(minimumDistance: 10)
                    // Down follows the finger, up resists. A long pull or a quick flick closes it.
                    .onChanged { v in drag = v.translation.height > 0 ? v.translation.height : v.translation.height * 0.12 }
                    .onEnded { v in
                        if v.translation.height > 100 || v.velocity.height > 500 { close() } else { withAnimation(RoomMotion.card) { drag = 0 } }
                    }
            )
    }

    private var policy: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHead(title: "Cancellation policy")
            rule("No Visa, No Pay", "If you cannot get a visa to study at a UK University (either on campus or online remote study) and you can provide written evidence that your visa and university application has been refused, they will release you from your tenancy agreement and make a full refund.")
            rule("No Place, No Pay", "If your offer of a place at your preferred University is withdrawn because you didn’t achieve the required grades, you may be eligible to be released from your tenancy.")
        }
        .padding(.bottom, 16)
    }

    private func rule(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
            Text(text).font(.sauce(size: 14)).foregroundStyle(V19.value).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// White, round at the top, as tall as what's in it. Closed, it waits just under the screen.
struct RisingSheet<Content: View>: View {
    let on: Bool
    let drag: CGFloat
    let close: () -> Void
    let content: Content
    @State private var height: CGFloat = 640

    var body: some View {
        content
            .padding(.horizontal, 16)
            .padding(.top, 28)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                    .fill(Color.white)
                    // Runs on under the home bar, and a little further so a pull up never shows a gap.
                    .padding(.bottom, -60)
                    .ignoresSafeArea(edges: .bottom)
            }
            .contentShape(Rectangle())
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .crossAbove(close: close)
            // Fully hidden once it's down, so it never shows through a keyboard on another step.
            .opacity(on ? 1 : 0)
            .animation(on ? .linear(duration: 0.01) : .linear(duration: 0.01).delay(0.6), value: on)
            // Everything inside travels with the sheet as one piece. Without this the field's outline and the card logo
            // find their own way up. It has to come after the fade above, or the fade's timing moves the sheet too and
            // it jumps in and out instead of sliding.
            .geometryGroup()
            .offset(y: on ? drag : height + V19.safeBottom + 24 + SheetCross.room)
            .allowsHitTesting(on)
            .accessibilityElement(children: .contain)
            .accessibilityHidden(!on)
            .accessibilityAddTraits(on ? .isModal : [])
    }
}

struct SheetHead: View {
    let title: String
    var body: some View {
        Text(title).font(.sauce(size: 20, weight: .semibold)).foregroundStyle(V19.heading).frame(height: Sauce.line(20))
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Amber Guarantee

/// Amber's own guarantee: a white envelope closed with gold sealing wax, and what it promises on a white strip below.
struct V19Guarantee: View {
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var settled = false
    private let gold = Color(hex: 0xB5823A)

    var body: some View {
        VStack(spacing: 0) {
            Image("GuaranteeLogoDeep").resizable().scaledToFit().frame(width: 117, height: 40)
                .padding(.leading, 18)
                .frame(maxWidth: .infinity, minHeight: 84, maxHeight: 84, alignment: .leading)
                // The picture is wider than the card, so the seal keeps its size and its place on the right on every phone.
                .background(alignment: .trailing) {
                    Image("GuaranteeEnvelope").resizable().frame(width: 460, height: 84)
                        .scaleEffect(settled || calm ? 1 : 1.04, anchor: UnitPoint(x: 0.86, y: 0.5))
                }
                .clipped()
            HStack(spacing: 0) {
                promise("tag", "Lowest price")
                Spacer(minLength: 8)
                promise("shield-check", "Verified")
                Spacer(minLength: 8)
                promise("headphones", "24/7 help")
            }
            .padding(.horizontal, 18)
            .frame(height: 36)
            .background(Color.white)
            .overlay(alignment: .top) { Rectangle().fill(gold.opacity(0.22)).frame(height: 1) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(gold.opacity(0.26), lineWidth: 1) }
        .onAppear {
            guard !calm else { return }
            withAnimation(.timingCurve(0.2, 0.7, 0.2, 1, duration: 1.4).delay(0.2)) { settled = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Amber Guarantee. Lowest price, verified, 24/7 help.")
    }

    private func promise(_ icon: String, _ words: String) -> some View {
        HStack(spacing: 6) {
            Pika(icon, 16).foregroundStyle(gold)
            Text(words).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.ink).lineLimit(1).minimumScaleFactor(0.85)
        }
    }
}

// MARK: - Card text

extension Booking {
    /// Digits only underneath, shown in groups the way they are on the card.
    var cardText: Binding<String> {
        Binding(get: {
            let d = self.cardNumber
            let cuts = CardMark.of(d) == .amex ? [4, 10] : [4, 8, 12]
            var out = ""
            for (i, c) in d.enumerated() { if cuts.contains(i) { out += " " }; out.append(c) }
            return out
        }, set: {
            let d = $0.filter(\.isNumber)
            self.cardNumber = String(d.prefix(CardMark.of(d)?.digits ?? 16))
        })
    }
    var expiryText: Binding<String> {
        Binding(get: {
            let d = self.cardExpiry
            return d.count > 2 ? "\(d.prefix(2)) / \(d.dropFirst(2))" : d
        }, set: {
            var d = String($0.filter(\.isNumber).prefix(4))
            if d.count == 1, let n = Int(d), n > 1 { d = "0" + d }   // 5 can only be May
            self.cardExpiry = d
        })
    }
    var cvcText: Binding<String> {
        Binding(get: { self.cardCvc }, set: { self.cardCvc = String($0.filter(\.isNumber).prefix(CardMark.of(self.cardNumber)?.code ?? 3)) })
    }
}
