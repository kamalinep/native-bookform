import SwiftUI
import UIKit

// MARK: - Theme

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

enum Theme {
    static let brand = Color(hex: 0xED3A56)
    static let brandSubtle = Color(hex: 0xFEE9EF)
    static let brandTint = Color(hex: 0xFFF7F9)
    static let ink = Color(hex: 0x0F172A)
    static let ink2 = Color(hex: 0x334155)
    static let ink3 = Color(hex: 0x64748B)
    static let ink4 = Color(hex: 0x94A3B8)
    static let line = Color(hex: 0xE2E8F0)
    static let field = Color(hex: 0xD5DBE3)
    static let soft = Color(hex: 0xF4F5F7)
    static let ok = Color(hex: 0x0E9F6E)
    static let okDark = Color(hex: 0x047857)
    static let okSubtle = Color(hex: 0xE6F6EF)
    static let mint = Color(hex: 0x34D399)
    static let error = Color(hex: 0xDC2626)
    static let night = Color(hex: 0x0B1220)
    static let note = Color(hex: 0xFFF8DB)
}

// MARK: - Booking state

@Observable
final class Booking {
    // Stay (from the property page)
    let propertyName = "\(Prototype.property), London"
    let propertyAddress = "6 Miles St, London SW8"
    var room = "Deluxe Ensuite"
    var roomImage = "Room-deluxe1"
    var weekly = "£395"
    var moveIn = "15 Oct 2025"
    var moveOut = "6 Oct 2026"
    var weeks = 51
    let dueToday = "£1,036.27"
    /// The rent for the whole stay: "£20,145".
    var totalRent: String { Self.total(weekly, weeks) }
    static func total(_ weekly: String, _ weeks: Int) -> String {
        "£" + ((Int(weekly.filter(\.isNumber)) ?? 0) * weeks).formatted(.number.grouping(.automatic).locale(Locale(identifier: "en_GB")))
    }
    /// Sample split of dueToday: the fee is 3.6% of the deposit, as on today's payment page.
    let deposit = "£1,000.00"
    let processingFee = "£36.27"

    // 1 · Contact
    var fullName = ""
    var email = ""
    var dial = Countries.india
    var mobile = ""
    var reach: Set<String> = []

    // 2 · Passport details
    var dob: Date? = nil
    var nationality = ""
    /// One is already picked, so there is nothing to tap unless it is wrong, and it can never be missing.
    var gender = "Female"
    /// Nothing is picked for them, as on the live form: it is needed there.
    var residence = ""
    var zip = ""
    var address = ""
    var city = ""
    var state = ""

    // 3 · Studies
    var university = ""
    var course = ""
    var enrolment = ""
    var medical = false
    var medicalInfo = ""

    // 4 · Emergency contact
    var relation = ""
    var emTitle = ""
    var emName = ""
    var emEmail = ""
    var emDial = Countries.india
    var emMobile = ""
    var emDob: Date? = nil
    var sameAddress = true
    var emCountry = ""
    var emZip = ""
    var emAddress = ""
    var emCity = ""
    var emState = ""

    // 5 · Guarantor (0 = emergency contact, 1 = someone else)
    var guarantorChoice = 0
    /// Their emergency contact is the guarantor from the start, as on the live form. One long page: they have been in that
    /// section, so it counts as done.
    var guarantorPicked = false
    var gRelation = ""
    var gTitle = ""
    var gName = ""
    var gEmail = ""
    var gDial = Countries.india
    var gMobile = ""
    var gDob: Date? = nil
    var gSameAddress = true
    var gCountry = ""
    var gZip = ""
    var gAddress = ""
    var gCity = ""
    var gState = ""

    // 6 · Pay (the payment page has no agree tick today)
    var saveCard = false

    // 7 · Payment. Kept in memory only, and cleared with the booking.
    var cardNumber = ""
    var cardExpiry = ""
    var cardCvc = ""
    var cardCountry = "India"
    var saveInfo = false
    var linkEmail = ""
    var linkDial = Countries.india
    var linkMobile = ""
    var linkName = ""
    /// How many answer pills the top bar has already revealed, so each new one pops in once.
    var pillsShown = 0

