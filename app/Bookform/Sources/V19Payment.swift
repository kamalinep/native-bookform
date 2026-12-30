import SwiftUI

// MARK: - Payment (Figma "bf payment")
//
// Comes after Check your details: what they pay now, the offer, the card, and the small print, as on today's payment page.
// Nothing typed here is saved or sent anywhere: the Pay button only plays the next screens.

enum CardMark: CaseIterable {
    case visa, mastercard, amex, discover

    /// The card they're typing, from its first digits.
    static func of(_ digits: String) -> CardMark? {
        if digits.hasPrefix("4") { return .visa }
        if digits.hasPrefix("34") || digits.hasPrefix("37") { return .amex }
        if digits.hasPrefix("6011") || digits.hasPrefix("65") { return .discover }
        if let two = Int(digits.prefix(2)), digits.count >= 2, (51...55).contains(two) || (22...27).contains(two) { return .mastercard }
        return nil
    }
    var digits: Int { self == .amex ? 15 : 16 }
    var code: Int { self == .amex ? 4 : 3 }
    var name: String {
        switch self {
        case .visa: "Visa"
        case .mastercard: "Mastercard"
        case .amex: "American Express"
        case .discover: "Discover"
        }
    }
}

struct CardMarkIcon: View {
    let mark: CardMark
    var body: some View {
        ZStack {
            switch mark {
            case .visa: word("VISA", Color(hex: 0x1434CB))
            case .amex: word("AMEX", Color(hex: 0x006FCF))
            case .mastercard:
                HStack(spacing: -5) {
                    Circle().fill(Color(hex: 0xEB001B)).frame(width: 10, height: 10)
                    Circle().fill(Color(hex: 0xF79E1B)).frame(width: 10, height: 10).blendMode(.multiply)
                }
            case .discover:
                Circle().fill(Color(hex: 0xF76F20)).frame(width: 8, height: 8)
                // The orange corner, so it still reads as Discover when it stands alone.
                Path { p in
                    p.move(to: CGPoint(x: 28, y: 9.5))
                    p.addCurve(to: CGPoint(x: 11, y: 18), control1: CGPoint(x: 24, y: 14), control2: CGPoint(x: 17, y: 17))
                    p.addLine(to: CGPoint(x: 28, y: 18))
                    p.closeSubpath()
                }
                .fill(Color(hex: 0xF76F20))
            }
        }
        .frame(width: 28, height: 18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        .overlay {
            if mark == .mastercard || mark == .discover {
                RoundedRectangle(cornerRadius: 3, style: .continuous).strokeBorder(Color(hex: 0xE5E7EB), lineWidth: 1)
            }
        }
        .accessibilityLabel(mark.name)
    }
    func word(_ s: String, _ color: Color) -> some View {
        color.overlay { Text(s).font(.sauce(size: 8, weight: .heavy)).foregroundStyle(.white) }
    }
}

struct V19Payment: View {
    enum F: Hashable { case card, expiry, cvc, email, mobile, name }
    enum Sheet: String, Identifiable { case country, dial, price, guarantee; var id: String { rawValue } }

    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(V19Bar.self) var bar: V19Bar?
    @Environment(\.v19OnePage) var grouped
    @Environment(\.v19Section) var section
    @Binding var showTerms: Bool
    @FocusState var focus: F?
    @State var sheet: Sheet?

    var mark: CardMark? { CardMark.of(booking.cardNumber) }

    var body: some View {
        StepScreen(title: booking.fullName.isEmpty ? "Almost booked!" : "Almost booked, \(booking.firstName)!", subtitle: "",
                   progress: 6, onContinue: { _ in }) { _ in
            VStack(alignment: .leading, spacing: 24) {
                price
                payByCard
                saveInfo
                thingsToKnow
                guarantee
                terms
            }
            .padding(.top, 4)
        }
        .sheet(item: $sheet) { s in
            switch s {
            case .country:
                OptionSheet(title: "Country/Territory", options: Countries.names, selection: booking.binding(\.cardCountry),
                            searchable: true, flags: true)
            case .dial: DialSheet(selection: booking.binding(\.linkDial))
            case .price: PriceSheet()
            case .guarantee:
                AmberGuaranteeSheet()
                    .presentationDetents([.height(460)])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(24)
                    .presentationBackground(Color.white)
            }
        }
        // The card number is outlined when they arrive, with no keyboard, so they see what they pay first.
        .onChange(of: guide?.entered) { _, e in if e?.key == "5" { ringCard() } }
        .onChange(of: bar?.section) { _, s in
            guard section else { return }
            if s == 5 { ringCard() } else if guide?.current == "pay.card" { guide?.current = nil }
        }
        .onChange(of: focus) { _, f in
            guard let f else { return }
            // All three card fields fit above the keyboard, so the page settles once and stays put.
            guide?.point(at: [.card, .expiry, .cvc].contains(f) ? "pay.card" : "pay.saved")
        }
        // A number pad has no Return key, so a full field hands over to the next one.
        .onChange(of: booking.cardNumber) { _, n in if focus == .card, n.count == (mark?.digits ?? 16) { focus = .expiry } }
        .onChange(of: booking.cardExpiry) { _, n in if focus == .expiry, n.count == 4 { focus = .cvc } }
        .onChange(of: booking.cardCvc) { _, n in if focus == .cvc, n.count == (mark?.code ?? 3) { focus = nil; guide?.current = nil } }
    }

