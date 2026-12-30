import SwiftUI

// MARK: - Fill the page from a passport (Figma "3 · details · scan, camera, upload, filled")
//
// "Scan passport to autofill" brings up a sheet with a small passport that opens to the two pages we need.
// Open camera turns that same picture into the camera, which takes both pages by itself. Upload takes two photos or
// one PDF. Then the sheet goes down and the whole page fills in from top to bottom, address included.
// Some passports have no address: one tap skips that page, and only the address is left to type.
//
// Prototype: the camera, the photos and the passport are drawn samples. Nothing is photographed, read or sent.

@Observable final class PassportRead {
    enum Stage { case start, camera, reading, pick }
    enum Page: Hashable { case photo, address }
    struct Pose: Equatable {
        var x: CGFloat = 0, y: CGFloat = 0, turn = 0.0, scale: CGFloat = 0.93
        static let far = Pose(x: 26, y: -34, turn: -8, scale: 0.67)
        static let turning = Pose(x: 6, y: 14, turn: -1.5, scale: 0.82)
        static let close = Pose()
    }

    /// The sheet is in place under the screen, so opening it only has to move it.
    var built = false
    var up = false
    var stage = Stage.start
    var title = "Scan your passport"
    var sub = "Photo page"
    var hint = "Find the page with your photo"
    var skip = "Type them in instead"

    // The small passport: degrees each leaf has turned.
    var cover = 0.0
    var leaf = 0.0
    // The camera.
    var pose = Pose.far
    var second = false
    var turned = 0.0
    var ghost = true
    var still = false
    var blank = false
    var marks: Page?
    var flash = 0
    // The upload.
    var files = false
    var chosen: [String] = []

    /// What's on the page now came from these pages of the passport.
    var filled: Set<Page> = []
    /// The fields being filled right now: a soft green passes over them.
    var lit: Set<String> = []
    /// True while the page fills in, so nothing else reacts to the new values.
    @ObservationIgnored var filling = false
    /// Goes up when only the address is left to type.
    var addressLeft = 0
    @ObservationIgnored private var got: Set<Page> = []
    @ObservationIgnored private var run: Task<Void, Never>?

    /// Above the fields: what to do, or what's left.
    var line: String {
        switch (filled.contains(.photo), filled.contains(.address)) {
        case (true, true): "Review your details"
        case (true, false): "Add your address"
        case (false, true): "Add the remaining details"
        default: "or enter manually"
        }
    }

    // MARK: Opening and closing

    /// While they read the page: the pictures are made ready and the sheet is put together under the screen,
    /// so tapping only has to move it.
    func warm() {
        guard !built, run == nil else { return }
        play { [self] in
            await PassportArt.prepare()
            try await rest(0.6)
            built = true
            // The camera is put together once out of sight, so opening it later doesn't hold anything up.
            try await rest(0.4)
            stage = .camera
            try await rest(0.4)
            startOver()
        }
    }

    /// Back to the first picture. Done under the screen, never while it can be seen.
    private func startOver() {
        stage = .start
        words("Scan your passport", "Photo page")
        hint = "Find the page with your photo"; skip = "Type them in instead"
        cover = 0; leaf = 0; files = false; chosen = []; got = []
        resetCamera()
    }

    func open() {
        run?.cancel()
        let ready = built
        startOver()
        built = true
        play { [self] in
            try await rest(ready ? 0.01 : 0.12)
            withAnimation(RoomMotion.card) { up = true }
            try await rest(0.5)
            withAnimation(Self.flip) { cover = 180 }
            // The photo page, then the address page, and round again until they choose.
            while !UIAccessibility.isReduceMotionEnabled {
                try await rest(2.6)
                withAnimation(Self.flip) { leaf = 180 }
                sub = "Address page"
                try await rest(2.9)
                withAnimation(Self.flip) { leaf = 0 }
                sub = "Photo page"
            }
        }
    }

    func close() {
        withAnimation(RoomMotion.card) { up = false }
        play { [self] in
            try await rest(0.7)
            startOver()
        }
    }

    // MARK: Camera

