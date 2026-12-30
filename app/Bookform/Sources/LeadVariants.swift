import SwiftUI

// MARK: - Lead form in the chosen direction

struct LeadFormRouter: View {
    @Environment(Look.self) var look

    var body: some View {
        Group {
            switch look.direction {
            case .pinned: PinnedLeadView()
            default: SinglePageLead(style: look.direction)
            }
        }
        .id(look.direction)
    }
}

/// After Confirm, the enquiry is sent and the bookform opens next, with their details carried over.
enum LeadHandoff {
    /// Final design: the pop-up itself becomes the room page. With Reduce Motion it slides away instead, as before.
    static var grows: Bool { Look.shared.direction.isFinal && !UIAccessibility.isReduceMotionEnabled }
    static func toBookform(name: String, email: String, mobile: String, dial: Country, reach: Set<String>,
                           booking: Booking, nav: Nav, toast: ToastCenter) {
        // v19: Change on Check and pay opens this sheet again. Save the edit and stay on Check and pay.
        if nav.isV19, nav.sheetStep != nil {
            booking.fullName = name
            booking.email = email
            booking.mobile = mobile
            booking.dial = dial
            booking.reach = reach
            nav.enquirySheet = false
            nav.tick(0)
            // In the final design the row itself shows the change, as it does after every other page.
            if !Look.shared.direction.isFinal { toast.show("Details updated", icon: "checkmark.circle.fill") }
            return
        }
        booking.fullName = name
        booking.email = email
        booking.mobile = mobile
        booking.dial = dial
        booking.reach = reach
        booking.pillsShown = 0
        // They just gave us these on the lead form, so the bookform skips "Your personal details".
        nav.detailsCarried = true
        if grows {
            nav.growIntoBookform()
            return
        }
        if nav.isV19 {
            // One motion: the room step gets ready behind the enquiry sheet, then that sheet slides down to show it.
            nav.openSheet(at: 1, inPlace: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { nav.enquirySheet = false }
            return
        }
        nav.enquirySheet = false
        nav.path = []
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            nav.openSheet(at: 2)
            toast.show("Enquiry sent. Your details are saved", icon: "checkmark.circle.fill")
        }
    }
}

// MARK: - v15 clipboard · v16 ID card · v17 stay card (one page, same fields)

struct SinglePageLead: View {
    let style: Direction
    /// With the keys up, this much of the enquiry sheet is behind them. Submit moves up by it, and the form scrolls by it.
    var under: CGFloat = 0
    /// True while the form is scrolled, so pulling it back down doesn't pull the sheet down too.
    var scrolled: Binding<Bool> = .constant(false)
    @Environment(Look.self) var look
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: PinnedLeadView.LeadField?

    // Today's lead form fields, unchanged
    @State var name = ""
    /// v19 asks for first and last name separately; `name` holds the first name there.
    @State var lastName = ""
    @State var email = ""
    @State var mobile = ""
    @State var dial = Countries.india
    @State var reach: Set<String> = []
    /// Today's "Got questions?" box: optional, up to 150 characters.
    @State var question = ""
    @State var guide = FormGuide()

    @State var emailError: String?
    /// Submit found something missing: every field that is wrong says so until it is right, as today.
    @State var tried = false
    /// Today's form takes a full name of two letters or more, so a last name isn't a must: some students only have one.
    var nameMiss: String? { tried ? LiveRules.name(name) : nil }
    var emailMiss: String? { tried ? LiveRules.email(email) : nil }
    var mobileMiss: String? { tried ? LiveRules.phone(mobile) : nil }
    @State var showDial = false
    /// Their own details as they were when the sheet came up.
    @State var was: (name: String, email: String, mobile: String, dial: Country)?
    @State var editingStay = false
    @State var sending = false
    /// Sheet version: the button itself says the enquiry went, so no message has to pop up over the next step.
    @State var sent = false
    @State var showGuarantee = false
    /// v19: the sheet is only as tall as the form and the Submit area, as in Figma.
    @State var pageHeight: CGFloat = 0
    /// The form without anything wrong in it. What is wrong adds a line each, so the sheet knows where it is going the
    /// moment they open, and moves with them instead of after them.
    @State var restHeight: CGFloat = 0
    var formHeight: CGFloat {
        tried ? restHeight + CGFloat([nameMiss, emailMiss, mobileMiss].compactMap { $0 }.count) * V19ErrorLine.height : pageHeight
    }
    @State var footerHeight: CGFloat = 0
    /// Submit's own area under the form: 8, 48, 6. It never scrolls.
    static let footer: CGFloat = 8 + 48 + 6
    /// How much of the sheet shows over the keys: from the heading to the end of "Best way to reach you". Scrolled to
    /// the end with a question open, the same height starts cleanly between the names and the email.
    static let typing: CGFloat = 24 + 68 + 32 + 272 + 16 + 17 + 2 + footer
    /// Three lines' worth of room for a question.
    static let askRoom: CGFloat = 40
    /// They're typing a question: its box opens, and what follows makes way.
    @State var asking = false
    var grow: CGFloat { asking ? Self.askRoom : 0 }
    @State var place = ScrollPosition(edge: .top)
    /// Extra length at the end of the form, so its last line can come up from behind the keys.
    @State var tail: CGFloat = 0
    @State var spot = FormSpot()
    /// While the form goes somewhere by itself. The scroll is there at once and this carries the page the visible way,
    /// so it moves on the same clock as the sheet, the keys and the question box.
    @State var slide: CGFloat = 0
    /// There is more of the form under Submit.
    @State var more = false

    var nameValid: Bool { name.trimmingCharacters(in: .whitespaces).count >= 2 }
    /// Their own details, opened again: something is different from what it was when the sheet came up.
    var changed: Bool {
        guard let was else { return false }
        return fullName != was.name || email != was.email || mobile != was.mobile || dial != was.dial
    }
    var fullName: String {
        style == .sheet ? "\(name) \(lastName)".trimmingCharacters(in: .whitespaces) : name
    }
    var emailValid: Bool { Validate.email(email) }
    /// Opened from Check your details to change something, not to send an enquiry.
    var saves: Bool { style == .sheet && nav.sheetStep != nil && !sent }

