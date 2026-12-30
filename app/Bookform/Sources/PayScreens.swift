import SwiftUI

// MARK: - 6 · Check and pay

struct SummaryRow: Identifiable {
    let label: String
    let value: String
    let route: Route
    var id: String { label }
}

struct ReviewView: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @State var showTerms = false
    @State var paying = false
    @State var failed = false

    var rows: [SummaryRow] {
        [
            SummaryRow(label: "You", value: booking.fullName, route: .stay(edit: true)),
            SummaryRow(label: "Contact", value: booking.email, route: .stay(edit: true)),
            SummaryRow(label: "Home", value: [booking.city, booking.residence].filter { !$0.isEmpty }.joined(separator: ", "), route: .passport(edit: true)),
            SummaryRow(label: "Studies", value: booking.university, route: .studies(edit: true)),
            SummaryRow(label: "Emergency", value: booking.relation.isEmpty ? booking.emName : "\(booking.emName) (\(booking.relation))", route: .emergency(edit: true)),
            SummaryRow(label: "Guarantor", value: booking.guarantorName, route: .guarantor(edit: true)),
        ]
    }

    var body: some View {
        StepScreen(title: "Check and pay", subtitle: "All looks good? Tap a row to change it.",
                   cta: "Pay \(booking.dueToday)", ctaIcon: nil, ctaLeadingIcon: "lock.fill",
                   hint: "Opens our secure payment page", plainTop: true, onContinue: pay) { _ in
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    Button {
                        Haptics.tap()
                        if let step = row.route.sheetStep { nav.editFromReview(step) } else { nav.push(row.route) }
                    } label: {
                        HStack(spacing: 8) {
                            Text(row.label).font(.sauce(size: 14)).foregroundStyle(Theme.v10Grey)
                            Spacer(minLength: 12)
                            Text(row.value.isEmpty ? "Add" : row.value)
                                .font(.sauce(size: 15, weight: .medium))
                                .foregroundStyle(row.value.isEmpty ? Theme.amberPink : Theme.v10Ink)
                                .lineLimit(1)
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                        }
                        .padding(.vertical, 15)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if index < rows.count - 1 { Rectangle().fill(Theme.v10Hair).frame(height: 1) }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Button { Haptics.tap(); showTerms = true } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Booking terms").font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                            Text("48h free cancellation · No Visa, No Pay").font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.v10Tile, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .environment(\.v10Look, true)
        .sheet(isPresented: $showTerms) { TermsSheet() }
        .sheet(isPresented: $paying) {
            PaymentLinkSheet { success in
                paying = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    if success { nav.push(.booked) } else { failed = true }
                }
            }
        }
        .alert("Payment didn’t go through", isPresented: $failed) {
            Button("Try again") { paying = true }
            Button("Not now", role: .cancel) {}
        } message: {
            Text("You haven’t been charged. Try again, or use another card on the payment page.")
        }
    }

    func pay(_ proxy: ScrollViewProxy) {
        paying = true
    }
}

struct TermsSheet: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Booking terms").font(.sauce(size: 20, weight: .bold)).foregroundStyle(Theme.ink)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Theme.ink2)
                        .frame(width: 30, height: 30).background(Theme.soft, in: Circle())
                }
            }
            VStack(alignment: .leading, spacing: 12) {
                point("arrow.uturn.backward", "Free cancellation for 48 hours after you book.")
                point("checkmark.shield", "No Visa, No Pay: if your visa is refused, you don’t pay for the room.")
                point("doc.text", "Your full contract with \(Prototype.property) comes by email after you pay.")
            }
            Text("Prototype: placeholder wording. The real terms come from \(Prototype.property) and Amber.")
                .font(.sauce(size: 12)).foregroundStyle(Theme.ink4)
            Spacer(minLength: 0)
        }
        .padding(20)
        .presentationDetents([.height(360)])
        // Solid, so the pink button behind never shows through.
        .presentationBackground(Color.white)
        .presentationDragIndicator(.visible)
    }

    func point(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon).font(.system(size: 15)).foregroundStyle(Theme.okDark).frame(width: 22)
            Text(text).font(.sauce(size: 15)).foregroundStyle(Theme.ink2)
        }
    }
}