    func openCamera(_ b: Booking) {
        got = []
        resetCamera()
        stage = .camera
        words("Photo page", "1 of 2")
        hint = "Find the page with your photo"; skip = "Type them in instead"
        play { [self] in
            try await rest(1.3)
            hint = "Move a little closer"
            withAnimation(.easeOut(duration: 0.4)) { ghost = false }
            try await rest(0.3)
            withAnimation(Self.move(1.25)) { pose = .close }
            try await rest(1.25)
            hint = "Hold still"
            try await rest(0.65)
            try await take(.photo, holding: 1.0)

            words("Address page", "2 of 2 · Usually the last page")
            hint = "Turn to your address page"; skip = "My passport has no address"
            second = true
            withAnimation(.easeOut(duration: 0.3)) { marks = nil; ghost = true; still = false }
            withAnimation(Self.move(0.7)) { pose = .turning }
            try await rest(0.42)
            withAnimation(Self.flip) { turned = 180 }
            try await rest(1.5)
            withAnimation(.easeOut(duration: 0.4)) { ghost = false }
            withAnimation(Self.move(1.0)) { pose = .close }
            try await rest(0.9)
            hint = "Hold still"
            try await rest(0.65)
            try await take(.address, holding: 1.05)
            try await land(b)
        }
    }

    private func take(_ p: Page, holding: Double) async throws {
        Haptics.soft()
        flash += 1
        withAnimation(.easeOut(duration: 0.2)) { still = true }
        hint = "Got it"
        try await rest(0.24)
        marks = p
        got.insert(p)
        try await rest(holding)
    }

    /// "Type them in instead" on the first page, "My passport has no address" on the second.
    func skipPage(_ b: Booking) {
        if got.contains(.photo) { play { [self] in try await land(b) } } else { close() }
    }

    // MARK: Upload

    func openUpload() {
        run?.cancel()
        stage = .pick
        files = false; chosen = []
        words("Upload your passport", "Photo page and address page")
    }

    func show(files on: Bool) {
        withAnimation(.smooth(duration: 0.35)) { files = on }
        sub = on ? "One PDF or two photos" : "Photo page and address page"
    }

    func toggle(_ id: String) {
        withAnimation(.smooth(duration: 0.22)) {
            if let i = chosen.firstIndex(of: id) { chosen.remove(at: i) } else { chosen.append(id) }
        }
    }

    func useChosen(_ b: Booking) {
        read((chosen.contains("photo") ? [.photo] : []) + (chosen.contains("address") ? [.address] : []), b)
    }

    func read(_ pages: [Page], _ b: Booking) {
        got = []
        resetCamera()
        pose = .close; ghost = false; still = true; blank = pages.isEmpty
        if pages.first == .address { second = true; turned = 180 }
        stage = .reading
        words("Reading your passport", pages.count > 1 ? "Page 1 of 2" : "This takes a moment")
        hint = "Reading it"
        play { [self] in
            guard !pages.isEmpty else {
                try await rest(0.9)
                Haptics.error()
                stage = .pick; chosen = []
                words("Passport page not found", "Choose the photo page and address page")
                return
            }
            try await rest(0.52)
            for (n, p) in pages.enumerated() {
                if n > 0 {
                    withAnimation(.easeOut(duration: 0.25)) { marks = nil }
                    second = true
                    withAnimation(Self.flip) { turned = 180 }
                    sub = "Page 2 of 2"
                    try await rest(1.15)
                }
                marks = p
                got.insert(p)
                try await rest(0.95)
            }
            hint = "Got it"
            try await rest(0.42)
            try await land(b)
        }
    }

    // MARK: Filling the page

    /// The sheet goes down, then the fields fill in one after another, top to bottom.
    private func land(_ b: Booking) async throws {
        let pages = got
        withAnimation(RoomMotion.card) { up = false }
        try await rest(0.43)
        guard !pages.isEmpty else { return }
        filling = true
        defer { filling = false }
        var steps: [(String, () -> Void)] = []
        let photo = pages.contains(.photo), home = pages.contains(.address)
        if photo { steps += [("dob", { b.dob = Fmt.ymd(2005, 3, 14) }), ("gender", { b.gender = "Female" })] }
        if home { steps.append(("residence", { b.residence = "India" })) }
        if photo { steps.append(("nationality", { b.nationality = "India" })) }
        if home {
            steps += [("address", { b.address = "12 Park Street, Ballygunge" }), ("zip", { b.zip = "700019" }),
                      ("city", { b.city = "Kolkata" }), ("state", { b.state = "West Bengal" })]
        }
        for (key, fill) in steps {
            withAnimation(.easeOut(duration: 0.3)) { fill(); _ = lit.insert(key) }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.4))
                withAnimation(.easeOut(duration: 1.1)) { _ = lit.remove(key) }
            }
            try await rest(0.115)
        }
        Haptics.success()
        // An address from an earlier scan stays, so it still counts.
        withAnimation(.easeOut(duration: 0.25)) { filled = b.address.isEmpty ? pages : filled.union(pages) }
        try await rest(0.35)
        if b.address.isEmpty { addressLeft += 1 }
        startOver()
    }

    // MARK: Helpers

    static let flip = Animation.timingCurve(0.5, 0.05, 0.2, 1, duration: 1.05)
    static func move(_ s: Double) -> Animation { .timingCurve(0.45, 0.05, 0.2, 1, duration: s) }

    private func words(_ a: String, _ b: String) { title = a; sub = b }
    private func resetCamera() {
        pose = .far; second = false; turned = 0; ghost = true; still = false; blank = false; marks = nil
    }
    private func rest(_ s: Double) async throws { try await Task.sleep(for: .seconds(s)) }
    private func play(_ steps: @escaping @MainActor () async throws -> Void) {
        run?.cancel()
        run = Task { @MainActor in try? await steps() }
    }
}