    func ringCard() {
        if focus == nil, booking.cardNumber.isEmpty { guide?.ring("pay.card") }
    }

    // MARK: What they pay

    var price: some View {
        VStack(spacing: 0) {
            HStack {
                Text("\(booking.weeks) weeks · \(booking.weekly)/week").font(.sauce(size: 14)).foregroundStyle(V19.value)
                Spacer(minLength: 8)
                link("Price summary") { sheet = .price }
            }
            .padding(.vertical, 12)
            hair
            VStack(spacing: 8) {
                line("Deposit amount", booking.deposit, "Opens what the deposit is for")
                line("Processing fee", booking.processingFee, "This goes to the payment gateway")
            }
            .padding(.vertical, 12)
            hair
            HStack {
                Text("Payable now").font(.sauce(size: 16, weight: .semibold))
                Spacer(minLength: 8)
                Text(booking.dueToday).font(.sauce(size: 20, weight: .bold)).monospacedDigit()
            }
            .foregroundStyle(V19.ink)
            .padding(.vertical, 12)
            hair
            HStack(spacing: 12) {
                Image(systemName: "tag").font(.system(size: 16)).foregroundStyle(V19Cashback.green).frame(width: 20, height: 20)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Applicable offers · £500").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                    Text("£400 property cashback + extra £100").font(.sauce(size: 12)).foregroundStyle(V19.grey)
                }
                Spacer(minLength: 8)
                link("View") { toast.show("Opens your offers", icon: "tag.fill") }
            }
            .padding(.vertical, 12)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
    }

    func line(_ label: String, _ amount: String, _ info: String) -> some View {
        HStack(spacing: 4) {
            Button { Haptics.tap(); toast.show(info, icon: "info.circle.fill") } label: {
                HStack(spacing: 4) {
                    Text(label).font(.sauce(size: 14)).foregroundStyle(V19.value)
                    Image(systemName: "info.circle").font(.system(size: 13)).foregroundStyle(V19.muted)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer(minLength: 8)
            Text(amount).font(.sauce(size: 14, weight: .medium)).monospacedDigit().foregroundStyle(V19.ink)
        }
    }

    // MARK: Card

    var payByCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            checkout
            V19FieldStack {
                numberField
                codeFields
                countryField
            }
        }
        .id("pay.card")
    }

    var checkout: some View {
        Button { Haptics.tap(); toast.show("Opens Link checkout", icon: "lock.fill") } label: {
            HStack(spacing: 8) {
                Image(systemName: "lock").font(.system(size: 13, weight: .semibold)).foregroundStyle(V19.okGreen)
                Text("Secure, fast checkout with Link").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold)).foregroundStyle(V19.grey)
            }
            .frame(height: Sauce.line(14))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    var numberField: some View {
        FieldBox(label: "Card number", placeholder: "1234 1234 1234 1234", text: booking.cardText, focus: $focus, id: .card,
                 keyboard: .numberPad, caps: .never, autocorrect: false, trailing: AnyView(marks))
            .v19Ring(grouped && (focus == .card || (focus == nil && booking.cardNumber.isEmpty && guide?.current == "pay.card")))
    }