    var firstName: String {
        fullName.split(separator: " ").first.map(String.init) ?? "there"
    }

    var guarantorName: String { guarantorChoice == 0 ? emName : gName }

    /// Sample answers for screenshots (prototype only).
    func fillSample(upTo step: Int) {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        if step >= 1 { fullName = "Priya Sharma"; email = "priya.sharma@gmail.com"; mobile = "9876543210"; reach = ["WhatsApp"] }
        if step >= 2 { dob = f.date(from: "14 Mar 2005"); nationality = "India"; gender = "Female"; residence = "India"
            zip = "700019"; address = "12 Park Street, Ballygunge"; city = "Kolkata"; state = "West Bengal" }
        if step >= 3 { university = "King's College London"; course = "Computer Science"; enrolment = "First Year Undergraduate" }
        if step >= 4 { relation = "Mother"; emTitle = "Mrs"; emName = "Anita Sharma"; emEmail = "anita.sharma@gmail.com"
            emMobile = "9830012345"; emDob = f.date(from: "2 Jun 1976") }
        if step >= 5 { guarantorChoice = 0; guarantorPicked = true }
    }

    var homeLine: String {
        [address, city].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    func binding<T>(_ keyPath: ReferenceWritableKeyPath<Booking, T>) -> Binding<T> {
        Binding(get: { self[keyPath: keyPath] }, set: { self[keyPath: keyPath] = $0 })
    }
}

// MARK: - Reference data (prototype samples)

struct Country: Identifiable, Hashable {
    let name: String
    let flag: String
    let dial: String
    var id: String { name }
}

enum Countries {
    static let all: [Country] = [
        Country(name: "India", flag: "🇮🇳", dial: "+91"),
        Country(name: "United Kingdom", flag: "🇬🇧", dial: "+44"),
        Country(name: "China", flag: "🇨🇳", dial: "+86"),
        Country(name: "Nigeria", flag: "🇳🇬", dial: "+234"),
        Country(name: "Pakistan", flag: "🇵🇰", dial: "+92"),
        Country(name: "Bangladesh", flag: "🇧🇩", dial: "+880"),
        Country(name: "Nepal", flag: "🇳🇵", dial: "+977"),
        Country(name: "Sri Lanka", flag: "🇱🇰", dial: "+94"),
        Country(name: "United Arab Emirates", flag: "🇦🇪", dial: "+971"),
        Country(name: "Saudi Arabia", flag: "🇸🇦", dial: "+966"),
        Country(name: "United States", flag: "🇺🇸", dial: "+1"),
        Country(name: "Canada", flag: "🇨🇦", dial: "+1"),
        Country(name: "Australia", flag: "🇦🇺", dial: "+61"),
        Country(name: "Ireland", flag: "🇮🇪", dial: "+353"),
        Country(name: "Ghana", flag: "🇬🇭", dial: "+233"),
        Country(name: "Kenya", flag: "🇰🇪", dial: "+254"),
        Country(name: "Malaysia", flag: "🇲🇾", dial: "+60"),
        Country(name: "Indonesia", flag: "🇮🇩", dial: "+62"),
        Country(name: "Vietnam", flag: "🇻🇳", dial: "+84"),
        Country(name: "Hong Kong", flag: "🇭🇰", dial: "+852"),
        Country(name: "Singapore", flag: "🇸🇬", dial: "+65"),
        Country(name: "Thailand", flag: "🇹🇭", dial: "+66"),
        Country(name: "France", flag: "🇫🇷", dial: "+33"),
        Country(name: "Germany", flag: "🇩🇪", dial: "+49"),
        Country(name: "Spain", flag: "🇪🇸", dial: "+34"),
        Country(name: "Italy", flag: "🇮🇹", dial: "+39"),
        Country(name: "Turkey", flag: "🇹🇷", dial: "+90"),
        Country(name: "Egypt", flag: "🇪🇬", dial: "+20"),
        Country(name: "South Africa", flag: "🇿🇦", dial: "+27"),
        Country(name: "Brazil", flag: "🇧🇷", dial: "+55"),
    ]
    static let india = all[0]
    static var names: [String] { all.map(\.name) }
    /// For a tight spot. Keeps the flag in front.
    static func short(_ name: String) -> String {
        name.replacingOccurrences(of: "United Arab Emirates", with: "UAE")
            .replacingOccurrences(of: "United Kingdom", with: "UK")
            .replacingOccurrences(of: "United States", with: "US")
    }
    /// The way a passport prints it: India gives INDIAN.
    static func onPassport(_ name: String) -> String { (nationalities[name] ?? "").uppercased() }
    /// Countries left out print it in their own language, so the line just stays as it is for them.
    private static let nationalities = [
        "India": "Indian", "United Kingdom": "British citizen", "China": "Chinese", "Nigeria": "Nigerian", "Pakistan": "Pakistani",
        "Bangladesh": "Bangladeshi", "Nepal": "Nepali", "Sri Lanka": "Sri Lankan", "United States": "United States of America",
        "Canada": "Canadian", "Australia": "Australian", "Ireland": "Irish", "Ghana": "Ghanaian", "Kenya": "Kenyan",
        "Malaysia": "Malaysian", "Indonesia": "Indonesian", "Vietnam": "Vietnamese", "Singapore": "Singapore citizen",
        "Thailand": "Thai", "South Africa": "South African"]
    static func flag(_ name: String) -> String { all.first { $0.name == name }?.flag ?? "🏳️" }
    static func flagged(_ name: String) -> String { name.isEmpty ? "" : "\(flag(name))  \(name)" }
}

enum Samples {
    static let pincodes: [String: (city: String, state: String)] = [
        "700019": ("Kolkata", "West Bengal"),
        "700001": ("Kolkata", "West Bengal"),
        "110001": ("New Delhi", "Delhi"),
        "400001": ("Mumbai", "Maharashtra"),
        "560001": ("Bengaluru", "Karnataka"),
        "600001": ("Chennai", "Tamil Nadu"),
        "500001": ("Hyderabad", "Telangana"),
        "411001": ("Pune", "Maharashtra"),
        "380001": ("Ahmedabad", "Gujarat"),
        "302001": ("Jaipur", "Rajasthan"),
    ]