/// The sample passport's pictures, ready before the sheet needs them.
enum PassportArt {
    @MainActor private static var ready: [String: UIImage] = [:]
    private static let names = ["photo", "address", "inside", "cover", "desk", "desk-2"]
    /// The phone's own photos: the two passport pages and some that aren't. All samples.
    static let shots = [("room1", "Room-deluxe1"), ("photo", "Passport-desk"), ("room2", "Room-bronze"),
                        ("address", "Passport-desk-2"), ("room3", "Room-gold"), ("room4", "Room-silver")]

    @MainActor static func prepare() async {
        for n in names.map({ "Passport-" + $0 }) where ready[n] == nil {
            if let raw = UIImage(named: n) { ready[n] = await raw.byPreparingForDisplay() }
        }
        // Small ones for the upload grid, so it never opens a full size photo.
        for (_, n) in shots where ready["small " + n] == nil {
            if let raw = UIImage(named: n) { ready["small " + n] = await raw.byPreparingThumbnail(ofSize: CGSize(width: 660, height: 660 * raw.size.height / raw.size.width)) }
        }
    }
    @MainActor static func image(_ n: String) -> Image { ready["Passport-" + n].map(Image.init(uiImage:)) ?? Image("Passport-\(n)") }
    @MainActor static func small(_ n: String) -> Image { ready["small " + n].map(Image.init(uiImage:)) ?? Image(n) }
}

// MARK: - The sheet

struct V19PassportSheet: View {
    @Environment(PassportRead.self) var read
    @Environment(Booking.self) var booking
    @State private var drag: CGFloat = 0