    var codeFields: some View {
        HStack(spacing: grouped ? 0 : 12) {
            FieldBox(label: "Expiry date", placeholder: "MM / YY", text: booking.expiryText, focus: $focus, id: .expiry,
                     keyboard: .numberPad, caps: .never, autocorrect: false)
            if grouped { V19Hairline(vertical: true) }
            FieldBox(label: "Security code", placeholder: "CVC", text: booking.cvcText, focus: $focus, id: .cvc,
                     keyboard: .numberPad, caps: .never, autocorrect: false,
                     trailing: AnyView(Image(systemName: "creditcard").font(.system(size: 15)).foregroundStyle(V19.grey).padding(.trailing, 6)))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    var countryField: some View {
        PickerBox(label: "Country/Territory", value: Countries.flagged(booking.cardCountry)) { focus = nil; sheet = .country }
    }

    /// Every card they take, then just theirs once the first digits say which it is.
    var marks: some View {
        ZStack(alignment: .trailing) {
            if let mark {
                CardMarkIcon(mark: mark).transition(.opacity)
            } else {
                HStack(spacing: 4) { ForEach(CardMark.allCases, id: \.self) { CardMarkIcon(mark: $0) } }
                    // Goes at once, so the four never slide past the edge of the card.
                    .transition(.asymmetric(insertion: .opacity, removal: .identity))
            }
        }
        .padding(.trailing, 6)
        .animation(.smooth(duration: 0.25), value: mark)
    }

    // MARK: Save my info (optional)

    var saveInfo: some View {
        VStack(alignment: .leading, spacing: 16) {
            saveTick
            if booking.saveInfo {
                VStack(alignment: .leading, spacing: 16) {
                    V19FieldStack {
                        FieldBox(label: "Email", placeholder: "you@example.com", text: booking.binding(\.linkEmail), focus: $focus, id: .email,
                                 keyboard: .emailAddress, contentType: .emailAddress, caps: .never, autocorrect: false) { focus = .mobile }
                        FieldBox(label: "Mobile number", placeholder: "Mobile number",
                                 text: Fmt.phoneBinding(booking.binding(\.linkMobile), dial: booking.linkDial.dial), focus: $focus, id: .mobile,
                                 keyboard: .phonePad, contentType: .telephoneNumber, caps: .never, submit: .done,
                                 leading: AnyView(DialButton(country: booking.linkDial) { focus = nil; sheet = .dial }))
                        FieldBox(label: "Full name", placeholder: "First and last name", text: booking.binding(\.linkName), focus: $focus, id: .name,
                                 contentType: .name, caps: .words, autocorrect: false, submit: .done) { focus = nil }
                    }
                    Text("By sharing your number and email, you agree to create a Link account under Link’s \(Text("Terms").underline()) and \(Text("Privacy Policy").underline()).")
                        .font(.sauce(size: 12)).foregroundStyle(V19.grey)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .id("pay.saved")
                .transition(.opacity.combined(with: .offset(y: -8)))
            }
        }
    }

    var saveTick: some View {
        Button {
            Haptics.tap()
            focus = nil
            // They gave us these already, so they never type them twice.
            if booking.linkEmail.isEmpty { booking.linkEmail = booking.email }
            if booking.linkMobile.isEmpty { booking.linkMobile = booking.mobile; booking.linkDial = booking.dial }
            if booking.linkName.isEmpty { booking.linkName = booking.fullName }
            withAnimation(.smooth(duration: 0.35)) { booking.saveInfo.toggle() }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(booking.saveInfo ? V19.ink : V19.muted, lineWidth: 1.5)
                    .frame(width: 20, height: 20)
                    .overlay {
                        if booking.saveInfo {
                            Image(systemName: "checkmark").font(.system(size: 10, weight: .bold)).foregroundStyle(V19.ink)
                                .transition(.scale(scale: 0.3).combined(with: .opacity))
                        }
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Save my info for faster checkout").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                    Text("Optional").font(.sauce(size: 12)).foregroundStyle(V19.grey)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(booking.saveInfo ? .isSelected : [])
    }

    // MARK: Small print

    var thingsToKnow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Things to know").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
            Text("Make sure international payments are on for your card.").font(.sauce(size: 14)).foregroundStyle(V19.value)
            Text("The processing fee goes to the payment gateway.").font(.sauce(size: 14)).foregroundStyle(V19.value)
            VStack(spacing: 0) {
                row("Cancellation") { showTerms = true }
                hair
                row("Payment") { toast.show("Opens the payment policy", icon: "doc.text.fill") }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    func row(_ title: String, action: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); action() } label: {
            HStack {
                Text(title).font(.sauce(size: 14, weight: .medium))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(V19.ink)
            .frame(height: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    var guarantee: some View {
        VStack(spacing: 16) {
            HStack {
                Image("GuaranteeWordmark").resizable().scaledToFit().frame(height: 32)
                Spacer()
                link("Know more") { sheet = .guarantee }
            }
            .padding(.horizontal, 4)
            HStack(alignment: .top, spacing: 2) {
                promise("calendar", "Instant\nbooking")
                promise("tag.circle", "Lowest price\nguaranteed")
                promise("checkmark.shield", "Verified\nproperties")
                promise("phone", "24/7 personal\nassistance")
            }
            hair
            HStack(spacing: 8) {
                // The first of the five Trustpilot stars.
                Image("TrustpilotStars").resizable().frame(width: 88, height: 16).frame(width: 16, alignment: .leading).clipped()
                Text("\(Text("4.8").fontWeight(.semibold).foregroundStyle(V19.ink)) \(Text("on Trustpilot").foregroundStyle(V19.ink)) · 11.5K+ reviews")
                    .font(.sauce(size: 14)).foregroundStyle(V19.value)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
    }

    func promise(_ icon: String, _ text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(V19.ink).frame(height: 20)
            Text(text).font(.sauce(size: 12)).foregroundStyle(V19.value).multilineTextAlignment(.center)
                .lineLimit(2).minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity)
    }

    var terms: some View {
        Button { Haptics.tap(); showTerms = true } label: {
            Text("By continuing, you agree to our \(Text("terms and conditions").underline())")
                .font(.sauce(size: 12)).foregroundStyle(V19.grey)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Parts

    var hair: some View { V19Fade() }

    func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); focus = nil; action() } label: {
            Text(title).font(.sauce(size: 14, weight: .medium)).underline().foregroundStyle(V19.ink)
                .padding(.vertical, 8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -8)
    }
}

/// A card with a half circle cut out of each side, level with the line above the total.
struct V19Ticket: Shape {
    var inset: CGFloat = 0
    /// 16 + 29 + 16 below the line, and half the line itself.
    var below: CGFloat = 61.5
    /// How far the two notches are cut in: 0 is a plain rounded card.
    var notch: CGFloat = 1
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(inset, notch) }
        set { inset = newValue.first; notch = newValue.second }
    }
    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset), corner = 16 - inset, hole = 8 + inset
        let y = rect.maxY - below
        // Partly cut: the same circle, its middle still outside the card.
        let out = hole * (1 - min(max(notch, 0), 1)), deep = notch > 0.02
        let half = Double(acos(min(max((out + inset) / hole, 0), 1))) * 180 / .pi
        var p = Path()
        p.move(to: CGPoint(x: r.minX + corner, y: r.minY))
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.minY), tangent2End: CGPoint(x: r.maxX, y: y), radius: corner)
        if deep { p.addArc(center: CGPoint(x: rect.maxX + out, y: y), radius: hole, startAngle: .degrees(180 + half), endAngle: .degrees(180 - half), clockwise: true) }
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.maxY), tangent2End: CGPoint(x: r.minX, y: r.maxY), radius: corner)
        p.addArc(tangent1End: CGPoint(x: r.minX, y: r.maxY), tangent2End: CGPoint(x: r.minX, y: y), radius: corner)
        if deep { p.addArc(center: CGPoint(x: rect.minX - out, y: y), radius: hole, startAngle: .degrees(half), endAngle: .degrees(-half), clockwise: true) }
        p.addArc(tangent1End: CGPoint(x: r.minX, y: r.minY), tangent2End: CGPoint(x: r.maxX, y: r.minY), radius: corner)
        p.closeSubpath()
        return p
    }
}

/// The cards they can use take turns, one at a time. Once the first digits say which card it is, only that one stays.
struct V19CardLogos: View {
    let found: CardMark?
    /// Off while the card sheet waits below the screen.
    var plays = true
    @State private var turn = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var shown: CardMark { found ?? CardMark.allCases[turn] }

    var body: some View {
        ZStack {
            CardMarkIcon(mark: shown)
                .id(shown)
                .transition(reduceMotion ? .opacity : .asymmetric(insertion: .offset(y: 12).combined(with: .opacity),
                                                                  removal: .offset(y: -12).combined(with: .opacity)))
        }
        .frame(width: 28, height: 18)
        .clipped()
        .animation(.smooth(duration: 0.45), value: shown)
        .task(id: found == nil && plays) {
            guard found == nil, plays else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.6))
                if !Task.isCancelled { turn = (turn + 1) % CardMark.allCases.count }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(found?.name ?? "Visa, Mastercard, American Express and Discover accepted")
    }
}
