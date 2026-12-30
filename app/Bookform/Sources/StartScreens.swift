import SwiftUI

// MARK: - Enquire (lead form, no price)

struct EnquireView: View {
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: F?
    enum F: Hashable { case name, email, mobile }

    @State var name = ""
    @State var email = ""
    @State var mobile = ""
    @State var dial = Countries.india
    @State var reach: Set<String> = []
    @State var showErrors = false
    @State var showDial = false
    @State var sending = false
    @State var sent = false

    var nameError: String? { Validate.required(name, "Enter your full name", show: showErrors) }
    var emailError: String? { Validate.emailError(email, show: showErrors) }
    var mobileError: String? { showErrors && !Validate.phone(mobile) ? "Enter your mobile number" : nil }
    var hasError: Bool { nameError != nil || emailError != nil || mobileError != nil }

    var body: some View {
        HeroScrollScreen(leading: .close, heroHeight: 250) { proxy in
            VStack(alignment: .leading, spacing: 20) {
                StepTitle(title: "Questions about \(Prototype.property)?", subtitle: "An Amber expert will get back to you.")

                VStack(alignment: .leading, spacing: 12) {
                    // One grouped card, like step 1, so the three fields read as one short task.
                    VStack(spacing: 0) {
                        FieldBox(label: "Full name", placeholder: "Your full name", text: $name, focus: $focus, id: .name,
                                 contentType: .name, caps: .words, error: nameError, grouped: true) { focus = .email }
                            .id("name")
                        Rectangle().fill(Theme.line).frame(height: 1)
                        FieldBox(label: "Email", placeholder: "name@example.com", text: $email, focus: $focus, id: .email,
                                 keyboard: .emailAddress, contentType: .emailAddress, caps: .never, autocorrect: false,
                                 error: emailError, grouped: true) { focus = .mobile }
                            .id("email")
                        Rectangle().fill(Theme.line).frame(height: 1)
                        FieldBox(label: "Mobile number", placeholder: "Your mobile number",
                                 text: Fmt.phoneBinding($mobile, dial: dial.dial), focus: $focus, id: .mobile,
                                 keyboard: .phonePad, contentType: .telephoneNumber, caps: .never, submit: .done,
                                 error: mobileError, grouped: true,
                                 leading: AnyView(DialButton(country: dial) { showDial = true }))
                            .id("mobile")
                    }
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(hasError ? Theme.error : (focus != nil ? Theme.brand : Theme.field), lineWidth: focus != nil || hasError ? 1.5 : 1)
                    )
                    .animation(.easeOut(duration: 0.15), value: focus)

                    if focus != .email, let suggestion = Validate.suggestion(email) {
                        EmailSuggestion(suggestion: suggestion) { email = suggestion }
                    }
                    ReachCard(selection: $reach)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 20)
        } footer: { proxy in
            PrimaryButton(title: "Send enquiry", leadingIcon: "paperplane.fill", loading: sending) { send(proxy) }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 6)
            .background(Color.white.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Rectangle().fill(Theme.line).frame(height: 1) }
        }
        .modifier(KeyboardNav(focus: $focus, order: [.name, .email, .mobile]))
        .sheet(isPresented: $showDial) { DialSheet(selection: $dial) }
        .fullScreenCover(isPresented: $sent) {
            EnquirySentView(name: name.split(separator: " ").first.map(String.init) ?? "",
                            reach: ReachCard.options.filter(reach.contains).joined(separator: " or ")) {
                sent = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { dismiss() }
            }
        }
    }

    func send(_ proxy: ScrollViewProxy) {
        showErrors = Prototype.requireFields
        let checks: [(String, String?)] = [("name", nameError), ("email", emailError), ("mobile", mobileError)]
        if let first = checks.first(where: { $0.1 != nil })?.0 {
            Haptics.error()
            withAnimation { proxy.scrollTo(first, anchor: .center) }
            switch first {
            case "name": focus = .name
            case "email": focus = .email
            case "mobile": focus = .mobile
            default: focus = nil
            }
            return
        }
        focus = nil
        sending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            sending = false
            Haptics.success()
            sent = true
        }
    }
}