    var body: some View {
        ZStack {
            if style.onBlue { BlueprintBackground() } else { Color.white.ignoresSafeArea() }
            VStack(spacing: 0) {
                if style.onBlue {
                    GlassNav(back: { focus = nil; dismiss() }, edit: { focus = nil; editingStay = true })
                } else if style != .sheet {
                    WhiteBackNav { focus = nil; dismiss() }
                }
                ScrollView {
                    VStack(spacing: 0) {
                        page.onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in
                            pageHeight = h
                            if !tried { restHeight = h }
                        }
                        Color.clear.frame(height: tail)
                    }
                    .modifier(FormSlide(y: slide, spot: spot))
                }
                    .scrollPosition($place)
                    .scrollDismissesKeyboard(.interactively)
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollIndicators(.hidden)
                    .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, y in
                        spot.y = y
                        look(at: y)
                    }
                    .onChange(of: under) { _, now in
                        spot.keysGone = now == 0
                        spot.still = .now + 0.5
                        settle(EnquirySheetHost.keys)
                    }
            }
        }
        .overlay(alignment: .top) {
            if saves { Capsule().fill(Color(hex: 0xD9DCE1)).frame(width: 36, height: 4).padding(.top, 8).accessibilityHidden(true) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            confirmBar.onGeometryChange(for: CGFloat.self) { $0.size.height } action: { footerHeight = $0 }
        }
        .preference(key: SheetContentHeight.self, value: formHeight + (saves ? footerHeight : Self.footer))
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showDial) { DialSheet(selection: $dial) }
        .sheet(isPresented: $editingStay) { EditStaySheet() }
        .sheet(isPresented: $showGuarantee) {
            AmberGuaranteeSheet()
                .presentationDetents([.height(460)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(24)
                .presentationBackground(Color.white)
        }
        .onChange(of: email) { _, _ in if emailError != nil { withAnimation(LeadMotion.field) { emailError = nil } } }
        .onAppear {
            if saves {
                // Opened from Check your details: it starts with what they gave us.
                let parts = booking.fullName.split(separator: " ", maxSplits: 1).map(String.init)
                name = parts.first ?? ""; lastName = parts.count > 1 ? parts[1] : ""
                email = booking.email; mobile = booking.mobile; dial = booking.dial; reach = booking.reach
                was = (fullName, email, mobile, dial)
            } else if ProcessInfo.processInfo.arguments.contains("-fillLead") {
                if style == .sheet { name = "Priya"; lastName = "Sharma" } else { name = "Priya Sharma" }
                email = "priya.sharma@gmail.com"; mobile = "9876543210"; reach = ["WhatsApp"]
            }
        }
    }

    @ViewBuilder var page: some View {
        switch style {
        case .clipboard:
            ClipboardSurface {
                VStack(alignment: .leading, spacing: 24) {
                    LeadHeadingRow()
                    fields
                }
                .padding(.horizontal, 16)
                .padding(.top, 24)
                .padding(.bottom, 20)
            }
            // As in Figma: the board runs almost edge to edge, so the paper gets the width.
            .padding(.horizontal, 8)
            .padding(.top, 12)
            .padding(.bottom, 16)
        case .sheet:
            // Figma "1 · Enquiry form": a pop-up like Pay by card. Heading, one card of fields, how to reach them.
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(saves ? "Your personal details" : "\(Prototype.property)’s a great pick")
                        .font(.sauce(size: 18, weight: .bold)).foregroundStyle(V19.heading)
                        // A long property name runs on to a second line, 130% apart as in Figma.
                        .sauceLines(exactly: saves ? Sauce.line(18) : 23)
                        .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: saves ? Sauce.line(18) : 23, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)
                    if !saves {
                        Text("Fill in the details and an Amber expert will contact you.")
                            .font(.sauce(size: 12)).foregroundStyle(V19.value)
                            .lineLimit(1).minimumScaleFactor(0.85)
                            .frame(height: Sauce.line(12))
                    }
                }
                // On the enquiry form the heading stands 32 above the fields.
                .padding(.bottom, saves ? 0 : 8)
                singleFields
                // Only the enquiry asks how to reach them. Changing their details later is just the details.
                if !saves {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Best way to reach you").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                                .frame(height: Sauce.line(14))
                            ReachRow(selection: $reach)
                        }
                        TrustpilotLine()
                    }
                    // 16 under the last field, like the fields themselves.
                    .padding(.top, -8)
                    // The question box opens over this space, so these two slide down with it.
                    .offset(y: grow)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, saves ? 28 : 24)
            // With Submit's own 8 above it, Trustpilot sits 12 over the button.
            .padding(.bottom, saves ? 12 : 4)
        default:
            VStack(alignment: .leading, spacing: 24) {
                GuaranteeStayCard()
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(Prototype.property)’s a great pick\nWe’ll take it from here")
                        .font(.sauce(size: 20, weight: .bold)).foregroundStyle(V19.heading)
                    Text("Fill in the details and an Amber expert will contact you.")
                        .font(.sauce(size: 14)).foregroundStyle(LeadTheme.grey)
                }
                fields
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
    }

    /// The enquiry pop-up: every field in a box of its own, with one outline that glides between them.
    var singleFields: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                V19Single(error: nameMiss) {
                    FieldBox(label: "First name", text: $name, focus: $focus, id: .name,
                             contentType: .givenName, caps: .words, submit: .next) { focus = .lastName }
                }
                V19Single {
                    FieldBox(label: "Last name", text: $lastName, focus: $focus, id: .lastName,
                             contentType: .familyName, caps: .words, submit: .next) { focus = .email }
                }
            }
            V19Single(error: emailMiss) {
                FieldBox(label: "Email", text: $email, focus: $focus, id: .email,
                         keyboard: .emailAddress, contentType: .emailAddress, caps: .never, autocorrect: false,
                         submit: .next) { focus = .mobile }
            }
            V19PhoneRow(country: dial, error: mobileMiss) { showDial = true } number: {
                FieldBox(label: "Mobile number", text: Fmt.phoneBinding($mobile, dial: dial.dial), focus: $focus, id: .mobile,
                         keyboard: .phonePad, contentType: .telephoneNumber, caps: .never, autocorrect: false)
            }
            // Changing contact details from Check your details isn't an enquiry, so no question there.
            if !saves { QuestionBox(text: $question, focus: $focus, grow: grow) }
        }
        .modifier(V19RingLayer())
        .environment(guide)
        .environment(\.v19Final, true)
        .environment(\.v19OnePage, true)
        .environment(\.v19RowHeight, V19.fieldHeight)
        .environment(\.inBookSheet, true)
        .onChange(of: focus) { _, f in
            // The question box draws its own outline, because it grows. The gliding one lets go for it.
            if f == .question { guide.drop() } else if f != nil { guide.ring("lead") }
            if asking != (f == .question) {
                withAnimation(PassportLine.move) { asking = f == .question }
            }
            // Closing the keys brings the form back by itself, unless they have gone already.
            if f != nil || under == 0 { settle(f == nil ? EnquirySheetHost.keys : PassportLine.move) }
        }
    }

    /// Where the form should be now. A question sits at the end of the form, so the page goes there and the contact
    /// choices show under it; the names are at the top; everything else stays put unless the page got shorter.
    func settle(_ move: Animation) {
        guard style == .sheet else { return }
        spot.turn += 1
        let turn = spot.turn
        // The spare length goes once nothing is moving any more.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            if turn == spot.turn, tail > under + grow { tail = under + grow }
        }
        // Tapped before the keys are up: they call this again on their way, and then it all moves together.
        // With a keyboard plugged in there are no keys to wait for.
        if under == 0, focus != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                if turn == spot.turn, focus == .question { go(to: under + grow, move) }
            }
            return
        }
        let end = under + grow
        var goal = min(spot.y, end)
        if focus == .question { goal = end }
        else if focus == .name || focus == .lastName || under == 0 { goal = 0 }
        go(to: goal, move)
        look(at: goal)
    }

    func go(to goal: CGFloat, _ move: Animation) {
        guard abs(spot.y - goal) > 0.5 || goal != spot.goal else { return }
        spot.goal = goal
        var still = Transaction()
        still.disablesAnimations = true
        // First the page gets the length to go there, then it is there but drawn where it was, then it slides.
        if goal > tail { withTransaction(still) { tail = goal } }
        let turn = spot.turn
        DispatchQueue.main.async {
            // They tapped something else meanwhile: only the newest place counts.
            guard turn == spot.turn else { return }
            // Plus whatever was left of a move still going on, so it never jumps.
            let gap = goal - spot.y + spot.slid
            withTransaction(still) { place.scrollTo(y: goal); slide = gap }
            DispatchQueue.main.async { withAnimation(move) { slide = 0 } }
        }
    }

    func look(at y: CGFloat) {
        guard style == .sheet else { return }
        let below = under > 0 && under + grow - y > 2
        if more != below { withAnimation(.easeOut(duration: 0.18)) { more = below } }
        if scrolled.wrappedValue != (y > 1) { scrolled.wrappedValue = y > 1 }
    }

    func submitEmail() {
        if !email.isEmpty && !emailValid {
            withAnimation(LeadMotion.field) { emailError = "Check this email, it looks incomplete" }
        } else { focus = .mobile }
    }

    var fields: some View {
        VStack(alignment: .leading, spacing: 16) {
            boxFields
            VStack(alignment: .leading, spacing: 8) {
                Text("Best way to reach you").font(.sauce(size: 14, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                ReachChips(selection: $reach)
            }
        }
    }

    @ViewBuilder var boxFields: some View {
            FloatField(label: "Full name", text: $name, focus: $focus, id: .name,
                       contentType: .name, caps: .words, submit: .next,
                       valid: nameValid && focus != .name, tick: false) { focus = .email }
            FloatField(label: "Email", text: $email, focus: $focus, id: .email,
                       keyboard: .emailAddress, contentType: .emailAddress, caps: .never, autocorrect: false,
                       submit: .next, valid: emailValid, error: emailError) { submitEmail() }
            FloatField(label: "Mobile number", text: Fmt.phoneBinding($mobile, dial: dial.dial), focus: $focus, id: .mobile,
                       keyboard: .phonePad, contentType: .telephoneNumber, caps: .never, autocorrect: false,
                       valid: Validate.mobileTick(mobile),
                       leading: AnyView(DialButton(country: dial) { showDial = true }))
    }

    @ViewBuilder var confirmBar: some View {
        switch style {
        case .clipboard: guaranteeBar
        case .sheet: sheetFooter
        default: plainConfirmBar
        }
    }

    /// v15: a full-width panel. The Amber Guarantee band on top opens its sheet; then the price and Confirm.
    var guaranteeBar: some View {
        VStack(spacing: 0) {
            Button { Haptics.tap(); focus = nil; showGuarantee = true } label: {
                HStack(spacing: 10) {
                    Image("GuaranteeWordmark").resizable().scaledToFit().frame(height: 24)
                    Rectangle().fill(Color(hex: 0xE7CFA9)).frame(width: 1, height: 16)
                    Text("Lowest price · Verified · 24/7 help")
                        .font(.sauce(size: 14, weight: .medium)).foregroundStyle(LeadTheme.guaranteeBrown)
                        .lineLimit(1).minimumScaleFactor(0.85)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold))
                        .foregroundStyle(LeadTheme.guaranteeBrown)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10).padding(.horizontal, 16)
                .background(LinearGradient(colors: [Color(hex: 0xFFF7EC), Color(hex: 0xFBEAD3)],
                                           startPoint: .leading, endPoint: .trailing))
            }
            .buttonStyle(PressStyle())
            HStack(spacing: 16) {
                (Text(booking.weekly).font(.sauce(size: 18, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                 + Text("/week").font(.sauce(size: 14)).foregroundStyle(LeadTheme.grey))
                Spacer(minLength: 0)
                PrimaryButton(title: "Confirm", loading: sending) { confirm() }
                    .environment(\.v10Look, true)
                    .frame(width: 176)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 4)
        }
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous))
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                .fill(Color.white)
                .shadow(color: LeadTheme.navy.opacity(0.18), radius: 20, y: -4)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    var plainConfirmBar: some View {
        PrimaryButton(title: "Confirm", loading: sending) { confirm() }
            .environment(\.v10Look, true)
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 6)
            .background {
                if style == .clipboard {
                    UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: LeadTheme.navy.opacity(0.18), radius: 16, y: -2)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    Color.white.ignoresSafeArea(edges: .bottom)
                }
            }
    }

    /// The enquiry pop-up: Trustpilot's score on a quiet line, then Submit. No price; that comes with the bookform.
    var sheetFooter: some View {
        PrimaryButton(title: sent ? "Enquiry sent" : (saves ? "Update" : "Submit"),
                      leadingIcon: sent && LeadHandoff.grows ? "checkmark" : nil, loading: sending,
                      oneAtATime: style == .sheet && LeadHandoff.grows, off: saves && !changed) { confirm() }
            .allowsHitTesting(!sent)
            // LeadGrowButton takes over from exactly here.
            .modifier(GrowSwap(shows: { $0 != .grown }))
            .environment(\.v10Look, true)
            .padding(.horizontal, 16)
            .padding(.top, saves ? 12 : 8)
            .padding(.bottom, saves ? 8 : 6)
            // The same soft edge as the bookform's bar, only while there is more of the form under it.
            .background { Color.white.shadow(color: V19.trayShadow.opacity(more ? 0.18 : 0), radius: 2, y: -1) }
            .offset(y: -under)
    }

    func confirm() {
        focus = nil
        if style == .sheet, Prototype.requireFields,
           LiveRules.name(name) ?? LiveRules.email(email) ?? LiveRules.phone(mobile) != nil {
            tried = true
            Haptics.error()
            return
        }
        if saves {
            // Nothing to send, so nothing to wait for: the sheet drops and the row already has the new details.
            Haptics.success()
            LeadHandoff.toBookform(name: fullName, email: email, mobile: mobile, dial: dial, reach: reach,
                                   booking: booking, nav: nav, toast: toast)
            return
        }
        sending = true
        let grows = style == .sheet && LeadHandoff.grows
        DispatchQueue.main.asyncAfter(deadline: .now() + (grows ? 0.6 : 0.9)) {
            // Sent with the keys up: the pop-up comes to rest first. Building the page on the way down would stop it halfway.
            whenStill {
                Haptics.success()
                let first = style == .sheet
                withAnimation(.easeOut(duration: 0.2)) {
                    sending = false
                    sent = first
                }
                // Growing: once the word has changed the page is built, unseen, while the button says it was sent.
                DispatchQueue.main.asyncAfter(deadline: .now() + (grows ? 0.3 : (first ? 0.6 : 0))) {
                    LeadHandoff.toBookform(name: fullName, email: email, mobile: mobile, dial: dial, reach: reach,
                                           booking: booking, nav: nav, toast: toast)
                }
            }
        }
    }

    /// Now, if the pop-up is at rest. Otherwise as soon as it is, and after two seconds in any case.
    func whenStill(tries: Int = 40, _ go: @escaping () -> Void) {
        if tries == 0 || spot.keysGone && spot.still <= .now { go(); return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { whenStill(tries: tries - 1, go) }
    }
}