    private var live: Bool { read.stage == .camera || read.stage == .reading }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(hex: 0x111827)
                .opacity(read.up ? 0.48 * (1 - max(0, min(1, drag / 600))) : 0)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { close() }
                .allowsHitTesting(read.up)
                .accessibilityHidden(true)
            RisingSheet(on: read.up, drag: drag, close: close, content: content)
                .gesture(
                    DragGesture(minimumDistance: 10)
                        .onChanged { v in drag = v.translation.height > 0 ? v.translation.height : v.translation.height * 0.12 }
                        .onEnded { v in
                            if v.translation.height > 100 || v.velocity.height > 500 { close() } else { withAnimation(RoomMotion.card) { drag = 0 } }
                        }
                )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .onChange(of: read.up) { _, up in if !up { withAnimation(RoomMotion.card) { drag = 0 } } }
    }

    private func close() { Haptics.tap(); read.close() }

    private var content: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                PassportWords(text: read.title, font: .sauce(size: 20, weight: .semibold), color: V19.heading).frame(height: Sauce.line(20))
                PassportWords(text: read.sub, font: .sauce(size: 14), color: V19.grey).frame(height: Sauce.line(14))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ZStack {
                ZStack {
                    V19.soft
                    PassportBook().opacity(live ? 0 : 1)
                    if live { PassportCamera().transition(.opacity) }
                }
                .animation(.easeOut(duration: 0.35), value: live)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .modifier(PassportLayer(on: read.stage != .pick))
                PassportPicker().modifier(PassportLayer(on: read.stage == .pick))
            }
            .frame(height: 264)
            .padding(.top, 20)
            ZStack(alignment: .top) {
                VStack(spacing: 12) {
                    main("Open camera") { read.openCamera(booking) }
                    second("Upload a photo or PDF", icon: "upload") { read.openUpload() }
                }
                .modifier(PassportLayer(on: read.stage == .start))
                VStack(spacing: 12) {
                    PassportWords(text: read.hint, font: .sauce(size: 16, weight: .semibold), color: V19.ink, center: true)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(V19.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityAddTraits(.updatesFrequently)
                    Button { Haptics.tap(); read.skipPage(booking) } label: {
                        PassportWords(text: read.skip, font: .sauce(size: 16, weight: .semibold), color: V19.ink, center: true)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .opacity(read.stage == .reading ? 0 : 1)
                }
                .modifier(PassportLayer(on: live))
                VStack(spacing: 12) {
                    main(read.chosen.isEmpty ? "Pick your photos" : "Use \(read.chosen.count) photo\(read.chosen.count > 1 ? "s" : "")") { read.useChosen(booking) }
                        .disabled(read.chosen.isEmpty)
                        .opacity(read.files ? 0 : (read.chosen.isEmpty ? 0.4 : 1))
                        .animation(.easeOut(duration: 0.18), value: read.files)
                        .allowsHitTesting(!read.files)
                        .accessibilityHidden(read.files)
                    plain("Use the camera instead") { read.openCamera(booking) }
                }
                .modifier(PassportLayer(on: read.stage == .pick))
            }
            .padding(.top, 16)
            .padding(.bottom, 8)
        }
    }

    private func main(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); action() } label: {
            PassportWords(text: title, font: .sauce(size: 16, weight: .semibold), color: .white, center: true)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(V19.cta, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
    private func second(_ title: String, icon: String, _ action: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 8) {
                Pika(icon, 20)
                Text(title).font(.sauce(size: 16, weight: .semibold))
            }
            .foregroundStyle(V19.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color(hex: 0xF2F2F3), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
    private func plain(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); action() } label: {
            Text(title).font(.sauce(size: 16, weight: .semibold)).foregroundStyle(V19.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}

/// One line of words that changes: the old ones are gone before the new ones come.
struct PassportWords: View {
    let text: String
    let font: Font
    let color: Color
    var center = false
    var body: some View {
        ZStack(alignment: center ? .center : .leading) {
            Text(text).font(font).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.85)
                .id(text)
                .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.18).delay(0.12)),
                                        removal: .opacity.animation(.easeOut(duration: 0.1))))
        }
        .animation(.linear(duration: 0.3), value: text)
    }
}

/// Buttons and pictures that take turns in the same place.
struct PassportLayer: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .animation(on ? .easeOut(duration: 0.22).delay(0.1) : .easeOut(duration: 0.1), value: on)
            .allowsHitTesting(on)
            .accessibilityHidden(!on)
    }
}

// MARK: - The small passport

/// A page or a cover that turns up from its top edge, away from the reader's side.
struct PassportLeaf<Front: View>: View, Animatable {
    var angle: Double
    let size: CGSize
    @ViewBuilder let front: Front
    var animatableData: Double { get { angle } set { angle = newValue } }

    var body: some View {
        ZStack {
            front.opacity(angle < 90 ? 1 : 0)
            PassportArt.image("inside").resizable().scaleEffect(y: -1).opacity(angle < 90 ? 0 : 1)
        }
        // Paper is never see-through: one side goes and the other comes at the same moment, edge on.
        .animation(nil, value: angle < 90)
        .overlay(Color.black.opacity(0.16 * sin(angle * .pi / 180)))
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        .rotation3DEffect(.degrees(angle), axis: (x: 1, y: 0, z: 0), anchor: .top, perspective: 0.28)
    }
}

struct PassportBook: View {
    @Environment(PassportRead.self) var read
    private let page = CGSize(width: 300, height: 211)

    var body: some View {
        ZStack(alignment: .top) {
            PassportArt.image("address").resizable().frame(width: page.width, height: page.height)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(V19.ink.opacity(0.1), lineWidth: 1))
                .overlay(alignment: .topLeading) { mark(190, 56, on: read.leaf > 0).offset(x: 8, y: 76) }
            PassportLeaf(angle: read.leaf, size: page) {
                PassportArt.image("photo").resizable()
                    .overlay(alignment: .bottom) { mark(286, 42, on: read.cover > 0 && read.leaf == 0).padding(.bottom, 7) }
            }
            .zIndex(read.leaf > 0 ? 2 : 0)
            PassportLeaf(angle: read.cover, size: CGSize(width: 308, height: 214)) { PassportArt.image("cover").resizable() }
                .offset(y: -3)
                .zIndex(1)
        }
        .padding(.top, 34)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your photo page, then your address page")
    }

    /// Shows which part has to be readable, once the page has landed.
    private func mark(_ w: CGFloat, _ h: CGFloat, on: Bool) -> some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(V19.selected, lineWidth: 1.5)
            .frame(width: w, height: h)
            .opacity(on ? 1 : 0)
            .animation(on ? .easeOut(duration: 0.4).delay(1.0) : .easeOut(duration: 0.15), value: on)
    }
}