    static let universities = [
        "King’s College London",
        "University College London (UCL)",
        "Imperial College London",
        "London School of Economics (LSE)",
        "Queen Mary University of London",
        "City St George’s, University of London",
        "University of Westminster",
        "University of Greenwich",
        "Kingston University",
        "Middlesex University",
        "University of the Arts London",
        "Brunel University of London",
        "SOAS University of London",
        "Birkbeck, University of London",
        "London South Bank University",
        "University of East London",
        "Royal Holloway, University of London",
        "Goldsmiths, University of London",
    ]

    // Today's enrolment options.
    static let enrolment = [
        "First Year Undergraduate",
        "Second Year Undergraduate",
        "Third Year Undergraduate",
        "Fourth Year Undergraduate or Above",
        "Postgraduate",
    ]

    static let relations = ["Mother", "Father", "Guardian", "Brother", "Sister", "Spouse", "Other"]
    static let titles = ["Mr", "Mrs", "Ms", "Mx", "Dr"]
}

// MARK: - Helpers

enum Validate {
    static func email(_ s: String) -> Bool {
        s.trimmingCharacters(in: .whitespaces)
            .range(of: #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#, options: .regularExpression) != nil
    }

    static func phone(_ s: String) -> Bool { s.filter(\.isNumber).count >= 7 }

    /// The green tick on every mobile field: it comes at the 10th digit.
    static func mobileTick(_ s: String) -> Bool { s.filter(\.isNumber).count >= 10 }

    static let typos: [String: String] = [
        "gmial.com": "gmail.com", "gmai.com": "gmail.com", "gamil.com": "gmail.com", "gnail.com": "gmail.com",
        "gmail.co": "gmail.com", "gmail.con": "gmail.com", "gmal.com": "gmail.com", "gmail.cm": "gmail.com",
        "yahooo.com": "yahoo.com", "yaho.com": "yahoo.com", "hotmial.com": "hotmail.com",
        "outlok.com": "outlook.com", "iclod.com": "icloud.com",
    ]

    static func suggestion(_ s: String) -> String? {
        let parts = s.lowercased().split(separator: "@", maxSplits: 1)
        guard parts.count == 2, let fix = typos[String(parts[1])] else { return nil }
        return "\(parts[0])@\(fix)"
    }

    static func emailError(_ s: String, show: Bool) -> String? {
        guard show else { return nil }
        if s.trimmingCharacters(in: .whitespaces).isEmpty { return "Enter an email address" }
        return email(s) ? nil : "Check this email, it looks incomplete"
    }

    static func required(_ s: String, _ message: String, show: Bool) -> String? {
        show && s.trimmingCharacters(in: .whitespaces).isEmpty ? message : nil
    }
}

/// What today's bookform asks for before a step can be saved, in the words today's forms use. One list for everything: the
/// fields, the green steps, and Confirm and pay. In the order they are on the page, so the first one is where the page goes.
enum LiveRules {
    static let required = "This field is required"
    static let badEmail = "Invalid email address"
    static let badPhone = "Invalid phone number"
    static let short = "Minimum 2 characters required"
    static let yourself = "Your emergency contact must be someone other than yourself"
    typealias Miss = (key: String, text: String)
    /// Two fields side by side share one place on the page.
    static let place = ["state": "city", "em.title": "em.name", "g.title": "g.name"]
    /// The first fields of a form: there the page goes to its start, heading and all, instead of stopping just short of it.
    static let onTop: Set<String> = ["dob", "nationality", "gender", "residence", "university", "enrolment", "em.name", "em.relation",
                                     "em.dob", "you.name", "you.email", "you.mobile"]