/// Where the enquiry form is scrolled to. Kept outside the view's state, so scrolling never draws the form again.
final class FormSpot {
    var y: CGFloat = 0
    /// Where it was last sent, and how far off that it is drawn right now.
    var goal: CGFloat = 0
    var slid: CGFloat = 0
    var turn = 0
    /// The pop-up is down again, and when it stops moving.
    var keysGone = true
    var still = Date.distantPast
}

/// Moves the form, and keeps note of where it is on the way.
struct FormSlide: ViewModifier, Animatable {
    var y: CGFloat
    let spot: FormSpot
    var animatableData: CGFloat { get { y } set { y = newValue } }
    func body(content: Content) -> some View {
        let _ = (spot.slid = y)
        content.offset(y: y)
    }
}

/// "Got questions?" from today's enquiry form. One line at rest; it opens up when they type in it.
struct QuestionBox: View {
    @Binding var text: String
    var focus: FocusState<PinnedLeadView.LeadField?>.Binding
    let grow: CGFloat
    static let limit = 150
    var on: Bool { focus.wrappedValue == .question }
    /// Not typing: what they wrote shows on one line, with dots if there is more.
    var rests: Bool { !on && !text.isEmpty }

    var body: some View {
        Color.clear.frame(height: V19.fieldHeight).overlay(alignment: .top) {
            ZStack(alignment: .topLeading) {
                TextField("", text: $text, prompt: Text(""), axis: .vertical)
                    .lineLimit(grow >= 40 ? 2 : 1)
                    .tint(Theme.v10Ink)
                    .submitLabel(.done)
                    .focused(focus, equals: .question)
                    .accessibilityLabel("Got questions?")
                    .accessibilityHint("Optional, up to 150 characters")
                    // Never fully clear: iOS won't move the cursor into a field it can't see.
                    .opacity(rests ? 0.011 : 1)
                Text(text).lineLimit(1).opacity(rests ? 1 : 0).accessibilityHidden(true).allowsHitTesting(false)
            }
            .font(.sauce(size: 16)).foregroundStyle(V19.ink)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .edgeName("Got questions?", up: on || !text.isEmpty, in: true)
            .padding(.horizontal, 16)
            .padding(.top, (V19.fieldHeight - 20) / 2)
            .frame(height: V19.fieldHeight + grow, alignment: .top)
            .overlay(alignment: .bottomTrailing) {
                Text("\(text.count)/\(Self.limit)").font(.sauce(size: 12)).foregroundStyle(V19.grey).monospacedDigit()
                    .padding(.trailing, 16).padding(.bottom, 10)
                    .opacity(grow >= 40 ? 1 : 0)
                    .animation(grow >= 40 ? .easeOut(duration: 0.2).delay(0.16) : .easeOut(duration: 0.1), value: grow >= 40)
                    .accessibilityHidden(true)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .edgeFrame(on: on)
            .contentShape(Rectangle())
            .onTapGesture { focus.wrappedValue = .question }
        }
        .onChange(of: text) { _, t in
            // Return closes the keys; anything past 150 isn't kept.
            if t.contains("\n") { text = String(t.filter { $0 != "\n" }.prefix(Self.limit)); focus.wrappedValue = nil }
            else if t.count > Self.limit { text = String(t.prefix(Self.limit)) }
        }
    }
}

// MARK: - Shared pieces

/// Blueprint top bar: a frosted back button and the stay in a frosted pill, with a quiet Edit.
struct GlassNav: View {
    @Environment(Booking.self) var booking
    let back: () -> Void
    let edit: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button { Haptics.tap(); back() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 56, height: 56)
                    .background(Color.white.opacity(0.14), in: Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.22), lineWidth: 1))
                    .contentShape(Circle())
            }
            .buttonStyle(PressStyle())
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(booking.room) · \(booking.weekly)/week").font(.sauce(size: 16, weight: .semibold))
                    Text("\(booking.moveIn) – \(booking.moveOut) · \(booking.weeks) weeks").font(.sauce(size: 12)).opacity(0.72)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Button { Haptics.tap(); edit() } label: {
                    Text("Edit").font(.sauce(size: 13, weight: .semibold))
                        .padding(.horizontal, 12)
                        .frame(height: 28)
                        .background(Color.white.opacity(0.14), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(PressStyle())
            }
            .padding(.leading, 20)
            .padding(.trailing, 10)
            .frame(height: 56)
            .background(Color.white.opacity(0.14), in: Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 1))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 4)
    }
}

