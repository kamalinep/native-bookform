import SwiftUI
import PhotosUI

// MARK: - 2 · Your passport details

struct PassportView: View {
    let edit: Bool
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    @Environment(ToastCenter.self) var toast
    @Environment(\.dismiss) var dismiss
    @FocusState var focus: F?
    enum F: Hashable { case zip, address, city, state }
    enum Sheet: String, Identifiable { case dob, nationality, residence; var id: String { rawValue } }
    @State var sheet: Sheet?
    @State var scanning = false
    @State var pinNote: String?
    @State var pinFound = false
    /// The passport line under Nationality: open while that's the field they're on.
    /// Only one line speaks under a field: once Save has found something missing here, that is the red one.
    var natLine: Bool { guide?.noted == "nationality" && !nav.tried.contains(2) }
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19Look) var v19
    @Environment(\.v19Final) var final
    @Environment(\.v19Folding) var folding
    @Environment(\.v19Editing) var editing
    @Environment(PassportRead.self) var passport: PassportRead?

    /// Field order for the guide: (scroll id, filled, text field or nil for a picker).
    var guideOrder: [(key: String, filled: Bool, field: F?)] {
        let about: [(key: String, filled: Bool, field: F?)] = [
            ("dob", booking.dob != nil, nil), ("nationality", !booking.nationality.isEmpty, nil),
            ("gender", !booking.gender.isEmpty, nil)]
        let residence: (key: String, filled: Bool, field: F?) = ("residence", !booking.residence.isEmpty, nil)
        let zip: (key: String, filled: Bool, field: F?) = ("zip", !booking.zip.isEmpty, .zip)
        let address: (key: String, filled: Bool, field: F?) = ("address", !booking.address.isEmpty, .address)
        let cityState: [(key: String, filled: Bool, field: F?)] = [
            ("city", !booking.city.isEmpty, .city), ("state", !booking.state.isEmpty, .state)]
        // The card first, then nationality and what they type, one box each.
        if final { return [about[0], about[2], residence, about[1], address, zip] + cityState }
        // Same order as on screen: the one-page card puts the address first.
        return about + (onePage ? [address, residence, zip] : [residence, zip, address]) + cityState
    }

    /// Go to the next empty field; with nothing left, hand over to the next part.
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
            guide.finish(section: 0)
        }
    }

    /// One long page: the guide says which field is next, and this opens it.
    func open(_ key: String) {
        switch key {
        case "address": focus = .address
        case "zip": focus = .zip
        case "city": focus = .city
        case "state": focus = .state
        default: focus = nil; sheet = Sheet(rawValue: key)
        }
    }

    func key(_ f: F) -> String {
        switch f {
        case .zip: "zip"
        case .address: "address"
        case .city: "city"
        case .state: "state"
        }
    }

    var isIndia: Bool { booking.residence == "India" }

    /// What today's form says about a field, once Save has found something missing here.
    func wrong(_ key: String) -> String? {
        LiveRules.shown(key, on: 2, booking, nav, folding ? guide : nil)
    }
    var dobError: String? { wrong("dob") }
    var natError: String? { wrong("nationality") }
    var genderError: String? { wrong("gender") }
    var resError: String? { wrong("residence") }
    var zipError: String? { wrong("zip") }
    var addressError: String? { wrong("address") }
    var cityError: String? { wrong("city") }
    var stateError: String? { wrong("state") }

    var body: some View {
        StepScreen(title: "Your application details",
                   subtitle: "We need these for your tenancy contract. Snap your passport and we’ll fill them in for you.",
                   cta: edit ? "Save" : "Continue", ctaIcon: edit ? "checkmark" : "arrow.right",
                   progress: edit ? nil : 1,
                   onContinue: next) { _ in
            // Changing one thing doesn't need the passport again.
            if !editing {
                ShortcutCard(icon: "camera.fill", title: "Fill in from your passport",
                             subtitle: "2 photos: the photo page, then the last page") {
                    if final, let passport { focus = nil; passport.open() } else { scanning = true }
                }
            }

            if final {
                finalFields
            } else if onePage {
                groupedFields
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    dobBox
                    natBox
                    if v19 {
                        V19GenderBox(selection: booking.binding(\.gender), error: genderError).fieldSpot("gender")
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Gender").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.v10Ink)
                            ChipGroup(options: ["Female", "Male", "Other"], selection: booking.binding(\.gender), error: genderError)
                        }
                        .padding(.top, 4)
                        .fieldSpot("gender")
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    resBox
                    zipBox
                    pinNoteView
                    addressBox
                    HStack(alignment: .top, spacing: 10) { cityBox; stateBox }.fieldSpot("city")
                }
                .padding(.top, v19 ? 8 : 0)
            }
        }
        .modifier(KeyboardNav(focus: $focus, order: onePage ? [.address, .zip, .city, .state] : [.zip, .address, .city, .state], key: folding ? key : nil))
        .onAppear { guide?.openers[2] = open }
        .sheet(item: $sheet, onDismiss: { guide?.uncovered() }) { which in
            switch which {
            case .dob:
                DateSheet(title: "Your date of birth", date: booking.binding(\.dob), defaultDate: Fmt.ymd(2005, 1, 1),
                          range: Fmt.ymd(1950, 1, 1)...Fmt.ymd(2012, 12, 31))
            case .nationality:
                OptionSheet(title: "Nationality", options: Countries.names, selection: booking.binding(\.nationality),
                            searchable: true, flags: true)
            case .residence:
                OptionSheet(title: "Country of residence", options: Countries.names, selection: booking.binding(\.residence),
                            searchable: true, flags: true)
            }
        }
        .fullScreenCover(isPresented: $scanning) {
            PassportScanView { fillFromPassport() }
        }
        .onChange(of: booking.zip) { _, zip in
            // The passport brings the city and state itself.
            if passport?.filling == true { pinNote = nil } else { lookUp(zip) }
        }
        // The passport had no address, so that's the one thing left: the outline waits there, without a keyboard jumping up.
        .onChange(of: passport?.addressLeft) { _, n in
            guard n != nil else { return }
            let key = booking.residence.isEmpty ? "residence" : "address"
            folding ? guide?.visit(key) : guide?.ring(key)
        }
        // Filled in, so nothing is waiting for them: the outline goes.
        .onChange(of: passport?.filled) { _, f in
            if f?.contains(.photo) == true { guide?.drop() }
            // All of it is in: a moment to look at it, then the section closes.
            if folding, f?.isEmpty == false, guide?.missing(2).isEmpty == true { guide?.carryOn(2, in: 0.95) }
        }
        // The guide: a picked value or chip moves them on; a focused field comes up to the top.
        .onChange(of: sheet) { old, new in
            if folding {
                if new != nil { guide?.covered = true; return }
                guard let old, guideOrder.first(where: { $0.key == old.rawValue })?.filled == true else { return }
                // Nationality waits a beat longer, so they can read it the way their passport has it.
                guide?.soon(old == .nationality ? 0.7 : 0.16) { guide?.onward(from: old.rawValue) }
                return
            }
            guard guide != nil, new == nil, let old else { return }
            let key = old.rawValue
            if guideOrder.first(where: { $0.key == key })?.filled == true {
                // Nationality waits a beat longer, so they can read it the way their passport has it.
                let reads = final && old == .nationality
                DispatchQueue.main.asyncAfter(deadline: .now() + (reads ? 1.4 : 0.3)) {
                    if reads, guide?.current != key || focus != nil || sheet != nil { return }
                    advance(after: key)
                }
            }
        }
        .onChange(of: booking.gender) { _, g in if guide != nil, !folding, !g.isEmpty { advance(after: "gender") } }
        .onChange(of: focus) { was, f in
            if folding, let was { guide?.leave(key(was)) }
            if let f { guide?.point(at: key(f)) }
        }
        .onChange(of: guide?.entered) { _, e in if e?.key == "0" { advance(after: nil) } }
    }

    // MARK: Fields (shared by both layouts)

    var dobBox: some View {
        PickerBox(label: "Your date of birth", value: Fmt.date(booking.dob), placeholder: "DD / MM / YYYY",
                  icon: "calendar", error: dobError, guideKey: "dob") { focus = nil; sheet = .dob }
            .marked("dob")
            .fieldSpot("dob")
    }
    /// In its own box the words come under it, once.
    var natBox: some View {
        PickerBox(label: "Nationality", value: Countries.flagged(booking.nationality), error: final ? nil : natError, guideKey: "nationality") {
            focus = nil; sheet = .nationality
        }
        .fieldSpot("nationality")
    }
    var resBox: some View {
        PickerBox(label: "Country of residence", value: Countries.flagged(booking.residence), error: resError, guideKey: "residence") {
            focus = nil; sheet = .residence
        }
        .marked("residence")
        .fieldSpot("residence")
    }
    var zipBox: some View {
        FieldBox(label: "Zipcode / Pincode", placeholder: isIndia ? "e.g. 700019" : "e.g. SW8 2LE",
                 text: zipBinding, focus: $focus, id: .zip,
                 keyboard: isIndia ? .numberPad : .asciiCapable, contentType: .postalCode, caps: .characters,
                 autocorrect: false, error: zipError) { advance(after: "zip", else: .address) }
            .fieldSpot("zip")
    }
    var addressBox: some View {
        FieldBox(label: "Your full address", placeholder: "e.g. 12 Park Street, Ballygunge", text: booking.binding(\.address),
                 focus: $focus, id: .address, contentType: .fullStreetAddress, caps: .words, error: addressError) { advance(after: "address", else: .city) }
            .fieldSpot("address")
    }
    var cityBox: some View {
        FieldBox(label: "City", placeholder: "City", text: booking.binding(\.city), focus: $focus, id: .city,
                 contentType: .addressCity, caps: .words, error: cityError) { advance(after: "city", else: .state) }
    }
    var stateBox: some View {
        FieldBox(label: "State / Province", placeholder: "State", text: booking.binding(\.state), focus: $focus, id: .state,
                 contentType: .addressState, caps: .words, submit: .done, error: stateError) { advance(after: "state") }
    }
    @ViewBuilder var pinNoteView: some View {
        if let pinNote {
            HStack(spacing: 6) {
                Image(systemName: pinFound ? "checkmark.circle.fill" : "info.circle.fill").font(.system(size: 13))
                Text(pinNote).font(.sauce(size: 13, weight: .medium))
            }
            .foregroundStyle(pinFound ? Theme.okDark : Theme.ink3)
            .transition(.opacity)
        }
    }

    /// Picked and never wrong: one card, each name with its answer under it. Nationality has to match the passport, so it
    /// has a box of its own, like everything they type.
    @ViewBuilder var finalFields: some View {
        V19Card(soft: true) {
            dobBox.modifier(PassportWash(key: "dob"))
            V19Hairline()
            V19GenderRow(selection: booking.binding(\.gender)).modifier(PassportWash(key: "gender")).fieldSpot("gender")
            V19Hairline()
            resBox.modifier(PassportWash(key: "residence"))
        }
        VStack(spacing: 0) {
            V19Single(error: natError) { natBox.modifier(PassportWash(key: "nationality")) }.marked("nationality")
            PassportLine(key: "nationality", on: natLine, rest: "Same as your passport, for a smooth check-in", lead: "On your passport:",
                         printed: Countries.onPassport(booking.nationality))
        }
        V19Single(error: addressError) {
            addressBox
                .v19Ring(focus == .address || (focus == nil && booking.address.isEmpty && guide?.current == "address"))
                .modifier(PassportWash(key: "address"))
        }
        .marked("address")
        VStack(alignment: .leading, spacing: 8) {
            V19Single(error: zipError) { zipBox.modifier(PassportWash(key: "zip")) }.marked("zip")
            pinNoteView
        }
        HStack(alignment: .top, spacing: 16) {
            V19Single(error: cityError) { cityBox.modifier(PassportWash(key: "city")) }.marked("city")
            V19Single(error: stateError) { stateBox.modifier(PassportWash(key: "state")) }.marked("state")
        }
        .fieldSpot("city")
    }

    /// One-page bookform: Airbnb-style cards. About you, then the home address (address first).
    @ViewBuilder var groupedFields: some View {
        V19Card {
            dobBox.modifier(PassportWash(key: "dob"))
            V19Hairline()
            natBox.modifier(PassportWash(key: "nationality"))
            V19Hairline()
            V19GenderRow(selection: booking.binding(\.gender)).modifier(PassportWash(key: "gender")).fieldSpot("gender")
        }
        VStack(alignment: .leading, spacing: 8) {
            V19Card {
                addressBox
                    .v19Ring(focus == .address && addressError == nil || (focus == nil && booking.address.isEmpty && guide?.current == "address"))
                    .modifier(PassportWash(key: "address"))
                V19Hairline()
                resBox.modifier(PassportWash(key: "residence"))
                V19Hairline()
                zipBox.modifier(PassportWash(key: "zip"))
                V19Hairline()
                HStack(spacing: 0) {
                    cityBox.modifier(PassportWash(key: "city"))
                    V19Hairline(vertical: true)
                    stateBox.modifier(PassportWash(key: "state"))
                }
                    .fixedSize(horizontal: false, vertical: true)
                    .fieldSpot("city")
            }
            pinNoteView
        }
    }

    var zipBinding: Binding<String> {
        Binding(get: { booking.zip }, set: { value in
            booking.zip = isIndia ? String(value.filter(\.isNumber).prefix(6)) : String(value.uppercased().prefix(10))
        })
    }

    func lookUp(_ zip: String) {
        guard isIndia, zip.count == 6 else {
            withAnimation { pinNote = nil }
            return
        }
        if let match = Samples.pincodes[zip] {
            withAnimation {
                booking.city = match.city
                booking.state = match.state
                pinFound = true
                pinNote = "City and state filled from your pincode"
            }
            Haptics.tap()
            if folding { if focus == .zip { guide?.onward(from: "zip", in: 0.26) } }
            else if focus == .zip { advance(after: "zip", else: .address) }
        } else {
            withAnimation {
                pinFound = false
                pinNote = "Prototype knows a few pincodes, like 700019 or 110001. Type your city and state."
            }
            if folding, focus == .zip { guide?.onward(from: "zip", in: 0.26) }
        }
    }

    func fillFromPassport() {
        withAnimation {
            booking.dob = Fmt.ymd(2005, 3, 14)
            booking.nationality = "India"
            booking.gender = "Female"
            booking.residence = "India"
            booking.zip = "700019"
            booking.address = "12 Park Street, Ballygunge"
            booking.city = "Kolkata"
            booking.state = "West Bengal"
        }
        toast.show("Filled from your passport. Check it’s right.")
    }

    func next(_ proxy: ScrollViewProxy) {
        focus = nil
        if folding { guide?.press(2); return }
        guard nav.check(2, guide: guide) else { return }
        if edit { dismiss() } else { nav.push(.studies(edit: false)) }
    }
}