    static func text(_ s: String) -> String? { s.trimmingCharacters(in: .whitespaces).isEmpty ? required : nil }
    static func name(_ s: String) -> String? { text(s) ?? (s.trimmingCharacters(in: .whitespaces).count < 2 ? short : nil) }
    /// Only the first name is needed, as on the enquiry form. A name that starts with a space has just a last name.
    static func firstName(_ full: String) -> String? { name(full.hasPrefix(" ") ? "" : String(full.split(separator: " ").first ?? "")) }
    static func email(_ s: String) -> String? { text(s) ?? (Validate.email(s) ? nil : badEmail) }
    static func phone(_ s: String) -> String? { text(s) ?? (Validate.phone(s) ? nil : badPhone) }

    /// What is still missing or wrong on a step: 0 contact details, 2 Details, 3 Study, 4 Emergency, 5 Guarantor.
    static func misses(_ step: Int, _ b: Booking) -> [Miss] {
        guard Prototype.requireFields else { return [] }
        let all: [(String, String?)]
        switch step {
        case 0:
            all = [("you.name", firstName(b.fullName)), ("you.email", email(b.email)), ("you.mobile", phone(b.mobile))]
        case 2:
            all = [("dob", b.dob == nil ? required : nil), ("gender", text(b.gender)), ("residence", text(b.residence)),
                   ("nationality", text(b.nationality)), ("address", text(b.address)), ("zip", text(b.zip)),
                   ("city", text(b.city)), ("state", text(b.state))]
        case 3:
            // The course can stay empty, as today. Ticking the medical box asks for a few words.
            all = [("university", text(b.university)), ("enrolment", text(b.enrolment)),
                   ("medical", b.medical ? text(b.medicalInfo) : nil)]
        case 4:
            all = [("em.title", text(b.emTitle)), ("em.name", name(b.emName) ?? same(b.emName, b.fullName)),
                   ("em.relation", text(b.relation)), ("em.dob", b.emDob == nil ? required : nil),
                   ("em.mobile", phone(b.emMobile) ?? same(b.emMobile.filter(\.isNumber), b.mobile.filter(\.isNumber))),
                   ("em.email", email(b.emEmail) ?? same(b.emEmail, b.email))]
        case 5 where b.guarantorChoice == 1:
            all = [("g.title", text(b.gTitle)), ("g.name", name(b.gName)), ("g.relation", text(b.gRelation)),
                   ("g.dob", b.gDob == nil ? required : nil), ("g.mobile", phone(b.gMobile)), ("g.email", email(b.gEmail))]
        default: all = []
        }
        return all.compactMap { k, t in t.map { (key: k, text: $0) } }
    }
    private static func same(_ theirs: String, _ yours: String) -> String? {
        let a = theirs.trimmingCharacters(in: .whitespaces).lowercased(), b = yours.trimmingCharacters(in: .whitespaces).lowercased()
        return !a.isEmpty && a == b ? yourself : nil
    }
}

enum Fmt {
    static let dayMonthYear: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        return f
    }()