/// v17's top bar: just a round back button.
/// v19: how tall the enquiry sheet's content is (the form plus the Submit area), so the sheet can hug it.
struct SheetContentHeight: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// v19, as in Figma: the property page dims, and a white sheet with rounded top corners rises from the
/// bottom edge, only as tall as the form. It stays above the keyboard; swipe down or tap the dim to close.
struct EnquirySheetHost: View {
    @Environment(Nav.self) var nav
    @State var contentHeight: CGFloat = 0
    /// Only a line or three more or less, so the sheet takes the same move as those lines.
    @State var grows = false
    @State var drag: CGFloat = 0
    /// How far the keys reach up from the home-bar area. The sheet follows this alone, both ways.
    @State var lift: CGFloat = 0
    @State var scrolled = false
    /// The drag under way, and whether it may move the sheet: not with the keys up, and not from a scrolled form.
    @State var dragFrom: CGPoint?
    @State var dragsSheet = false
    /// The keyboard's own curve, so the sheet and the keys move as one.
    static let keys = Animation.interpolatingSpring(mass: 3, stiffness: 1000, damping: 500)

    var body: some View {
        GeometryReader { geo in
            // The sheet sits on the home-bar area, or on the keys when they are up;
            // only its white background runs on underneath to the bottom edge.
            // Its height never changes with the keys: it only moves, so nothing is laid out again on the way.
            // What doesn't fit above the keys waits behind them, and the form scrolls to it.
            let full = contentHeight > 0 ? contentHeight : 600
            let height = min(full, geo.size.height - 8)
            // The last 4 go a touch into the clock's area, so an iPhone 16 shows the same as a taller phone.
            let room = geo.size.height - lift + 4
            let shift = lift > 0 && height > room ? height - min(room, SinglePageLead.typing) : 0
            // The way up when the pop-up becomes the room page.
            let grown = nav.growth == .grown
            let top = geo.frame(in: .global).maxY - height
            // The white goes a little past the top, so its slow last points never leave a line of photo there.
            let past: CGFloat = 24
            ZStack(alignment: .bottom) {
                if nav.enquirySheet {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture { close() }
                        .transition(.opacity)
                        .zIndex(0)
                    SinglePageLead(style: .sheet, under: shift, scrolled: $scrolled)
                        .onPreferenceChange(SheetContentHeight.self) { h in
                            guard h != contentHeight else { return }
                            grows = contentHeight > 0 && abs(h - contentHeight) < 70
                            contentHeight = h
                        }
                        .frame(height: height)
                        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous))
                        // The form clears first; the white stays and carries the page up.
                        .opacity(grown ? 0 : 1)
                        .animation(.easeOut(duration: 0.14), value: grown)
                        // Without this the words follow their fade's timing and run ahead of the white.
                        .geometryGroup()
                        .background(alignment: .top) {
                            Color.white
                            .clipShape(UnevenRoundedRectangle(topLeadingRadius: grown ? 0 : 24, topTrailingRadius: grown ? 0 : 24, style: .continuous))
                            .shadow(color: .black.opacity(0.12), radius: 12, y: -4)
                            // White behind the keys' round corners too.
                            // Always more white below the screen's edge than it needs on the way up.
                            .padding(.bottom, -lift - 120 - (grown ? top : 0))
                            .ignoresSafeArea(edges: .bottom)
                        }
                        .accessibilityAction(.escape) { close() }
                        .crossAbove(nav.growth == .off && geo.size.height - height + shift - lift >= SheetCross.room - 8, close: close)
                        .offset(y: drag + shift - lift - (grown ? top + past : 0))
                        .animation(LeadGrowButton.up, value: grown)
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 12)
                                .onChanged { v in
                                    if dragFrom != v.startLocation { dragFrom = v.startLocation; dragsSheet = lift == 0 && !scrolled }
                                    if nav.growth == .off && dragsSheet { drag = max(v.translation.height, 0) }
                                }
                                .onEnded { v in
                                    dragFrom = nil
                                    guard dragsSheet else {
                                        // Pulled down from the top while typing: the keys go first, the sheet stays.
                                        if lift > 0 && !scrolled && v.translation.height > 60 { hideKeys() }
                                        return
                                    }
                                    if v.translation.height > 120 || v.predictedEndTranslation.height > 260 { close() }
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { drag = 0 }
                                }
                        )
                        // Goes past the home-bar area too, so no sliver of the sheet waits at the bottom edge.
                        .transition(.offset(y: height + V19.safeBottom + 24 + SheetCross.room))
                        // Said out loud, so the dim never lands on top of the sheet while they both leave.
                        .zIndex(1)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
            // On its way out it no longer takes taps, so the page behind answers at once.
            .allowsHitTesting(nav.enquirySheet)
            .onChange(of: top, initial: true) { _, t in nav.growFrom = t }
            .animation(.spring(response: 0.42, dampingFraction: 0.9), value: nav.enquirySheet)
            .animation(grows ? V19ErrorLine.move : .spring(response: 0.35, dampingFraction: 0.9), value: contentHeight)
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
                guard nav.enquirySheet, let keys = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
                withAnimation(Self.keys) { lift = max(keys.height - V19.safeBottom, 0) }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(Self.keys) { lift = 0 }
            }
        }
        // The system would move the sheet on its own clock; the lift above does it instead.
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    func close() {
        guard nav.growth == .off else { return }
        hideKeys()
        nav.enquirySheet = false
    }

    func hideKeys() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// The bookform and the enquiry pop-up over the property page. While the pop-up grows into the room page, the page is
