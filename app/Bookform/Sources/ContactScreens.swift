import SwiftUI
import ContactsUI

// MARK: - 3 · Your studies

struct StudiesView: View {
    let edit: Bool
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: F?
    enum F: Hashable { case course, medical }
    enum Sheet: String, Identifiable { case university, enrolment; var id: String { rawValue } }
    @State var sheet: Sheet?
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.v19Final) var final
    @Environment(\.v19Folding) var folding
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    /// The medical note opening and closing under its tick.
    static let noteSeconds = 0.44
    var medicalHint: String { "Shared only with the property" }
    static let note = Animation.timingCurve(0.4, 0.1, 0.1, 1, duration: noteSeconds)

    var guideOrder: [(key: String, filled: Bool, field: F?)] {
        let university: (key: String, filled: Bool, field: F?) = ("university", !booking.university.isEmpty, nil)
        let course: (key: String, filled: Bool, field: F?) = ("course", !booking.course.isEmpty, .course)
        let enrolment: (key: String, filled: Bool, field: F?) = ("enrolment", !booking.enrolment.isEmpty, nil)
        return final ? [university, enrolment, course] : [university, course, enrolment]
    }

    var universityBox: some View {
        // Picked already: nothing left to select.
        PickerBox(label: final && !booking.university.isEmpty ? "University name" : "Select university name", value: booking.university, placeholder: "Search your university",
                  icon: "magnifyingglass", error: uniError, guideKey: "university") { focus = nil; sheet = .university }
            .marked("university")
            .fieldSpot("university")
    }
    var courseBox: some View {
        FieldBox(label: "Course name", placeholder: "e.g. Computer Science", text: booking.binding(\.course),
                 focus: $focus, id: .course, caps: .words, submit: .done, error: courseError) { advance(after: "course") }
            .fieldSpot("course")
    }
    var enrolmentBox: some View {
        PickerBox(label: "Your enrolment status", value: booking.enrolment, error: enrolError, guideKey: "enrolment") {
            focus = nil; sheet = .enrolment
        }
        .marked("enrolment")
        .fieldSpot("enrolment")
    }

    func advance(after key: String?, else fallback: F? = nil) {
        guard let guide else { focus = fallback; return }
        if folding { if let key { guide.onward(from: key) }; return }
        let start = key.flatMap { k in guideOrder.firstIndex { $0.key == k } }.map { $0 + 1 } ?? 0
        if let next = guideOrder[start...].first(where: { !$0.filled }) ?? guideOrder.first(where: { !$0.filled }) {
            if let f = next.field {
                // Already in that field (it kept its place behind a list): only the outline has to move on.
                if focus == f { guide.point(at: next.key) } else { focus = f }
            } else if key == nil, next.key == guideOrder.first?.key {
                // Opening a part: its title and first field are already in view, so just ring the field.
                focus = nil; guide.ring(next.key)
            } else { focus = nil; guide.point(at: next.key) }
        } else {
            focus = nil
            guide.finish(section: 1)
        }
    }

    func wrong(_ key: String) -> String? {
        LiveRules.shown(key, on: 3, booking, nav, folding ? guide : nil)
    }
    var uniError: String? { wrong("university") }
    var courseError: String? { nil }   // optional, as today
    var enrolError: String? { wrong("enrolment") }

    var body: some View {
        StepScreen(title: "Your study details",
                   subtitle: "The last bit of your application details. Takes 20 seconds.",
                   cta: edit ? "Save" : "Continue", ctaIcon: edit ? "checkmark" : "arrow.right",
                   progress: edit ? nil : 2,
                   onContinue: next) { _ in
            if final {
                // Two lists to pick from share a card; the course is typed, so it has its own box.
                V19Card(soft: true) {
                    universityBox
                    V19Hairline()
                    enrolmentBox
                }
                V19Single(error: courseError) { courseBox }.marked("course")
            } else {
                V19FieldStack {
                    universityBox
                    courseBox
                    enrolmentBox
                }
            }
            VStack(spacing: 0) {
                CheckRow(title: "I have some medical conditions", isOn: booking.binding(\.medical))
                    .accessibilityHint(medicalHint)
                // Ticked: the small words go and the box grows out of their place. One height moves, so all below follows in one go.
                NoteSwap(open: booking.medical ? 1 : 0) {
                    Text(medicalHint).font(.sauce(size: 12)).foregroundStyle(Theme.v10Grey).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 32).padding(.top, -1)
                        .contentShape(Rectangle())
                        .onTapGesture { Haptics.tap(); booking.medical = true }
                        .geometryGroup()
                        .animation(booking.medical ? .easeOut(duration: 0.14) : .easeOut(duration: 0.24).delay(0.18)) { $0.opacity(booking.medical ? 0 : 1) }
                        .allowsHitTesting(!booking.medical)
                        .accessibilityHidden(true)
                    NoteBox(label: "Additional information", placeholder: "Please type in additional details",
                            text: booking.binding(\.medicalInfo), focus: $focus, id: .medical, error: wrong("medical"))
                        .marked("medical")
                        .fieldSpot("medical")
                        .padding(.top, NoteSwap.gap)
                        .environment(\.noteGrows, true)
                        .geometryGroup()
                        .animation(booking.medical ? .easeOut(duration: 0.26).delay(0.08) : .easeOut(duration: 0.2)) { $0.opacity(booking.medical ? 1 : FoldPart.unseen) }
                        .allowsHitTesting(booking.medical)
                        .accessibilityHidden(!booking.medical)
                }
                .animation(reduceMotion ? nil : Self.note, value: booking.medical)
            }
        }
        .modifier(KeyboardNav(focus: $focus, order: booking.medical ? [.course, .medical] : [.course], key: folding ? { $0 == .course ? "course" : "medical" } : nil))
        .onAppear {
            guide?.openers[3] = { key in
                switch key {
                case "course": focus = .course
                case "medical": focus = .medical
                default: focus = nil; sheet = Sheet(rawValue: key)
                }
            }
        }
        // Ticking it asks for a few words, so the keys come up once the box has opened. One thing moves at a time.
        .onChange(of: booking.medical) { _, on in
            if !on, focus == .medical { focus = nil }
            // Counted from when the box has started to move, so the keys never overtake it, however busy the phone is.
            if folding, on, booking.medicalInfo.isEmpty {
                guide?.soon(0) { guide?.soon(Self.noteSeconds) { if booking.medical { guide?.show("medical") } } }
            }
        }
        .onChange(of: sheet) { old, new in
            if folding {
                if new != nil { guide?.covered = true; return }
                guard let old, guideOrder.first(where: { $0.key == old.rawValue })?.filled == true else { return }
                guide?.soon(0.16) { guide?.onward(from: old.rawValue) }
                return
            }
            guard guide != nil, new == nil, let old else { return }
            let key = old.rawValue
            if guideOrder.first(where: { $0.key == key })?.filled == true {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { advance(after: key) }
            }
        }
        .onChange(of: focus) { was, f in
            if folding, let was { guide?.leave(was == .course ? "course" : "medical") }
            if let f { guide?.point(at: f == .course ? "course" : "medical") }
        }
        .onChange(of: guide?.entered) { _, e in if e?.key == "1" { advance(after: nil) } }
        .sheet(item: $sheet, onDismiss: { guide?.uncovered() }) { which in
            switch which {
            case .university:
                OptionSheet(title: "Your university", options: Samples.universities, selection: booking.binding(\.university),
                            searchable: true, allowCustom: true)
            case .enrolment:
                OptionSheet(title: "Your enrolment status", options: Samples.enrolment, selection: booking.binding(\.enrolment))
            }
        }
    }

    func next(_ proxy: ScrollViewProxy) {
        focus = nil
        if folding { guide?.press(3); return }
        guard nav.check(3, guide: guide) else { return }
        if edit { dismiss() } else { nav.push(.emergency(edit: false)) }
    }
}