    static func date(_ d: Date?) -> String { d.map { dayMonthYear.string(from: $0) } ?? "" }

    static func ymd(_ y: Int, _ m: Int, _ d: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: d)) ?? .now
    }

    static func phone(_ digits: String, dial: String) -> String {
        guard dial == "+91", digits.count > 5 else { return digits }
        return String(digits.prefix(5)) + " " + String(digits.dropFirst(5))
    }

    /// Every phone field stops here.
    static let phoneDigits = 10

    static func phoneBinding(_ value: Binding<String>, dial: String) -> Binding<String> {
        Binding(
            get: { phone(value.wrappedValue, dial: dial) },
            set: { value.wrappedValue = String($0.filter(\.isNumber).prefix(phoneDigits)) }
        )
    }

    /// A number picked from contacts can carry its country code, so keep the last ten digits.
    static func phoneFromContact(_ number: String) -> String {
        String(number.filter(\.isNumber).suffix(phoneDigits))
    }
}

enum Haptics {
    // Kept, not made again for every tap: the first one of its kind holds the screen still while it loads.
    @MainActor private static let light = UIImpactFeedbackGenerator(style: .light)
    @MainActor private static let gentle = UIImpactFeedbackGenerator(style: .soft)
    @MainActor private static let notice = UINotificationFeedbackGenerator()
    /// Loads the tap feedback when the app opens, so the first tap moves at once.
    @MainActor static func warm() { light.prepare(); gentle.prepare(); notice.prepare() }
    static func tap() { play { light.impactOccurred() } }
    static func soft() { play { gentle.impactOccurred(intensity: 0.8) } }
    static func error() { play { notice.notificationOccurred(.error) } }
    static func success() { play { notice.notificationOccurred(.success) } }
    private static func play(_ feel: @escaping @MainActor () -> Void) {
        #if targetEnvironment(simulator)
        // Nothing to feel there, and asking for it can hold the screen still.
        return
        #else
        if Thread.isMainThread { MainActor.assumeIsolated { feel() } } else { Task { @MainActor in feel() } }
        #endif
    }
}

@Observable
final class ToastCenter {
    var message: String?
    var icon = "checkmark.circle.fill"
    @ObservationIgnored var task: Task<Void, Never>?

    func show(_ text: String, icon: String = "checkmark.circle.fill") {
        task?.cancel()
        withAnimation(.spring(duration: 0.35)) {
            self.icon = icon
            self.message = text
        }
        task = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { self.message = nil }
        }
    }
}

// MARK: - Prototype switches

enum Prototype {
    /// On since 27 Dec 2026: Save checks the step like the live form does, shows what is missing and goes to the first one.
    /// Start the app with "-freeFlow YES" to walk through without filling anything in.
    static let requireFields = !UserDefaults.standard.bool(forKey: "freeFlow")
    /// The property's name, for every screen. `-testProperty "…"` at launch shows how a long one fits.
    static let property = UserDefaults.standard.string(forKey: "testProperty") ?? "Westfield Court Student Accommodation"
}