// MARK: - The camera

struct PassportCamera: View {
    @Environment(PassportRead.self) var read
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    private struct Mark: Identifiable { let id: Int; let x, y, w, h: CGFloat }
    /// Where things sit on each page, measured from its middle.
    private var spots: [Mark] {
        switch read.marks {
        case .photo: [Mark(id: 0, x: -62, y: -23, w: 84, h: 25), Mark(id: 1, x: 54, y: -23, w: 46, h: 25), Mark(id: 2, x: -62, y: 1, w: 84, h: 25)]
        case .address: [Mark(id: 10, x: -170, y: -23.5, w: 202, h: 16), Mark(id: 11, x: -170, y: -7, w: 66, h: 16),
                        Mark(id: 12, x: -141, y: 9, w: 48, h: 16), Mark(id: 13, x: -93, y: 9, w: 99, h: 16)]
        case nil: []
        }
    }

    var body: some View {
        // The table is bigger than the window it's seen through, so it lies in an overlay and never stretches the sheet.
        Color(hex: 0xD9C3A5).overlay {
            Group {
                if reduceMotion { scene } else {
                    // A hand is never perfectly still. It is once the photo is taken.
                    scene.phaseAnimator([0, 1, 2]) { view, n in
                        let k: CGFloat = read.still ? 0 : 1
                        view.rotationEffect(.degrees([-0.25, 0.2, 0.28][n] * k)).offset(x: [-1.5, 1.6, -0.6][n] * k, y: [1, -1.4, 1.6][n] * k)
                    } animation: { _ in .easeInOut(duration: 2.4) }
                }
            }
            .scaleEffect(read.pose.scale)
            .rotationEffect(.degrees(read.pose.turn))
            .offset(x: read.pose.x, y: read.pose.y)
            .opacity(read.blank ? 0 : 1)
        }
        .clipped()
        .overlay {
            PassportFrame(second: read.second, ghost: read.ghost)
                .padding(.horizontal, 9)
                .frame(maxWidth: 358)
                .frame(height: 240)
        }
        .overlay {
            Color.white.opacity(0)
                .keyframeAnimator(initialValue: 0.0, trigger: read.flash) { _, v in Color.white.opacity(v) } keyframes: { _ in
                    LinearKeyframe(0.85, duration: 0.05)
                    CubicKeyframe(0, duration: 0.37)
                }
                .allowsHitTesting(false)
        }
        .accessibilityHidden(true)
    }

    private var scene: some View {
        ZStack {
            PassportArt.image("desk-2").resizable().frame(width: 760, height: 660)
            PassportArt.image("desk").resizable().frame(width: 760, height: 660).opacity(read.second ? 0 : 1)
                .animation(nil, value: read.second)
            PassportLeaf(angle: read.turned, size: CGSize(width: 360, height: 253)) { PassportArt.image("photo").resizable() }
                .opacity(read.second ? 1 : 0)
                .animation(nil, value: read.second)
            ZStack { ForEach(Array(spots.enumerated()), id: \.element.id) { n, m in
                RoundedRectangle(cornerRadius: 5, style: .continuous).fill(Color(hex: 0x2FAE68).opacity(0.2))
                    .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Color(hex: 0x1E9A5A), lineWidth: 1.5))
                    .frame(width: m.w, height: m.h)
                    .offset(x: m.x + m.w / 2, y: m.y + m.h / 2)
                    .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.25).delay(Double(n) * 0.09)),
                                            removal: .opacity.animation(.easeOut(duration: 0.15))))
            } }
            .animation(.easeOut(duration: 0.3), value: read.marks)
        }
    }
}