/// drawn over it and one button runs across both. A view of its own, so the property page isn't worked out again then.
struct BookLayers: View {
    @Environment(Nav.self) var nav
    var body: some View {
        ZStack {
            V19BookFlow().zIndex(nav.growth == .off ? 1 : 2)
            EnquirySheetHost().zIndex(nav.growth == .off ? 2 : 1)
            EditSheetHost().zIndex(2)
            LeadGrowButton().zIndex(3)
        }
    }
}

/// There or not, with no fade: for the two buttons LeadGrowButton stands in for.
struct GrowSwap: ViewModifier {
    @Environment(Nav.self) var nav
    let shows: (Nav.Growth) -> Bool
    func body(content: Content) -> some View {
        content.opacity(shows(nav.growth) ? 1 : 0).animation(nil, value: nav.growth)
    }
}

/// The page's part: unseen while the button says the enquiry was sent, then it fades in and, if it rises, travels with the pop-up.
struct GrowIn: ViewModifier {
    @Environment(Nav.self) var nav
    let fade: Animation
    var rises = false
    func body(content: Content) -> some View {
        let hidden = nav.growth == .waiting
        content
            .opacity(hidden ? 0 : 1)
            .animation(hidden ? nil : fade, value: hidden)
            .geometryGroup()
            .offset(y: hidden && rises ? nav.growFrom : 0)
            .animation(hidden ? nil : LeadGrowButton.up, value: hidden)
    }
}