/// Stands in for the payment link page, which opens inside the app.
struct PaymentLinkSheet: View {
    @Environment(Booking.self) var booking
    @Environment(\.dismiss) var dismiss
    let onResult: (Bool) -> Void
    @State var processing: Bool?

    init(onResult: @escaping (Bool) -> Void) { self.onResult = onResult }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 6) {
                        Image(systemName: "hammer.fill").font(.system(size: 11))
                        Text("Prototype · this stands in for the payment link page").font(.sauce(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(Theme.ink2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Theme.note, in: Capsule())

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Pay Amber").font(.sauce(size: 15)).foregroundStyle(Theme.ink3)
                        Text(booking.dueToday).font(.sauce(size: 36, weight: .bold)).tracking(-1).foregroundStyle(Theme.ink)
                        Text("\(booking.propertyName) · \(booking.room)").font(.sauce(size: 14)).foregroundStyle(Theme.ink3)
                    }

                    HStack {
                        Text("Receipt goes to").font(.sauce(size: 14)).foregroundStyle(Theme.ink3)
                        Spacer()
                        Text(booking.email.isEmpty ? "your email" : booking.email)
                            .font(.sauce(size: 15, weight: .medium)).foregroundStyle(Theme.ink).lineLimit(1)
                    }
                    .padding(16)
                    .background(Theme.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    CheckRow(title: "Save this card for next time",
                             subtitle: "Only if you tick this. You can remove it any time.",
                             isOn: booking.binding(\.saveCard))

                    VStack(spacing: 10) {
                        PrimaryButton(title: "Simulate successful payment", leadingIcon: "lock.fill", loading: processing == true) { run(true) }
                        SecondaryButton(title: "Simulate failed payment") { run(false) }
                            .disabled(processing != nil)
                    }
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .navigationTitle("Secure payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() }.disabled(processing != nil) }
            }
        }
        .interactiveDismissDisabled(processing != nil)
    }

    func run(_ success: Bool) {
        Haptics.tap()
        processing = success
        DispatchQueue.main.asyncAfter(deadline: .now() + (success ? 1.3 : 0.8)) { onResult(success) }
    }
}

// MARK: - 7 · Booked