/// The white frame, with a faint drawing of where things on the page go until the page is in it.
struct PassportFrame: View {
    let second: Bool
    let ghost: Bool
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.white.opacity(0.95), lineWidth: 2)
            Group {
                Path { p in
                    p.addRoundedRect(in: CGRect(x: 18, y: 34, width: 88, height: 112), cornerSize: CGSize(width: 8, height: 8))
                    p.addEllipse(in: CGRect(x: 45, y: 61, width: 34, height: 34))
                    p.move(to: CGPoint(x: 34, y: 134))
                    p.addCurve(to: CGPoint(x: 62, y: 110), control1: CGPoint(x: 37, y: 117), control2: CGPoint(x: 48, y: 110))
                    p.addCurve(to: CGPoint(x: 90, y: 134), control1: CGPoint(x: 76, y: 110), control2: CGPoint(x: 87, y: 117))
                    for y in [200.0, 220.0] { p.move(to: CGPoint(x: 18, y: y)); p.addLine(to: CGPoint(x: 322, y: y)) }
                }
                .stroke(Color.white, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [6, 6]))
                .opacity(second ? 0 : 1)
                Path { p in
                    for (y, x) in [(104.0, 196.0), (120.0, 84.0), (136.0, 190.0), (208.0, 322.0)] {
                        p.move(to: CGPoint(x: 18, y: y)); p.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                .stroke(Color.white, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [6, 6]))
                .opacity(second ? 1 : 0)
            }
            .opacity(ghost ? 1 : 0)
        }
    }
}

// MARK: - The upload

struct PassportPicker: View {
    @Environment(PassportRead.self) var read
    @Environment(Booking.self) var booking
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 0) {
                tab("Photos", files: false)
                tab("Files", files: true)
            }
            .padding(2)
            .background {
                GeometryReader { g in
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(V19.softLine, lineWidth: 1))
                        .frame(width: g.size.width / 2 - 2, height: 36)
                        .offset(x: read.files ? g.size.width / 2 : 2, y: 2)
                }
            }
            .background(V19.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            ZStack(alignment: .top) {
                grid.modifier(PassportLayer(on: !read.files))
                list.modifier(PassportLayer(on: read.files))
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private func tab(_ name: String, files: Bool) -> some View {
        Button { Haptics.tap(); read.show(files: files) } label: {
            Text(name).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.ink)
                .frame(maxWidth: .infinity).frame(height: 36).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(read.files == files ? .isSelected : [])
    }

    private var grid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(PassportArt.shots, id: \.0) { id, image in
                let on = read.chosen.contains(id)
                let page = image.hasPrefix("Passport")
                Button { Haptics.tap(); read.toggle(id) } label: {
                    Color(hex: 0xE9EBEE)
                        .frame(height: 102)
                        .overlay {
                            if page { PassportArt.small(image).resizable().frame(width: 217, height: 188) } else { PassportArt.small(image).resizable().scaledToFill() }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(V19.selected, lineWidth: 2).opacity(on ? 1 : 0))
                        .overlay(alignment: .topTrailing) {
                            Circle().fill(Color.white)
                                .overlay(Circle().strokeBorder(on ? V19.selected : V19.softBorder, lineWidth: 1.5))
                                .overlay {
                                    TickLine().stroke(V19.selected, style: TickLine.pen).frame(width: 18, height: 18)
                                        .scaleEffect(on ? 1 : 0.6).opacity(on ? 1 : 0)
                                }
                                .frame(width: 24, height: 24)
                                .padding(8)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(id == "photo" ? "Photo page" : (id == "address" ? "Address page" : "Room photo"))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            file("Passport.pdf", "2 pages · 1.2 MB") { read.read([.photo, .address], booking) }
            V19Hairline()
            file("Offer letter.pdf", "1 page · 240 KB") { read.read([], booking) }
            V19Hairline()
            file("Flight ticket.pdf", "2 pages · 310 KB") { read.read([], booking) }
        }
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(V19.border, lineWidth: 1))
    }

    private func file(_ name: String, _ size: String, _ action: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(V19.softBorder, lineWidth: 1.5))
                    .overlay(Text("PDF").font(.sauce(size: 10, weight: .semibold)).foregroundStyle(V19.brand))
                    .frame(width: 32, height: 40)
                VStack(alignment: .leading, spacing: 4) {
                    Text(name).font(.sauce(size: 14, weight: .medium)).foregroundStyle(V19.ink).frame(height: Sauce.line(14))
                    Text(size).font(.sauce(size: 12)).foregroundStyle(V19.grey).frame(height: Sauce.line(12))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(height: 70)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - On the page

/// A soft green passes over a field as the passport fills it in.
struct PassportWash: ViewModifier {
    let key: String
    @Environment(PassportRead.self) var read: PassportRead?
    func body(content: Content) -> some View {
        content.background(V19.okSoft.opacity(read?.lit.contains(key) == true ? 0.85 : 0))
    }
}