// MARK: - Passport photo (simulated: the simulator has no camera)

struct PassportScanView: View {
    let onFinish: () -> Void
    @Environment(\.dismiss) var dismiss
    @State var page = 1
    @State var phase: Phase = .aim
    @State var sweep = false
    @State var photoItem: PhotosPickerItem?
    enum Phase { case aim, reading, read }

    init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }

    var readItems: [(String, String)] {
        page == 1
            ? [("Date of birth", "14 Mar 2005"), ("Nationality", "India"), ("Gender", "Female")]
            : [("Address", "12 Park Street, Ballygunge"), ("Pincode", "700019"), ("City", "Kolkata"), ("State", "West Bengal")]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 40, height: 40).background(.white.opacity(0.15), in: Circle())
                    }
                    Spacer()
                    Text("Photo \(page) of 2").font(.sauce(size: 14, weight: .medium)).foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                VStack(spacing: 6) {
                    Text(page == 1 ? "Your photo page" : "The last page").font(.sauce(size: 24, weight: .bold))
                    Text(subtitle).font(.sauce(size: 15)).opacity(0.75).multilineTextAlignment(.center)
                }
                .foregroundStyle(.white)
                .padding(.top, 20)
                .padding(.horizontal, 24)

                frame.padding(.horizontal, 24).padding(.top, 26)

                if phase == .read {
                    readList.padding(.horizontal, 24).padding(.top, 18)
                } else {
                    tips.padding(.top, 20)
                }
                Spacer()
                controls.padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: photoItem) { _, item in if item != nil { capture() } }
    }

    var subtitle: String {
        switch phase {
        case .read: return "Got it. Check these look right."
        case .reading: return "Reading your passport…"
        case .aim: return page == 1 ? "Fit the page with your photo inside the frame" : "Now the page with your address"
        }
    }

    var frame: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.white.opacity(0.06))
            .frame(height: 220)
            .overlay { DocumentSketch(page: page).padding(18).opacity(phase == .read ? 0.35 : 0.9) }
            .overlay(alignment: .top) {
                if phase == .reading {
                    LinearGradient(colors: [.clear, Theme.brand.opacity(0.75), .clear], startPoint: .top, endPoint: .bottom)
                        .frame(height: 44)
                        .offset(y: sweep ? 176 : 0)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) { sweep = true }
                        }
                        .onDisappear { sweep = false }
                }
            }
            .overlay {
                if phase == .read {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 58))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Theme.ok)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(phase == .read ? Theme.ok : .white.opacity(0.9), lineWidth: 3)
            )
    }

    var tips: some View {
        HStack(spacing: 22) {
            tip("sun.max", "No glare")
            tip("viewfinder", "All 4 corners")
            tip("hand.raised", "Hold still")
        }
    }

    func tip(_ icon: String, _ text: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 18))
            Text(text).font(.sauce(size: 12, weight: .medium))
        }
        .foregroundStyle(.white.opacity(0.75))
    }

    var readList: some View {
        VStack(spacing: 0) {
            ForEach(readItems, id: \.0) { item in
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.mint)
                    Text(item.0).foregroundStyle(.white.opacity(0.65))
                    Spacer()
                    Text(item.1).foregroundStyle(.white).fontWeight(.semibold)
                }
                .font(.sauce(size: 15))
                .padding(.vertical, 10)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .transition(.opacity)
    }

    @ViewBuilder var controls: some View {
        if phase == .read {
            VStack(spacing: 12) {
                PrimaryButton(title: page == 1 ? "Next: the last page" : "Use these details", icon: "arrow.right") {
                    Haptics.tap()
                    if page == 1 {
                        withAnimation { page = 2; phase = .aim }
                    } else {
                        onFinish()
                        dismiss()
                    }
                }
                Button("Retake") { withAnimation { phase = .aim } }
                    .font(.sauce(size: 15, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, 20)
        } else {
            VStack(spacing: 14) {
                HStack {
                    PhotosPicker(selection: $photoItem, matching: .images) { side("photo.on.rectangle", "Photos") }
                    Spacer()
                    Button { capture() } label: {
                        ZStack {
                            Circle().strokeBorder(.white, lineWidth: 4).frame(width: 78, height: 78)
                            Circle().fill(.white).frame(width: 64, height: 64)
                            if phase == .reading { ProgressView().tint(.black) }
                        }
                    }
                    .buttonStyle(PressStyle())
                    .disabled(phase == .reading)
                    Spacer()
                    Button { dismiss() } label: { side("keyboard", "Type it in") }
                }
                .padding(.horizontal, 36)
                Text("Prototype: the simulator has no camera. Tap the shutter, or pick any picture from Photos.")
                    .font(.sauce(size: 12))
                    .foregroundStyle(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }
        }
    }

    func side(_ icon: String, _ text: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 20))
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.14), in: Circle())
            Text(text).font(.sauce(size: 12, weight: .medium))
        }
        .foregroundStyle(.white)
    }

    func capture() {
        guard phase == .aim else { return }
        Haptics.tap()
        withAnimation { phase = .reading }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.spring(duration: 0.4)) { phase = .read }
            Haptics.success()
            photoItem = nil
        }
    }
}

/// A simple drawing of a passport page so the frame isn't empty.
struct DocumentSketch: View {
    let page: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if page == 1 {
                HStack(alignment: .top, spacing: 14) {
                    RoundedRectangle(cornerRadius: 6).fill(.white.opacity(0.18)).frame(width: 74, height: 92)
                        .overlay(Image(systemName: "person.fill").font(.system(size: 34)).foregroundStyle(.white.opacity(0.35)))
                    VStack(alignment: .leading, spacing: 9) {
                        bar(120); bar(90); bar(140); bar(70); bar(110)
                    }
                }
                Spacer(minLength: 0)
                Text(String(repeating: "<", count: 30)).font(.system(size: 13, design: .monospaced))
                Text(String(repeating: "<", count: 30)).font(.system(size: 13, design: .monospaced))
            } else {
                bar(80)
                bar(220)
                bar(180)
                bar(150)
                Spacer(minLength: 0)
                bar(120)
                bar(200)
            }
        }
        .foregroundStyle(.white.opacity(0.5))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    func bar(_ width: CGFloat) -> some View {
        Capsule().fill(.white.opacity(0.22)).frame(width: width, height: 8)
    }
}