// MARK: - 4 · Emergency contact

struct EmergencyView: View {
    let edit: Bool
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: F?
    enum F: Hashable { case name, email, mobile, zip, address, city, state }
    enum Sheet: String, Identifiable { case relation, title, dial, dob; var id: String { rawValue } }
    @State var sheet: Sheet?
    /// "Did you mean gmail.com?", looked up a moment after they leave the email, so the last letter always counts.
    @State var meant: String?
    @State var meaning: Task<Void, Never>?
    /// The passport line under their name: open while they're typing it.
    /// Only one line speaks under a field, and the red one comes first.
    var nameLine: Bool { guide?.noted == "em.name" && nameError == nil && titleError == nil }
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19Final) var final
    @Environment(\.v19Folding) var folding

    var guideOrder: [(key: String, filled: Bool, field: F?)] {
        let relation: (key: String, filled: Bool, field: F?) = ("em.relation", !booking.relation.isEmpty, nil)
        let name: (key: String, filled: Bool, field: F?) = ("em.name", !booking.emName.isEmpty, .name)
        let email: (key: String, filled: Bool, field: F?) = ("em.email", !booking.emEmail.isEmpty, .email)
        let mobile: (key: String, filled: Bool, field: F?) = ("em.mobile", !booking.emMobile.isEmpty, .mobile)
        let dob: (key: String, filled: Bool, field: F?) = ("em.dob", booking.emDob != nil, nil)
        let title: (key: String, filled: Bool, field: F?) = ("em.title", !booking.emTitle.isEmpty, nil)
        if final { return [title, name, relation, dob, mobile, email] }
        return onePage ? [title, name, mobile, email, relation, dob] : [relation, name, email, mobile, dob]
    }

    var relationBox: some View {
        PickerBox(label: "Your relation with them", value: booking.relation, error: relationError, guideKey: "em.relation") {
            focus = nil; sheet = .relation
        }
        .marked("em.relation")
        .fieldSpot("em.relation")
    }
    var nameBox: some View {
        TitleNameBox(title: booking.emTitle, name: booking.binding(\.emName), focus: $focus, id: F.name,
                     error: nameError, titleError: titleError, titleKey: "em.title", pickTitle: { focus = nil; sheet = .title }) {
            advance(after: "em.name", else: onePage ? .mobile : .email)
        }
        .marked("em.name")
        .fieldSpot("em.name")
    }
    var emailBox: some View {
        FieldBox(label: "Their email address", placeholder: "name@example.com", text: booking.binding(\.emEmail),
                 focus: $focus, id: .email, keyboard: .emailAddress, contentType: .emailAddress, caps: .never,
                 autocorrect: false, error: emailError) { advance(after: "em.email", else: onePage ? nil : .mobile) }
            .fieldSpot("em.email")
    }
    @ViewBuilder var suggestionView: some View {
        if let suggestion = meant, suggestion != booking.emEmail.lowercased() {
            EmailSuggestion(suggestion: suggestion) {
                booking.emEmail = suggestion
                meant = nil
                if folding { guide?.onward(from: "em.email", in: 0.5) }
            }
        }
    }
    var mobileBox: some View {
        FieldBox(label: "Their mobile number", placeholder: "Their mobile number",
                 text: Fmt.phoneBinding(booking.binding(\.emMobile), dial: booking.emDial.dial),
                 focus: $focus, id: .mobile, keyboard: .phonePad, contentType: .telephoneNumber, caps: .never,
                 submit: .done, error: mobileError,
                 leading: final ? nil : AnyView(DialButton(country: booking.emDial) { focus = nil; sheet = .dial }),
                 trailing: AnyView(ContactPickButton {
                     focus = nil
                     ContactPicker.shared.present { contact in apply(contact) }
                 }))
            .fieldSpot("em.mobile")
    }
    var dobBox: some View {
        PickerBox(label: "Their date of birth", value: Fmt.date(booking.emDob), placeholder: "DD / MM / YYYY",
                  icon: "calendar", error: dobError, guideKey: "em.dob") { focus = nil; sheet = .dob }
            .marked("em.dob")
            .fieldSpot("em.dob")
    }

    func advance(after key: String?, else fallback: F? = nil) {
        guard let guide else { focus = fallback; return }
        if folding { if let key { guide.onward(from: key) }; return }
        let start = key.flatMap { k in guideOrder.firstIndex { $0.key == k } }.map { $0 + 1 } ?? 0
        if let next = guideOrder[start...].first(where: { !$0.filled }) ?? guideOrder.first(where: { !$0.filled }) {
            if let f = next.field {
                // Already in that field (it kept its place behind a list): only the outline has to move on.
                if focus == f { guide.point(at: next.key) } else { focus = f }
            } else if key == nil, next.key == guideOrder.first?.key {
                // Opening a part: its title and first field are already in view, so just ring the field.
                focus = nil; guide.ring(next.key)
            } else { focus = nil; guide.point(at: next.key) }
        } else {
            focus = nil
            guide.finish(section: 2)
        }
    }

    func wrong(_ key: String) -> String? {
        LiveRules.shown(key, on: 4, booking, nav, folding ? guide : nil)
    }
    var relationError: String? { wrong("em.relation") }
    func key(_ f: F) -> String { f == .name ? "em.name" : f == .email ? "em.email" : "em.mobile" }
    /// One long page: the guide says which field is next, and this opens it.
    func open(_ key: String) {
        switch key {
        case "em.name": focus = .name
        case "em.mobile": focus = .mobile
        case "em.email": focus = .email
        case "em.title": focus = nil; sheet = .title
        case "em.relation": focus = nil; sheet = .relation
        case "em.dob": focus = nil; sheet = .dob
        default: break
        }
    }
    var titleError: String? { wrong("em.title") }
    var nameError: String? { wrong("em.name") }
    var emailError: String? { wrong("em.email") }
    var mobileError: String? { wrong("em.mobile") }
    var dobError: String? { wrong("em.dob") }

    var body: some View {
        StepScreen(title: "Your emergency contact",
                   subtitle: "Usually a parent or guardian: someone we can reach if anything urgent comes up.",
                   cta: edit ? "Save" : "Continue", ctaIcon: edit ? "checkmark" : "arrow.right",
                   progress: edit ? nil : 3,
                   onContinue: next) { _ in
            if final {
                // Typed fields have a box each; the two they pick share a card.
                VStack(spacing: 0) {
                    nameBox
                    PassportLine(key: "em.name", on: nameLine, rest: "Same as on their passport", lead: "On their passport:",
                                 printed: booking.emName.trimmingCharacters(in: .whitespaces).uppercased())
                }
                V19Card(soft: true) {
                    relationBox
                    V19Hairline()
                    dobBox
                }
                V19PhoneRow(country: booking.emDial, error: mobileError) { focus = nil; sheet = .dial } number: { mobileBox }.marked("em.mobile")
                V19Single(error: emailError) { emailBox }.marked("em.email")
                suggestionView
            } else if onePage {
                // Airbnb-style card, phone right after the name.
                V19Card {
                    nameBox
                    V19Hairline()
                    mobileBox
                    V19Hairline()
                    emailBox
                    V19Hairline()
                    relationBox
                    V19Hairline()
                    dobBox
                }
                suggestionView
            } else {
                VStack(spacing: 12) {
                    relationBox
                    nameBox
                    emailBox
                    suggestionView
                    mobileBox
                    dobBox
                }
            }
        }
        .modifier(KeyboardNav(focus: $focus, order: onePage ? [.name, .mobile, .email] : [.name, .email, .mobile], key: folding ? key : nil))
        .onAppear { guide?.openers[4] = open }
        .onChange(of: sheet) { old, new in
            if folding, new != nil { guide?.covered = true }
            guard guide != nil, new == nil, let old else { return }
            if folding {
                let filled = switch old {
                case .relation: !booking.relation.isEmpty
                case .title: !booking.emTitle.isEmpty
                case .dob: booking.emDob != nil
                case .dial: false
                }
                if old == .dial { guide?.show("em.mobile") } else if filled { guide?.soon(0.16) { guide?.onward(from: "em.\(old.rawValue)") } }
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                switch old {
                case .relation: if !booking.relation.isEmpty { advance(after: "em.relation") }
                case .title:
                    if onePage, !booking.emTitle.isEmpty { advance(after: "em.title") } else if booking.emName.isEmpty { focus = .name }
                case .dial: focus = .mobile
                case .dob: if booking.emDob != nil { advance(after: "em.dob") }
                }
            }
        }
        .onChange(of: focus == .email) { _, typing in
            meaning?.cancel()
            if typing { meant = nil; return }
            meaning = Task {
                try? await Task.sleep(for: .seconds(0.3))
                if !Task.isCancelled { withAnimation(.easeOut(duration: 0.24)) { meant = Validate.suggestion(booking.emEmail) } }
            }
        }
        // The phone pad has no Return key: a full 10-digit Indian number moves them on.
        .onChange(of: booking.emMobile) { _, m in
            if guide != nil, focus == .mobile, booking.emDial.dial == "+91", m.filter(\.isNumber).count == 10 {
                // A moment to see the tick.
                folding ? guide?.onward(from: "em.mobile", in: 0.4) : advance(after: "em.mobile")
            }
        }
        .onChange(of: focus) { _, f in
            // The keys went away: the line goes too. Moving to another field closes it with the page's scroll.
            if final, f == nil { guide?.note(nil) }
        }
        .onChange(of: focus) { was, f in
            if folding, let was { guide?.leave(key(was)) }
            guard let f else { return }
            switch f {
            case .name: guide?.point(at: "em.name")
            case .email: guide?.point(at: "em.email")
            case .mobile: guide?.point(at: "em.mobile")
            default: break
            }
        }
        .onChange(of: guide?.entered) { _, e in if e?.key == "2" { advance(after: nil) } }
        .sheet(item: $sheet, onDismiss: { guide?.uncovered() }) { which in
            switch which {
            case .relation:
                OptionSheet(title: "Your relation with them", options: Samples.relations, selection: booking.binding(\.relation))
            case .title:
                OptionSheet(title: "Title", options: Samples.titles, selection: booking.binding(\.emTitle))
            case .dial:
                DialSheet(selection: booking.binding(\.emDial))
            case .dob:
                DateSheet(title: "Their date of birth", date: booking.binding(\.emDob), defaultDate: Fmt.ymd(1975, 1, 1),
                          range: Fmt.ymd(1930, 1, 1)...Fmt.ymd(2008, 12, 31))
            }
        }
    }

    func apply(_ contact: CNContact) {
        let name = [contact.givenName, contact.familyName].filter { !$0.isEmpty }.joined(separator: " ")
        withAnimation {
            if !name.isEmpty { booking.emName = name }
            if let raw = contact.phoneNumbers.first?.value.stringValue {
                var number = raw.filter { $0.isNumber || $0 == "+" }
                if number.hasPrefix("+"),
                   let country = Countries.all.sorted(by: { $0.dial.count > $1.dial.count }).first(where: { number.hasPrefix($0.dial) }) {
                    booking.emDial = country
                    number.removeFirst(country.dial.count)
                }
                booking.emMobile = Fmt.phoneFromContact(number)
            }
            if let email = contact.emailAddresses.first?.value as String? { booking.emEmail = email }
        }
        if folding { guide?.carryOn(4, in: 0.7) }
        toast.show("Filled from your contacts")
    }

    func next(_ proxy: ScrollViewProxy) {
        focus = nil
        if folding { guide?.press(4); return }
        guard nav.check(4, guide: guide) else { return }
        if edit { dismiss() } else { nav.push(.guarantor(edit: false)) }
    }
}