struct BookedView: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @State var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                success
                bookingCard
                amberPlus
                deals
                offersRow
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer()
                Button { Haptics.tap(); nav.restart() } label: {
                    Image(systemName: "xmark").font(.system(size: 20, weight: .semibold)).foregroundStyle(Theme.ink3)
                        .frame(width: 40, height: 40)
                }
            }
            .padding(.horizontal, 12)
            .background(Color.white)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 10) {
                SecondaryButton(title: "Chat with us", icon: "bubble.left") { toast.show("Opens chat with Amber", icon: "bubble.left.fill") }
                PrimaryButton(title: "View my booking") { toast.show("Opens your booking", icon: "doc.text.fill") }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 6)
            .background(Color.white.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Rectangle().fill(Theme.line).frame(height: 1) }
        }
        .background(Color.white)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            SwipeBack.blocked = true
            Haptics.success()
            withAnimation(.spring(response: 0.55, dampingFraction: 0.6).delay(0.1)) { appeared = true }
        }
        .onDisappear { SwipeBack.blocked = false }
    }

    var success: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(Theme.okSubtle).frame(width: 92, height: 92)
                Circle().fill(Theme.ok).frame(width: 64, height: 64)
                Image(systemName: "checkmark").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
            }
            .scaleEffect(appeared ? 1 : 0.4)
            .opacity(appeared ? 1 : 0)
            VStack(spacing: 8) {
                Text(booking.fullName.isEmpty ? "You did it!" : "You did it, \(booking.firstName)!").font(.sauce(size: 28, weight: .bold)).tracking(-0.6).foregroundStyle(Theme.ink)
                Text("Your room at \(Prototype.property) is booked. The receipt is in your email.")
                    .font(.sauce(size: 15)).foregroundStyle(Theme.ink3).multilineTextAlignment(.center)
            }
        }
        .padding(.top, 4)
    }

    var bookingCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(booking.roomImage).resizable().scaledToFill().frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(booking.propertyName).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.ink)
                    Text("\(booking.room) · \(booking.weeks) weeks from \(booking.moveIn)").font(.sauce(size: 13)).foregroundStyle(Theme.ink3)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            Rectangle().fill(Theme.line).frame(height: 1)
            HStack {
                Text("Paid today").font(.sauce(size: 14)).foregroundStyle(Theme.ink3)
                Spacer()
                Text(booking.dueToday).font(.sauce(size: 15, weight: .bold)).foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.line, lineWidth: 1))
    }

    var amberPlus: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Now get move-in ready").font(.sauce(size: 19, weight: .bold)).foregroundStyle(Theme.ink)
                    Text("Everything for your move to London, at student prices.").font(.sauce(size: 13)).foregroundStyle(Theme.ink3)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 0) {
                    Text("Powered by").font(.sauce(size: 11)).foregroundStyle(Theme.ink3)
                    HStack(spacing: 0) {
                        Text("amber").foregroundStyle(Theme.ink)
                        Text("+").foregroundStyle(Theme.brand)
                    }
                    .font(.sauce(size: 20, weight: .bold))
                }
            }
            HStack(spacing: 10) {
                offerTile("shippingbox", "Essential kit", tag: "Save 70%", big: true)
                offerTile("airplane", "Flights", tag: "Flat 7% off", big: true)
            }
            HStack(spacing: 10) {
                offerTile("creditcard", "Forex card", tag: nil, big: false)
                offerTile("car", "Airport pickup", tag: nil, big: false)
                offerTile("simcard", "SIM card", tag: nil, big: false)
            }
        }
        .padding(16)
        .background(Theme.brandTint, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.brandSubtle, lineWidth: 1))
    }

    func offerTile(_ icon: String, _ title: String, tag: String?, big: Bool) -> some View {
        Button { Haptics.tap(); toast.show("Opens amber+ \(title)", icon: "sparkles") } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: big ? 22 : 18))
                    .foregroundStyle(Theme.brand)
                    .frame(width: big ? 48 : 40, height: big ? 48 : 40)
                    .background(Theme.brandSubtle, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(title).font(.sauce(size: big ? 15 : 13, weight: .semibold)).foregroundStyle(Theme.ink).lineLimit(1)
                if let tag {
                    Text(tag).font(.sauce(size: 12, weight: .semibold)).foregroundStyle(Theme.okDark)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Theme.okSubtle, in: RoundedRectangle(cornerRadius: 6))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, big ? 16 : 14)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }

    var deals: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                dealCard(partner: "Trip.com", title: "Up to 30% student discounts on flights",
                         subtitle: "Students in the UK can save up to £20 on flights", color: Color(hex: 0x2563EB))
                dealCard(partner: "amber+", title: "More student deals for your move",
                         subtitle: "Swipe for more", color: Theme.brand)
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .padding(.horizontal, -20)
    }

    func dealCard(partner: String, title: String, subtitle: String, color: Color) -> some View {
        Button { Haptics.tap(); toast.show("Opens the \(partner) deal", icon: "tag.fill") } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(partner).font(.sauce(size: 13, weight: .bold)).foregroundStyle(color)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 8))
                Spacer(minLength: 0)
                Text(title).font(.sauce(size: 17, weight: .bold)).foregroundStyle(.white).multilineTextAlignment(.leading)
                Text(subtitle).font(.sauce(size: 13)).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.leading)
            }
            .padding(16)
            .frame(width: 300, height: 150, alignment: .leading)
            .background(LinearGradient(colors: [color, Theme.night], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }

    var offersRow: some View {
        Button { Haptics.tap(); toast.show("Opens all 11 offers", icon: "tag.fill") } label: {
            HStack(spacing: 12) {
                Image(systemName: "tag").font(.system(size: 16)).foregroundStyle(Theme.brand)
                    .frame(width: 36, height: 36)
                    .background(Theme.brandSubtle, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Offers for you (11)").font(.sauce(size: 15, weight: .semibold)).foregroundStyle(Theme.ink)
                    Text("Student deals for your move").font(.sauce(size: 13)).foregroundStyle(Theme.ink3)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.ink4)
            }
            .padding(14)
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.line, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