struct EnquirySentView: View {
    let name: String
    let reach: String
    let done: () -> Void
    @State var appeared = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().fill(Theme.okSubtle).frame(width: 96, height: 96)
                Image(systemName: "paperplane.fill").font(.system(size: 34, weight: .semibold)).foregroundStyle(Theme.ok)
            }
            .scaleEffect(appeared ? 1 : 0.5)
            .opacity(appeared ? 1 : 0)
            VStack(spacing: 8) {
                Text(name.isEmpty ? "Thanks!" : "Thanks, \(name)!").font(.sauce(size: 28, weight: .bold)).foregroundStyle(Theme.ink)
                Text("An Amber expert will reach out\(reach.isEmpty ? "" : " on \(reach)") soon. You can keep browsing in the meantime.")
                    .font(.sauce(size: 15)).foregroundStyle(Theme.ink3).multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            Spacer()
            PrimaryButton(title: "Back to the property", action: done).padding(.horizontal, 20).padding(.bottom, 8)
        }
        .background(Color.white)
        .preferredColorScheme(.light)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1)) { appeared = true } }
    }
}

// MARK: - 1 · Your stay and details

struct StayView: View {
    let edit: Bool
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: F?
    enum F: Hashable { case name, email, mobile }
    @State var showErrors = false
    @State var showDial = false
    @Environment(\.inBookSheet) var inSheet
    @Environment(\.stepInset) var inset
    @Environment(Look.self) var look

    var nameError: String? { Validate.required(booking.fullName, "Enter your full name", show: showErrors) }
    var emailError: String? { Validate.emailError(booking.email, show: showErrors) }
    var mobileError: String? { showErrors && !Validate.phone(booking.mobile) ? "Enter your mobile number" : nil }
    var hasError: Bool { nameError != nil || emailError != nil || mobileError != nil }

    var body: some View {
        if inSheet { sheetBody } else { pageBody }
    }