/// The phone's own contacts picker. It needs no permission: the app only gets the one contact picked.
final class ContactPicker: NSObject, CNContactPickerDelegate {
    static let shared = ContactPicker()
    var onPick: ((CNContact) -> Void)?

    func present(onPick: @escaping (CNContact) -> Void) {
        self.onPick = onPick
        let picker = CNContactPickerViewController()
        picker.delegate = self
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
              var top = scene.keyWindow?.rootViewController else { return }
        while let presented = top.presentedViewController { top = presented }
        top.present(picker, animated: true)
    }

    func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
        onPick?(contact)
    }
}

// MARK: - 5 · Guarantor

struct GuarantorView: View {
    @Environment(\.inBookSheet) var inSheet
    @Environment(\.v19Look) var v19
    @Environment(FormGuide.self) var guide: FormGuide?
    let edit: Bool
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: F?
    enum F: Hashable { case name, email, mobile, zip, address, city, state }
    enum Sheet: String, Identifiable { case relation, title, dial, dob; var id: String { rawValue } }
    @State var sheet: Sheet?
    /// "Did you mean gmail.com?", looked up a moment after they leave the email, so the last letter always counts.
    @State var meant: String?
    @State var meaning: Task<Void, Never>?

    var someoneElse: Bool { booking.guarantorChoice == 1 }
    func wrong(_ key: String) -> String? {
        LiveRules.shown(key, on: 5, booking, nav, folding ? guide : nil)
    }
    var relationError: String? { wrong("g.relation") }
    func key(_ f: F) -> String { f == .name ? "g.name" : f == .email ? "g.email" : "g.mobile" }
    /// One long page: the guide says which field is next, and this opens it.
    func open(_ key: String) {
        switch key {
        case "g.name": focus = .name
        case "g.mobile": focus = .mobile
        case "g.email": focus = .email
        case "g.title": focus = nil; sheet = .title
        case "g.relation": focus = nil; sheet = .relation
        case "g.dob": focus = nil; sheet = .dob
        default: break
        }
    }
    var titleError: String? { wrong("g.title") }
    var nameError: String? { wrong("g.name") }
    var emailError: String? { wrong("g.email") }
    var mobileError: String? { wrong("g.mobile") }
    var dobError: String? { wrong("g.dob") }

    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19Folding) var folding
    @Environment(\.v19Final) var final

    var guideOrder: [(key: String, filled: Bool, field: F?)] {
        guard someoneElse else { return [] }
        let relation: (key: String, filled: Bool, field: F?) = ("g.relation", !booking.gRelation.isEmpty, nil)
        let name: (key: String, filled: Bool, field: F?) = ("g.name", !booking.gName.isEmpty, .name)
        let email: (key: String, filled: Bool, field: F?) = ("g.email", !booking.gEmail.isEmpty, .email)
        let mobile: (key: String, filled: Bool, field: F?) = ("g.mobile", !booking.gMobile.isEmpty, .mobile)
        let dob: (key: String, filled: Bool, field: F?) = ("g.dob", booking.gDob != nil, nil)
        let title: (key: String, filled: Bool, field: F?) = ("g.title", !booking.gTitle.isEmpty, nil)
        if final { return [title, name, relation, dob, mobile, email] }
        return onePage ? [title, name, mobile, email, relation, dob] : [relation, name, email, mobile, dob]
    }

    var gRelationBox: some View {
        PickerBox(label: "Your relation with them", value: booking.gRelation, error: relationError, guideKey: "g.relation") {
            focus = nil; sheet = .relation
        }
        .marked("g.relation")
        .fieldSpot("g.relation")
    }
    var gNameBox: some View {
        TitleNameBox(title: booking.gTitle, name: booking.binding(\.gName), focus: $focus, id: F.name,
                     error: nameError, titleError: titleError, titleKey: "g.title", pickTitle: { focus = nil; sheet = .title }) {
            advance(after: "g.name", else: onePage ? .mobile : .email)
        }
        .marked("g.name")
        .fieldSpot("g.name")
    }
    var gEmailBox: some View {
        FieldBox(label: "Their email address", placeholder: "name@example.com", text: booking.binding(\.gEmail),
                 focus: $focus, id: .email, keyboard: .emailAddress, contentType: .emailAddress, caps: .never,
                 autocorrect: false, error: emailError) { advance(after: "g.email", else: onePage ? nil : .mobile) }
            .fieldSpot("g.email")
    }
    @ViewBuilder var gSuggestionView: some View {
        if let suggestion = meant, suggestion != booking.gEmail.lowercased() {
            EmailSuggestion(suggestion: suggestion) {
                booking.gEmail = suggestion
                meant = nil
                if folding { guide?.onward(from: "g.email", in: 0.5) }
            }
        }
    }
    var gMobileBox: some View {
        FieldBox(label: "Their mobile number", placeholder: "Their mobile number",
                 text: Fmt.phoneBinding(booking.binding(\.gMobile), dial: booking.gDial.dial),
                 focus: $focus, id: .mobile, keyboard: .phonePad, contentType: .telephoneNumber, caps: .never,
                 submit: .done, error: mobileError,
                 leading: final ? nil : AnyView(DialButton(country: booking.gDial) { focus = nil; sheet = .dial }),
                 trailing: onePage ? AnyView(ContactPickButton {
                     focus = nil
                     ContactPicker.shared.present { contact in apply(contact) }
                 }) : nil)
            .fieldSpot("g.mobile")
    }

    /// Their details from the phone's contacts, same as on the emergency contact.
    func apply(_ contact: CNContact) {
        let name = [contact.givenName, contact.familyName].filter { !$0.isEmpty }.joined(separator: " ")
        withAnimation {
            if !name.isEmpty { booking.gName = name }
            if let raw = contact.phoneNumbers.first?.value.stringValue {
                var number = raw.filter { $0.isNumber || $0 == "+" }
                if number.hasPrefix("+"),
                   let country = Countries.all.sorted(by: { $0.dial.count > $1.dial.count }).first(where: { number.hasPrefix($0.dial) }) {
                    booking.gDial = country
                    number.removeFirst(country.dial.count)
                }
                booking.gMobile = Fmt.phoneFromContact(number)
            }
            if let email = contact.emailAddresses.first?.value as String? { booking.gEmail = email }
        }
        if folding { guide?.carryOn(5, in: 0.7) }
    }
    var gDobBox: some View {
        PickerBox(label: "Their date of birth", value: Fmt.date(booking.gDob), placeholder: "DD / MM / YYYY",
                  icon: "calendar", error: dobError, guideKey: "g.dob") { focus = nil; sheet = .dob }
            .marked("g.dob")
            .fieldSpot("g.dob")
    }

    var theirDetailsTitle: some View {
        Text("Their details").font(.sauce(size: final ? 16 : (inSheet ? 17 : 19), weight: inSheet ? .semibold : .bold)).tracking(final ? 0 : -0.4).foregroundStyle(Theme.ink)
            .padding(.top, final ? 8 : (onePage ? 0 : 4))
    }

    func advance(after key: String?, else fallback: F? = nil) {
        guard let guide else { focus = fallback; return }
        if folding { if let key { guide.onward(from: key) }; return }
        let start = key.flatMap { k in guideOrder.firstIndex { $0.key == k } }.map { $0 + 1 } ?? 0
        if let next = guideOrder[start...].first(where: { !$0.filled }) ?? guideOrder.first(where: { !$0.filled }) {
            if let f = next.field {
                // Already in that field (it kept its place behind a list): only the outline has to move on.
                if focus == f { guide.point(at: next.key) } else { focus = f }
            } else if key == nil, next.key == guideOrder.first?.key {
                // Opening a part: its title and first field are already in view, so just ring the field.
                focus = nil; guide.ring(next.key)
            } else { focus = nil; guide.point(at: next.key) }
        } else {
            focus = nil
            guide.finish(section: 3)
        }
    }

    /// "Anita Sharma (Mother)", the way Check your details writes it. Empty until that contact has a name.
    var emergencyLine: String {
        guard !booking.emName.isEmpty else { return "" }
        let relation = booking.relation
        return relation.isEmpty || relation.lowercased() == "other" ? booking.emName : "\(booking.emName) (\(relation))"
    }

    var emergencyTitle: String {
        let name = booking.emName.isEmpty ? "My emergency contact" : booking.emName
        let relation = booking.relation.lowercased()
        return relation.isEmpty || relation == "other" ? name : "\(name), your \(relation)"
    }

    var body: some View {
        StepScreen(title: "Your guarantor details",
                   subtitle: "Someone who’d pay your rent if you ever couldn’t. It can’t be you, but it can be your emergency contact.",
                   cta: edit ? "Save" : "Continue", ctaIcon: edit ? "checkmark" : "arrow.right",
                   progress: edit ? nil : 4,
                   onContinue: next) { _ in
            if v19 {
                v19Options.fieldSpot("g.choice")
            } else if inSheet {
                VStack(spacing: 10) {
                    tile(0, title: emergencyTitle, subtitle: "Your emergency contact. Nothing to type.")
                    tile(1, title: "Someone else", subtitle: someoneElse ? "Fill in their details below" : "Fill in their details")
                }
            } else {
                VStack(spacing: 0) {
                    option(0, title: emergencyTitle, subtitle: "Your emergency contact. Nothing to type.")
                    Rectangle().fill(Theme.line).frame(height: 1)
                    option(1, title: "Someone else", subtitle: someoneElse ? "Fill in their details below" : "Fill in their details")
                }
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.line, lineWidth: 1))
            }

            if final {
                // Always there, so tapping Someone else has nothing to build. It fades in where it belongs, one part
                // after the other, and never passes over the two choices.
                VStack(alignment: .leading, spacing: V19.fieldGap) {
                    theirDetailsTitle.modifier(V19Arrive(on: someoneElse, order: 0))
                    VStack(alignment: .leading, spacing: V19.fieldGap) {
                        gNameBox
                        V19Card(soft: true) {
                            gRelationBox
                            V19Hairline()
                            gDobBox
                        }
                    }
                    .modifier(V19Arrive(on: someoneElse, order: 1))
                    VStack(alignment: .leading, spacing: V19.fieldGap) {
                        V19PhoneRow(country: booking.gDial, error: mobileError) { focus = nil; sheet = .dial } number: { gMobileBox }.marked("g.mobile")
                        V19Single(error: emailError) { gEmailBox }.marked("g.email")
                        gSuggestionView
                    }
                    .modifier(V19Arrive(on: someoneElse, order: 2))
                }
                // 32 above their details, so the heading clearly belongs to the fields under it.
                .padding(.top, 8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(height: someoneElse ? nil : 0, alignment: .top)
                .allowsHitTesting(someoneElse)
                .accessibilityHidden(!someoneElse)
            } else if someoneElse {
                VStack(alignment: .leading, spacing: 12) {
                    theirDetailsTitle
                    if onePage {
                        V19Card {
                            gNameBox
                            V19Hairline()
                            gMobileBox
                            V19Hairline()
                            gEmailBox
                            V19Hairline()
                            gRelationBox
                            V19Hairline()
                            gDobBox
                        }
                        gSuggestionView
                    } else {
                        gRelationBox
                        gNameBox
                        gEmailBox
                        gSuggestionView
                        gMobileBox
                        gDobBox
                    }
                }
                // What's below makes room first, then the form fades in there.
                .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.3).delay(0.14)),
                                        removal: .opacity.animation(.easeOut(duration: 0.1))))
            }
        }
        .modifier(KeyboardNav(focus: $focus, order: onePage ? [.name, .mobile, .email] : [.name, .email, .mobile], key: folding ? key : nil))
        .onAppear { guide?.openers[5] = open }
        .onChange(of: sheet) { old, new in
            if folding, new != nil { guide?.covered = true }
            guard guide != nil, new == nil, let old else { return }
            if folding {
                let filled = switch old {
                case .relation: !booking.gRelation.isEmpty
                case .title: !booking.gTitle.isEmpty
                case .dob: booking.gDob != nil
                case .dial: false
                }
                if old == .dial { guide?.show("g.mobile") } else if filled { guide?.soon(0.16) { guide?.onward(from: "g.\(old.rawValue)") } }
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                switch old {
                case .relation: if !booking.gRelation.isEmpty { advance(after: "g.relation") }
                case .title:
                    if onePage, !booking.gTitle.isEmpty { advance(after: "g.title") } else if booking.gName.isEmpty { focus = .name }
                case .dial: focus = .mobile
                case .dob: if booking.gDob != nil { advance(after: "g.dob") }
                }
            }
        }
        .onChange(of: focus == .email) { _, typing in
            meaning?.cancel()
            if typing { meant = nil; return }
            meaning = Task {
                try? await Task.sleep(for: .seconds(0.3))
                if !Task.isCancelled { withAnimation(.easeOut(duration: 0.24)) { meant = Validate.suggestion(booking.gEmail) } }
            }
        }
        .onChange(of: booking.gMobile) { _, m in
            if guide != nil, focus == .mobile, booking.gDial.dial == "+91", m.filter(\.isNumber).count == 10 {
                // A moment to see the tick.
                folding ? guide?.onward(from: "g.mobile", in: 0.4) : advance(after: "g.mobile")
            }
        }
        .onChange(of: focus) { was, f in
            if folding, let was { guide?.leave(key(was)) }
            guard let f else { return }
            switch f {
            case .name: guide?.point(at: "g.name")
            case .email: guide?.point(at: "g.email")
            case .mobile: guide?.point(at: "g.mobile")
            default: break
            }
        }
        .onChange(of: guide?.entered) { _, e in
            // Arriving here: if they've chosen someone else, start on the first empty detail.
            if e?.key == "3", someoneElse { advance(after: nil) }
        }
        .sheet(item: $sheet, onDismiss: { guide?.uncovered() }) { which in
            switch which {
            case .relation:
                OptionSheet(title: "Your relation with them", options: Samples.relations, selection: booking.binding(\.gRelation))
            case .title:
                OptionSheet(title: "Title", options: Samples.titles, selection: booking.binding(\.gTitle))
            case .dial:
                DialSheet(selection: booking.binding(\.gDial))
            case .dob:
                DateSheet(title: "Their date of birth", date: booking.binding(\.gDob), defaultDate: Fmt.ymd(1975, 1, 1),
                          range: Fmt.ymd(1930, 1, 1)...Fmt.ymd(2008, 12, 31))
            }
        }
    }

    /// As in Figma: one card, two rows split by a hairline, radio on the left.
    var v19Options: some View {
        VStack(spacing: 0) {
            v19Row(0, title: "Same as emergency contact", subtitle: emergencyLine)
            Rectangle().fill(Color(hex: 0xEBEBEB)).frame(height: 1)
            v19Row(1, title: "Someone else", subtitle: "Add their details")
        }
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
    }

    func v19Row(_ index: Int, title: String, subtitle: String) -> some View {
        let on = booking.guarantorChoice == index
        return Button {
            Haptics.tap()
            nav.tried.remove(5)
            withAnimation(RoomMotion.card) { booking.guarantorChoice = index; booking.guarantorPicked = true }
            focus = nil
            // Their emergency contact: nothing to type, so the section closes. Someone else: their details, once they have settled.
            if folding { guide?.carryOn(5, in: index == 0 ? 0.3 : 0.54); return }
            guard guide != nil else { return }
            if index == 0 { guide?.drop() }
            // Their emergency contact: nothing to type, so the page moves on. Someone else: start on their details,
            // once they have settled, so the outline fades in on its field instead of chasing it.
            DispatchQueue.main.asyncAfter(deadline: .now() + (index == 0 ? 0.3 : 0.56)) {
                guard booking.guarantorChoice == index else { return }
                // Nothing is outlined before they tap it, so in the newest version "Someone else" just shows the fields.
                if index == 0 { guide?.finish(section: 3) } else if !final { advance(after: nil) }
            }
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .strokeBorder(on ? (final ? V19.selected : V19.ink) : V19.muted, lineWidth: 1.5)
                    .background(Circle().fill(Color.white))
                    .overlay {
                        Circle().fill(final ? V19.selected : V19.ink).frame(width: 10, height: 10)
                            .scaleEffect(on ? 1 : 0.4).opacity(on ? 1 : 0)
                    }
                    .frame(width: 20, height: 20)
                VStack(alignment: .leading, spacing: final ? 4 : 2) {
                    Text(title).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink)
                    if !subtitle.isEmpty { Text(subtitle).font(.sauce(size: 12)).foregroundStyle(V19.grey) }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, final ? 0 : 16)
            .frame(height: final ? 72 : nil)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// v10 tile: white, 2px black outline and a black radio when picked.
    func tile(_ index: Int, title: String, subtitle: String) -> some View {
        let on = booking.guarantorChoice == index
        return Button {
            Haptics.tap()
            withAnimation(.snappy(duration: 0.25)) { booking.guarantorChoice = index }
            focus = nil
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                    Text(subtitle).font(.sauce(size: 13)).foregroundStyle(Theme.v10Grey)
                }
                Spacer(minLength: 0)
                V10Radio(on: on)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(on ? Theme.v10Ink : Theme.v10Tile, lineWidth: on ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    func option(_ index: Int, title: String, subtitle: String) -> some View {
        let on = booking.guarantorChoice == index
        return Button {
            Haptics.tap()
            withAnimation(.snappy(duration: 0.25)) { booking.guarantorChoice = index }
            focus = nil
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().strokeBorder(on ? Theme.brand : Theme.field, lineWidth: on ? 2 : 1.5).frame(width: 22, height: 22)
                    if on { Circle().fill(Theme.brand).frame(width: 12, height: 12) }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.sauce(size: 16, weight: .medium)).foregroundStyle(Theme.ink)
                    Text(subtitle).font(.sauce(size: 13)).foregroundStyle(Theme.ink3)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(on ? Theme.brandTint : Color.white)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    func next(_ proxy: ScrollViewProxy) {
        focus = nil
        if folding { guide?.press(5); return }
        guard nav.check(5, guide: guide) else { return }
        if edit { dismiss() } else { nav.push(.review) }
    }
}


/// Title and full name in one box, split by a thin line (v10, Airbnb-style paired fields).
struct TitleNameBox<F: Hashable>: View {
    let title: String
    @Binding var name: String
    var focus: FocusState<F?>.Binding
    let id: F
    var error: String?
    var titleError: String? = nil
    var titleKey: String? = nil
    let pickTitle: () -> Void
    let onSubmit: () -> Void
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19Soft) var soft
    @Environment(\.v19Final) var final
    /// Of the name; the title has its own.
    @Environment(\.foldMark) var mark

    var focused: Bool { focus.wrappedValue == id }
    var titleRinged: Bool { onePage && titleKey != nil && guide?.current == titleKey }

    var body: some View { if final { boxes } else { joined } }

    /// Newest version: Title and name each in their own box, side by side like First name and Last name.
    var boxes: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                V19Single(error: titleError, says: false) { titleButton }.frame(width: 104).marked(titleKey ?? "")
                V19Single(error: error, says: false) { nameField }
            }
            .fixedSize(horizontal: false, vertical: true)
            // Both empty: said once, from the left edge. Only the name: right under the name.
            V19ErrorLine(text: error != nil && error != titleError ? error : titleError)
                .padding(.leading, error != nil && error != titleError ? 120 : 0)
        }
    }

    var nameField: some View {
        FieldBox(label: "Their full name", placeholder: "Their name", text: $name, focus: focus, id: id,
                 contentType: .name, caps: .words, grouped: true, onSubmit: onSubmit)
    }

    var titleButton: some View {
                Button {
                    Haptics.tap()
                    pickTitle()
                    if onePage, let titleKey { mark.key.isEmpty ? guide?.ring(titleKey) : guide?.tapped(titleKey) }
                } label: {
                    HStack(spacing: 6) {
                        if final {
                            // The name is on the border of its box, only the answer is in here.
                            ZStack(alignment: .leading) {
                                Color.clear.frame(height: 20)
                                if !title.isEmpty {
                                    Text(title).font(.sauce(size: 16)).foregroundStyle(V19.ink).lineLimit(1)
                                        .id(title)
                                        .transition(EdgeName.answer)
                                }
                            }
                            .edgeName("Title", up: !title.isEmpty, ringed: titleRinged, in: true)
                        } else if onePage && title.isEmpty {
                            Text("Title").font(.sauce(size: 16)).foregroundStyle(V19.grey)
                        } else {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Title").font(.sauce(size: 12)).foregroundStyle(onePage ? V19.grey : Theme.v10Grey)
                                Text(title.isEmpty ? "Mr" : title).font(.sauce(size: 16))
                                    .foregroundStyle(title.isEmpty ? Theme.v10Placeholder : Theme.v10Ink)
                            }
                        }
                        Spacer(minLength: 0)
                        Pika("chevron-down", 16).foregroundStyle(onePage ? V19.grey : Theme.v10Ink)
                    }
                    .padding(.leading, 16).padding(.trailing, 12)
                    .frame(width: 104)
                    .frame(maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .v19Ring(titleRinged)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Title")
                .accessibilityValue(title.isEmpty ? "Not picked yet" : title)
                .id(titleKey ?? "title")
    }

    var joined: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 0) {
                titleButton
                Capsule().fill(soft ? V19.softLine : (onePage ? V19.muted : Theme.v10Field)).frame(width: 1, height: soft ? 24 : nil)
                nameField
            }
            .fixedSize(horizontal: false, vertical: true)
            .background(onePage ? Color.clear : Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(error != nil ? Theme.error : (focused ? Theme.v10Ink : Theme.v10Field), lineWidth: error != nil || focused ? 2 : 1)
                .opacity(onePage ? 0 : 1))
            .animation(.easeOut(duration: 0.15), value: focused)
            if let error = error ?? titleError { ErrorText(error) }
        }
    }
}