/// The page's white. While the pop-up grows into the page, the pop-up's own white is the paper.
struct GrowPaper: View {
    @Environment(Nav.self) var nav
    var body: some View { Color.white.opacity(nav.growth == .off ? 1 : 0).ignoresSafeArea() }
}

/// One button all the way: Submit, now saying "Enquiry sent", closes in to where Next belongs and changes its word.
/// It starts exactly on the pop-up's button and ends exactly on the page's.
struct LeadGrowButton: View {
    /// The pop-up, the page and the button all move on this: quick off, long settle, no bounce.
    static let up = Animation.smooth(duration: 0.5)
    @Environment(Nav.self) var nav

    var body: some View {
        if nav.growth != .off {
            let on = nav.growth == .grown
            ZStack(alignment: .bottomTrailing) {
                Color.clear
                ZStack {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark").font(.system(size: 14, weight: .semibold))
                        Text("Enquiry sent")
                    }
                    .fixedSize()
                    .opacity(on ? 0 : 1)
                    .animation(.easeOut(duration: 0.1), value: on)
                    // The words fade on their own time but stay in the middle of the button.
                    .geometryGroup()
                    Text("Next")
                        .opacity(on ? 1 : 0)
                        .animation(.easeOut(duration: 0.2).delay(0.1), value: on)
                        .geometryGroup()
                }
                .font(.sauce(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: on ? 152 : UIScreen.main.bounds.width - 32, height: 48)
                .background(V19.cta, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(.trailing, 16)
                .padding(.bottom, on ? 12 : 6)
                .animation(Self.up, value: on)
            }
            .opacity(on ? 1 : 0)
            .animation(nil, value: on)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

/// v19: a quiet close button at the top left of the sheet (the system grabber sits above it).
struct SheetCloseBar: View {
    let close: () -> Void
    var body: some View {
        HStack {
            Button { Haptics.tap(); close() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(LeadTheme.ink)
                    .frame(width: 32, height: 32)
                    .background(Color(hex: 0xF7F7F7), in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Close")
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 4)
    }
}

/// The property's rating the way the Amber app shows it (Figma "bf rating"): the score in a green badge
/// with a square top-right corner, then the label over the number of reviews.
struct RatingBadge: View {
    var body: some View {
        HStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("5.0").font(.sauce(size: 16, weight: .bold))
                Text("/5").font(.sauce(size: 12, weight: .semibold)).opacity(0.7)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .frame(height: 28)
            .background(Color(hex: 0x0E9F6E), in: UnevenRoundedRectangle(
                topLeadingRadius: 14, bottomLeadingRadius: 14, bottomTrailingRadius: 8, topTrailingRadius: 0))
            VStack(alignment: .leading, spacing: 0) {
                Text("Excellent Stay").font(.sauce(size: 12, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                    .frame(height: 16)
                Text("(1 Review)").font(.sauce(size: 12)).foregroundStyle(LeadTheme.grey)
                    .frame(height: 16)
            }
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rated 5.0 out of 5, Excellent Stay, 1 review")
    }
}

/// Just the score, small, for beside a room's name (Figma "bf rating small").
struct RatingChip: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("5.0").font(.sauce(size: 12, weight: .bold))
            Text("/5").font(.sauce(size: 10, weight: .semibold)).opacity(0.7)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 6)
        .frame(height: 20)
        .background(Color(hex: 0x0E9F6E), in: UnevenRoundedRectangle(
            topLeadingRadius: 10, bottomLeadingRadius: 10, bottomTrailingRadius: 6, topTrailingRadius: 0))
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rated 5.0 out of 5")
    }
}

/// v19: the stay as one row: room photo, room, place, and the rating.
struct SheetListingRow: View {
    @Environment(Booking.self) var booking
    var body: some View {
        HStack(spacing: 12) {
            Image(booking.roomImage).resizable().scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(Prototype.property).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                HStack(spacing: 4) {
                    Image("MapPin").resizable().frame(width: 12, height: 12)
                    Text("London, England").font(.sauce(size: 12)).lineLimit(1)
                }
                .foregroundStyle(LeadTheme.grey)
            }
            Spacer(minLength: 0)
            // After the fields, the rating is the next thing the eye should land on.
            RatingBadge()
        }
    }
}

struct WhiteBackNav: View {
    let back: () -> Void
    var body: some View {
        HStack {
            Button { Haptics.tap(); back() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(LeadTheme.ink)
                    .frame(width: 40, height: 40)
                    .background(Color.white, in: Circle())
                    .overlay(Circle().strokeBorder(Color(hex: 0xE5E7EB), lineWidth: 1))
                    .contentShape(Circle())
            }
            .buttonStyle(PressStyle())
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 4)
    }
}

/// Heading and subtext on the left; the property's rating on the right, its top on the heading's top
/// and its label on the subtext's baseline.
struct LeadHeadingRow: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(Prototype.property)’s a great pick\nWe’ll take it from here")
                    .font(.sauce(size: 18, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Fill in the details and an Amber expert will contact you.")
                    .font(.sauce(size: 12)).foregroundStyle(LeadTheme.grey)
                    .lineLimit(1).minimumScaleFactor(0.85)
            }
            Spacer(minLength: 0)
            Rectangle().fill(LeadTheme.hair).frame(width: 1)
            VStack(spacing: 0) {
                HStack(spacing: 2) {
                    Image(systemName: "laurel.leading").font(.system(size: 20))
                    Text("5.0").font(.sauce(size: 24, weight: .bold))
                    Image(systemName: "laurel.trailing").font(.system(size: 20))
                }
                .foregroundStyle(LeadTheme.ink)
                Spacer(minLength: 4)
                Text("Excellent stay").font(.sauce(size: 12, weight: .medium)).foregroundStyle(LeadTheme.grey)
            }
            .fixedSize(horizontal: true, vertical: false)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Trustpilot's logo with the score and the number of reviews, centred over Submit.
struct TrustpilotLine: View {
    var body: some View {
        HStack(spacing: 6) {
            Image("TrustpilotLogo").resizable().scaledToFit().frame(height: 16)
            Text("4.7 · 11,478 reviews").font(.sauce(size: 14)).foregroundStyle(LeadTheme.grey)
        }
        .frame(height: 20)
        .fixedSize()
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trustpilot. Rated 4.7 out of 5 from 11,478 reviews.")
    }
}

/// The enquiry pop-up's choices: one card split in three, like the fields above it. A circle to tick says it is a choice, not a call.
struct ReachRow: View {
    @Binding var selection: Set<String>
    var body: some View {
        let options = ReachCard.options
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element) { i, option in
                let on = selection.contains(option)
                Button {
                    Haptics.tap()
                    if on { selection.remove(option) } else { selection.insert(option) }
                } label: {
                    HStack(spacing: 8) {
                        ReachCircle(on: on)
                        Text(option).font(.sauce(size: 14, weight: .medium)).foregroundStyle(LeadTheme.ink)
                            .lineLimit(1).fixedSize()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: V19.fieldHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
                .overlay(alignment: .leading) {
                    if i > 0 { Rectangle().fill(V19.softLine).frame(width: 1) }
                }
            }
        }
        .animation(.smooth(duration: 0.28), value: selection)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(V19.softBorder, lineWidth: 1))
    }
}

/// An empty circle, or the same outlined tick as in the fields, drawing itself. White inside, never filled.
struct ReachCircle: View {
    let on: Bool
    var body: some View {
        ZStack {
            Circle().strokeBorder(on ? LeadTheme.ok : Color(hex: 0x9CA3AF), lineWidth: 1.5)
            TickLine().trim(from: 0, to: on ? 1 : 0)
                .stroke(LeadTheme.ok, style: TickLine.pen)
                .opacity(on ? 1 : 0)
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
    }
}

struct ReachChips: View {
    @Binding var selection: Set<String>
    /// v19: pills that hug their content, all with the same padding, lined up on the fields' left edge.
    var pill = false
    var changed: () -> Void = {}

    var body: some View {
        if pill { pills } else { boxes }
    }

    var pills: some View {
        HStack(spacing: 8) {
            ForEach(ReachCard.options, id: \.self) { option in
                let on = selection.contains(option)
                Button {
                    Haptics.tap()
                    withAnimation(LeadMotion.field) {
                        if on { selection.remove(option) } else { selection.insert(option) }
                    }
                    changed()
                } label: {
                    HStack(spacing: 8) {
                        Image("Reach-\(option)").resizable().scaledToFit().frame(width: 20, height: 20)
                        Text(option).font(.sauce(size: 14, weight: .medium)).foregroundStyle(LeadTheme.ink)
                            .lineLimit(1).fixedSize()
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 16)
                    .frame(height: 44)
                    .background(on ? Color(hex: 0xF0FAF4) : Color.white, in: Capsule())
                    .overlay(Capsule().strokeBorder(on ? LeadTheme.ok : Color(hex: 0xC4C9D0), lineWidth: on ? 1.5 : 1))
                    .overlay(alignment: .topTrailing) {
                        if on {
                            // Outlined, not filled: white circle, green ring, green tick.
                            Image(systemName: "checkmark").font(.system(size: 9, weight: .heavy)).foregroundStyle(LeadTheme.ok)
                                .frame(width: 18, height: 18)
                                .background(Color.white, in: Circle())
                                .overlay(Circle().strokeBorder(LeadTheme.ok, lineWidth: 1.5))
                                .offset(x: 4, y: -4)
                                .transition(.scale(scale: 0.3).combined(with: .opacity))
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(on ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
    }

    var boxes: some View {
        HStack(spacing: 8) {
            ForEach(ReachCard.options, id: \.self) { option in
                let on = selection.contains(option)
                Button {
                    Haptics.tap()
                    withAnimation(LeadMotion.field) {
                        if on { selection.remove(option) } else { selection.insert(option) }
                    }
                    changed()
                } label: {
                    // The channel's own icon and its name; picked = soft green with a tick badge on the corner.
                    HStack(spacing: 6) {
                        Image("Reach-\(option)").resizable().scaledToFit().frame(width: 18, height: 18)
                        Text(option).font(.sauce(size: 14, weight: on ? .semibold : .medium)).foregroundStyle(LeadTheme.ink)
                            .lineLimit(1).minimumScaleFactor(0.85)
                    }
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(on ? Color(hex: 0xF0FAF4) : Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(on ? LeadTheme.ok : Color(hex: 0xD9DCE1), lineWidth: on ? 1.5 : 1))
                    .overlay(alignment: .topTrailing) {
                        if on {
                            Image(systemName: "checkmark").font(.system(size: 9, weight: .heavy)).foregroundStyle(.white)
                                .frame(width: 18, height: 18)
                                .background(LeadTheme.ok, in: Circle())
                                .overlay(Circle().strokeBorder(.white, lineWidth: 2).padding(-2))
                                .offset(x: 6, y: -6)
                                .transition(.scale(scale: 0.3).combined(with: .opacity))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

struct CheckBox: View {
    let on: Bool
    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .strokeBorder(on ? LeadTheme.ok : LeadTheme.rest, lineWidth: 1.5)
            .frame(width: 20, height: 20)
            .overlay {
                if on {
                    TickLine().stroke(LeadTheme.ok, style: TickLine.pen).frame(width: 18, height: 18)
                        .transition(.scale(scale: 0.3).combined(with: .opacity))
                }
            }
    }
}

/// Green ring with a green tick, for a field that's filled in and correct.
struct OutlinedTick: View {
    var body: some View {
        ZStack {
            Circle().strokeBorder(LeadTheme.ok, lineWidth: 1.5)
            TickLine().stroke(LeadTheme.ok, style: TickLine.pen)
        }
        .frame(width: 18, height: 18)
    }
}

/// The one tick line for an 18 pt circle. Fields and choices all use it, so no two ticks differ.
struct TickLine: Shape {
    static let pen = StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round)
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 5.35, y: 9.07))
        p.addLine(to: CGPoint(x: 7.62, y: 11.7))
        p.addLine(to: CGPoint(x: 7.82, y: 11.35))
        p.addCurve(to: CGPoint(x: 12.21, y: 6.6), control1: CGPoint(x: 8.91, y: 9.46), control2: CGPoint(x: 10.41, y: 7.83))
        p.addLine(to: CGPoint(x: 12.65, y: 6.3))
        return p
    }
}

// MARK: - v15 clipboard

/// A navy clipboard photo (stretched only through the paper, so the clip and edges stay true)
/// with a crisp white sheet on it and the metal clip on top.
struct ClipboardSurface<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .padding(EdgeInsets(top: 40, leading: 13, bottom: 15, trailing: 13))
            .background {
                Image("ClipboardBoard")
                    .resizable(capInsets: EdgeInsets(top: 46, leading: 14, bottom: 16, trailing: 14), resizingMode: .stretch)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: LeadTheme.navy.opacity(0.3), radius: 16, y: 12)
                    .shadow(color: LeadTheme.navy.opacity(0.14), radius: 2, y: 2)
            }
            .overlay(alignment: .top) {
                Image("ClipboardClip").offset(y: 3.7).allowsHitTesting(false)
            }
    }
}

// MARK: - v16 ID card (fills in live)

struct IDCard: View {
    struct Row: Identifiable {
        var id: String { key }
        let key: String
        let value: String
        var action: (() -> Void)? = nil
    }
    let rows: [Row]
    var compact = false

    var body: some View {
        HStack(spacing: compact ? 14 : 16) {
            Image("Avatar-flamingo").resizable().scaledToFill()
                .frame(width: compact ? 64 : 80, height: compact ? 64 : 80)
                .background(Color(hex: 0xFCD5DE))
                .clipShape(Circle())
            VStack(spacing: compact ? 2 : 4) {
                ForEach(rows) { row in line(row) }
            }
        }
        .padding(compact ? 16 : 20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: LeadTheme.navy.opacity(0.22), radius: 14, y: 10)
    }

    func line(_ row: Row) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            Text(row.key)
                .font(.sauce(size: 10, weight: .bold)).tracking(0.6)
                .foregroundStyle(LeadTheme.grey)
                .lineLimit(1)
                .fixedSize()
                .frame(width: 76, alignment: .leading)
                .padding(.bottom, 5)
            ZStack(alignment: .bottomLeading) {
                Line().stroke(LeadTheme.rest, style: StrokeStyle(lineWidth: 1, dash: [3, 3])).frame(height: 1)
                if !row.value.isEmpty {
                    Text(row.value)
                        .font(.custom("Noteworthy-Bold", size: compact ? 15 : 16))
                        .foregroundStyle(Color(hex: 0x1E2B4A))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.leading, 2)
                        .padding(.bottom, 1)
                        .transition(.opacity.combined(with: .offset(y: 5)))
                }
            }
            .frame(height: compact ? 22 : 24)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: row.value.isEmpty)
        }
        .contentShape(Rectangle())
        .onTapGesture { row.action?() }
    }
}

// MARK: - v17 stay card with Amber Guarantee

struct GuaranteeStayCard: View {
    @Environment(Booking.self) var booking
    @State var editing = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image("GuaranteeWordmark").resizable().scaledToFit().frame(width: 68, height: 28)
                Circle().fill(Color(hex: 0xC99A5B)).frame(width: 4, height: 4)
                Text("Lowest price · Verified · 24/7 help").font(.sauce(size: 12, weight: .medium)).foregroundStyle(Color(hex: 0x8A5A1F))
                    .lineLimit(1).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            HStack(spacing: 16) {
                Image(booking.roomImage).resizable().scaledToFill()
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white, lineWidth: 4))
                    .shadow(color: .black.opacity(0.16), radius: 6, y: 4)
                VStack(alignment: .leading, spacing: 4) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(booking.room).font(.sauce(size: 18, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                        Text(booking.propertyName).font(.sauce(size: 14)).foregroundStyle(LeadTheme.grey)
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "laurel.leading").font(.system(size: 12))
                        Text("5.0").font(.sauce(size: 12, weight: .semibold))
                        Image(systemName: "laurel.trailing").font(.system(size: 12))
                        Text("Excellent stay").font(.sauce(size: 12)).foregroundStyle(LeadTheme.grey).padding(.leading, 2)
                    }
                    .foregroundStyle(LeadTheme.ink)
                    Text("\(booking.weekly)/week").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                    HStack(spacing: 8) {
                        Text("\(booking.moveIn) – \(booking.moveOut)").font(.sauce(size: 12)).foregroundStyle(LeadTheme.grey)
                            .lineLimit(1).minimumScaleFactor(0.85)
                        Button { Haptics.tap(); editing = true } label: {
                            HStack(spacing: 4) {
                                Text("Edit").font(.sauce(size: 12, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                                Image(systemName: "chevron.right").font(.system(size: 8, weight: .bold)).foregroundStyle(Theme.amberPink)
                            }
                            .frame(height: 24)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color(hex: 0xEFE6DA), lineWidth: 1))
        }
        .padding([.horizontal, .bottom], 4)
        .background(Color(hex: 0xFBF1E4), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .sheet(isPresented: $editing) { EditStaySheet() }
    }
}

/// What the Amber Guarantee covers, in Amber's own words from the website.
struct AmberGuaranteeSheet: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 12) {
                Image("GuaranteeWordmark").resizable().scaledToFit().frame(height: 36)
                Text("Book with peace of mind").font(.sauce(size: 20, weight: .semibold)).foregroundStyle(LeadTheme.ink)
            }
            VStack(alignment: .leading, spacing: 20) {
                row(icon: AnyView(Text("£").font(.sauce(size: 18, weight: .bold))),
                    title: "Lowest Price Guarantee", text: "Find a lower price and we’ll match it. No questions asked.")
                row(icon: AnyView(Image(systemName: "checkmark.shield").font(.system(size: 18, weight: .semibold))),
                    title: "Verified Properties", text: "What you see on Amber is exactly what you’ll get.")
                row(icon: AnyView(Text("24/7").font(.sauce(size: 12, weight: .bold))),
                    title: "24x7 Personal Assistance", text: "Friendly experts available to help whenever questions come up.")
            }
            Spacer(minLength: 0)
            PrimaryButton(title: "Okay, got it") { dismiss() }
                .environment(\.v10Look, true)
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .padding(.bottom, 8)
    }

    func row(icon: AnyView, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            icon.foregroundStyle(LeadTheme.guaranteeBrown)
                .frame(width: 40, height: 40)
                .background(Color(hex: 0xFBF1E4), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(LeadTheme.ink)
                Text(text).font(.sauce(size: 14)).foregroundStyle(LeadTheme.grey)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A fine dot grid that fades in from both ends of the trust strip and is gone before the text.
struct EdgeDots: View {
    var body: some View {
        Canvas { ctx, size in
            let dot = Color(hex: 0xD8C2A0)
            var x: CGFloat = 4
            while x < size.width {
                let a = min(1, max(0, 1 - min(x, size.width - x) / 96))
                if a > 0.03 {
                    var y: CGFloat = 4
                    while y < size.height {
                        ctx.fill(Path(ellipseIn: CGRect(x: x - 1, y: y - 1, width: 2, height: 2)),
                                 with: .color(dot.opacity(pow(a, 1.3))))
                        y += 8
                    }
                }
                x += 8
            }
        }
        .allowsHitTesting(false)
    }
}