    /// Inside the booking sheet: the property page shows behind, so no photo header here.
    var sheetBody: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    if look.direction == .stayCard { GuaranteeStayCard() }
                    sheetDetails
                }
                .padding(.horizontal, inset)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: nav.continueTick) { _, _ in
                if nav.sheetStep == 1 { next(proxy) }
            }
        }
        .modifier(KeyboardNav(focus: $focus, order: [.name, .email, .mobile]))
        .sheet(isPresented: $showDial) { DialSheet(selection: booking.binding(\.dial)) }
    }

    var pageBody: some View {
        HeroScrollScreen(leading: .back, heroHeight: 232, textBottom: 50) { _ in
            VStack(alignment: .leading, spacing: 24) {
                stay
                details
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 20)
        } footer: { proxy in
            PayFooter(cta: edit ? "Save" : "Continue", icon: edit ? "checkmark" : "arrow.right") { next(proxy) }
        }
        .modifier(KeyboardNav(focus: $focus, order: [.name, .email, .mobile]))
        .sheet(isPresented: $showDial) { DialSheet(selection: booking.binding(\.dial)) }
        // Starting the steps again from here lets each answer pop into the top bar again.
        .onAppear { if !edit { booking.pillsShown = 0 } }
    }

    var stay: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your stay").font(.sauce(size: inSheet ? 17 : 19, weight: inSheet ? .semibold : .bold)).tracking(-0.4).foregroundStyle(Theme.ink)
            // One card, one tap: room and dates change together on one page.
            Button {
                Haptics.tap()
                toast.show("Change opens one page to pick the room and tenancy (not designed yet)", icon: "info.circle.fill")
            } label: {
                HStack(spacing: 12) {
                    Image(booking.roomImage).resizable().scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(booking.room).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.ink).lineLimit(1)
                        Text("\(booking.moveIn) – \(booking.moveOut)")
                            .font(.sauce(size: 13)).foregroundStyle(Theme.ink3).lineLimit(1).minimumScaleFactor(0.85)
                        Text("\(booking.weekly) / week · \(booking.weeks) weeks").font(.sauce(size: 13, weight: .medium)).foregroundStyle(Theme.ink)
                    }
                    Spacer(minLength: 8)
                    Text("Change").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(Theme.brand).fixedSize()
                }
                .padding(.leading, 12).padding(.trailing, 14).padding(.vertical, 12)
                .background(inSheet ? Color.white : Theme.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    if inSheet { RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.sheetBorder, lineWidth: 1) }
                }
            }
            .buttonStyle(PressStyle())
        }
    }

    var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            (Text("Your personal details").font(.sauce(size: inSheet ? 17 : 19, weight: inSheet ? .semibold : .bold)).tracking(-0.4).foregroundStyle(Theme.ink)
             + Text("  ·  takes 30 seconds").font(.sauce(size: 14)).foregroundStyle(Theme.ink3))
                .id("details")

            VStack(spacing: 0) {
                FieldBox(label: "Full name", placeholder: "As on your passport", text: booking.binding(\.fullName),
                         focus: $focus, id: .name, contentType: .name, caps: .words, error: nameError, grouped: true) { focus = .email }
                Rectangle().fill(inSheet ? Theme.sheetDivider : Theme.line).frame(height: 1)
                FieldBox(label: "Email", placeholder: "name@example.com", text: booking.binding(\.email),
                         focus: $focus, id: .email, keyboard: .emailAddress, contentType: .emailAddress, caps: .never,
                         autocorrect: false, error: emailError, grouped: true) { focus = .mobile }
                Rectangle().fill(inSheet ? Theme.sheetDivider : Theme.line).frame(height: 1)
                FieldBox(label: "Mobile number", placeholder: "Your mobile number",
                         text: Fmt.phoneBinding(booking.binding(\.mobile), dial: booking.dial.dial),
                         focus: $focus, id: .mobile, keyboard: .phonePad, contentType: .telephoneNumber, caps: .never,
                         submit: .done, error: mobileError, grouped: true,
                         leading: AnyView(DialButton(country: booking.dial) { showDial = true }))
            }
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(hasError ? Theme.error : (focus != nil ? (inSheet ? Theme.ink : Theme.brand) : (inSheet ? Theme.sheetBorder : Theme.field)), lineWidth: focus != nil || hasError ? 1.5 : 1)
            )
            .animation(.easeOut(duration: 0.15), value: focus)

            if focus != .email, let suggestion = Validate.suggestion(booking.email) {
                EmailSuggestion(suggestion: suggestion) { booking.email = suggestion }
            }
            ReachCard(selection: booking.binding(\.reach))
        }
    }

    /// v10: title, then one box per field (label inside, grey border), then the three reach-you tiles.
    var sheetDetails: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepTitle(title: "Your personal details", subtitle: "Takes 30 seconds").id("details")
            VStack(spacing: 10) {
                FieldBox(label: "Full name", placeholder: "As on your passport", text: booking.binding(\.fullName),
                         focus: $focus, id: .name, contentType: .name, caps: .words, error: nameError) { focus = .email }
                FieldBox(label: "Email", placeholder: "name@example.com", text: booking.binding(\.email),
                         focus: $focus, id: .email, keyboard: .emailAddress, contentType: .emailAddress, caps: .never,
                         autocorrect: false, error: emailError) { focus = .mobile }
                if focus != .email, let suggestion = Validate.suggestion(booking.email) {
                    EmailSuggestion(suggestion: suggestion) { booking.email = suggestion }
                }
                FieldBox(label: "Mobile number", placeholder: "Your mobile number",
                         text: Fmt.phoneBinding(booking.binding(\.mobile), dial: booking.dial.dial),
                         focus: $focus, id: .mobile, keyboard: .phonePad, contentType: .telephoneNumber, caps: .never,
                         submit: .done, error: mobileError,
                         leading: AnyView(DialButton(country: booking.dial) { showDial = true }))
            }
            ReachCard(selection: booking.binding(\.reach))
        }
    }

    func next(_ proxy: ScrollViewProxy) {
        showErrors = Prototype.requireFields
        let checks: [(F, String?)] = [(.name, nameError), (.email, emailError), (.mobile, mobileError)]
        if let first = checks.first(where: { $0.1 != nil })?.0 {
            Haptics.error()
            withAnimation { proxy.scrollTo("details", anchor: .top) }
            focus = first
            return
        }
        focus = nil
        if edit { dismiss() } else { nav.push(.passport(edit: false)) }
    }
}

