import SwiftUI
import UIKit

// MARK: - Buttons

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var leadingIcon: String? = nil
    var loading = false
    /// What leaves the button is gone before the next thing comes, so two words are never on top of each other.
    var oneAtATime = false
    /// Nothing to do yet: Amber's own disabled look, and no taps.
    var off = false
    let action: () -> Void
    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v10Look) var v10
    static let turn = AnyTransition.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.18).delay(0.08)),
                                               removal: .opacity.animation(.easeOut(duration: 0.08)))

    @ViewBuilder var words: some View {
        if let leadingIcon { Image(systemName: leadingIcon).font(.system(size: 14, weight: .semibold)) }
        Text(title).font(.sauce(size: 16, weight: .semibold))
        if let icon { Image(systemName: icon).font(.system(size: 14, weight: .bold)) }
    }

    var body: some View {
        Button(action: action) {
            Group {
                if oneAtATime {
                    ZStack {
                        if loading {
                            ProgressView().tint(.white).transition(Self.turn)
                        } else {
                            HStack(spacing: 8) { words }.id(title).transition(Self.turn)
                        }
                    }
                } else {
                    HStack(spacing: 8) {
                        if loading { ProgressView().tint(.white) } else { words }
                    }
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: v10 ? 48 : 52)
            .background {
                // v10: Amber's shared button (primary, filled, large 48px): pink-red gradient, 8px corners
                if v10 {
                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.amberCTA)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color(hex: 0xD1D5DB))
                                .opacity(off ? 1 : 0)
                                .animation(.easeOut(duration: 0.2), value: off)
                        }
                }
                else { RoundedRectangle(cornerRadius: sheetStyle ? 26 : 14, style: .continuous).fill(Theme.brand) }
            }
        }
        .buttonStyle(PressStyle())
        .disabled(loading || off)
    }
}

/// The cross of every bottom sheet: a round piece of frosted glass that floats above the middle of the sheet.
struct SheetCross: View {
    /// 44, and 16 of air above the sheet.
    static let size: CGFloat = 44
    static let room: CGFloat = 60
    let close: () -> Void
    var body: some View {
        Button { Haptics.tap(); close() } label: {
            Pika("close", 20).foregroundStyle(V19.heading)
                .frame(width: Self.size, height: Self.size)
                .background(Color.white.opacity(0.42), in: Circle())
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(Color.white.opacity(0.7), lineWidth: 1))
                .contentShape(Circle().inset(by: -6))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Close")
    }
}

extension View {
    /// Puts the cross above this sheet. It travels with it. Off while the keys have pushed the sheet up into its place.
    func crossAbove(_ shows: Bool = true, close: @escaping () -> Void) -> some View {
        overlay(alignment: .top) {
            SheetCross(close: close)
                .opacity(shows ? 1 : 0)
                .animation(.easeOut(duration: shows ? 0.2 : 0.12), value: shows)
                .allowsHitTesting(shows)
                .accessibilityHidden(!shows)
                .offset(y: -SheetCross.room)
        }
    }
    /// The same for a system sheet. It can't draw outside itself, so the cross rides in the space the sheet lies in.
    func crossOnSystemSheet(close: @escaping () -> Void) -> some View {
        background { CrossRider(close: close).frame(width: 0, height: 0).accessibilityHidden(true) }
            .presentationDragIndicator(.hidden)
            .presentationBackground(Color.white)
    }
}

/// As tall as a list can be with the cross still free above it.
struct UnderCross: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? { context.maxDetentValue - SheetCross.room }
}

/// Follows a system sheet frame by frame and keeps the cross 16 above it, also while it rises, is dragged and goes.
struct CrossRider: UIViewControllerRepresentable {
    let close: () -> Void
    func makeUIViewController(context: Context) -> Rider { Rider(close: close) }
    func updateUIViewController(_ rider: Rider, context: Context) {}
    static func dismantleUIViewController(_ rider: Rider, coordinator: ()) { rider.leave() }

    final class Rider: UIViewController {
        private let cross: UIHostingController<SheetCross>
        private var link: CADisplayLink?
        private weak var sheet: UIView?
        private weak var space: UIView?

        init(close: @escaping () -> Void) {
            cross = UIHostingController(rootView: SheetCross(close: close))
            super.init(nibName: nil, bundle: nil)
            cross.view.backgroundColor = .clear
            cross.safeAreaRegions = []
        }
        required init?(coder: NSCoder) { fatalError() }

        override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); ride() }
        override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); ride() }
        override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); leave() }

        private func ride() {
            guard link == nil else { return }
            var top: UIViewController = self
            while let above = top.parent { top = above }
            guard let own = top.presentationController, let space = own.containerView, let sheet = own.presentedView else { return }
            self.sheet = sheet; self.space = space
            cross.view.frame = CGRect(x: 0, y: 0, width: SheetCross.size + 12, height: SheetCross.size + 12)
            space.addSubview(cross.view)
            let link = CADisplayLink(target: Follow(self), selector: #selector(Follow.tick))
            link.add(to: .main, forMode: .common)
            self.link = link
            place()
        }
        fileprivate func place() {
            guard let sheet, let space, sheet.window != nil else { return }
            let now = sheet.layer.presentation() ?? sheet.layer, room = space.layer.presentation() ?? space.layer
            let y = room.convert(CGPoint(x: 0, y: now.bounds.minY), from: now).y - SheetCross.room + SheetCross.size / 2
            cross.view.center = CGPoint(x: space.bounds.midX, y: y)
            // It goes when there is no room left for it above the sheet.
            let free = y - SheetCross.size / 2 >= space.safeAreaInsets.top - 14
            if (cross.view.alpha == 1) != free { cross.view.alpha = free ? 1 : 0 }
            cross.view.isUserInteractionEnabled = free
        }
        func leave() { link?.invalidate(); link = nil; cross.view.removeFromSuperview() }
    }

    /// Holds the rider loosely, so a closed sheet is let go.
    final class Follow: NSObject {
        weak var rider: Rider?
        init(_ rider: Rider) { self.rider = rider }
        @objc func tick(_ link: CADisplayLink) { if let rider { rider.place() } else { link.invalidate() } }
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon).font(.system(size: 14, weight: .semibold)) }
                Text(title).font(.sauce(size: 16, weight: .semibold))
            }
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.field, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

struct GlassIcon: View {
    let icon: String
    var tint: Color = .white
    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: 40, height: 40)
            .background(.ultraThinMaterial, in: Circle())
            .environment(\.colorScheme, .dark)
    }
}

struct GlassButton: View {
    let icon: String
    var tint: Color = .white
    let action: () -> Void
    var body: some View {
        Button { Haptics.tap(); action() } label: { GlassIcon(icon: icon, tint: tint) }
            .buttonStyle(PressStyle())
    }
}

struct VerifiedTick: View {
    var size: CGFloat = 15
    var body: some View {
        Image(systemName: "checkmark")
            .font(.system(size: size * 0.55, weight: .heavy))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(Theme.mint))
    }
}

// MARK: - Text bits

struct ErrorText: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "exclamationmark.circle.fill").font(.system(size: 12))
            Text(text).font(.sauce(size: 13, weight: .medium))
        }
        .foregroundStyle(Theme.error)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

struct StepTitle: View {
    let title: String
    let subtitle: String
    var size: CGFloat = 26
    @Environment(\.v10Look) var v10
    @Environment(\.v19Look) var v19
    @Environment(\.v19OnePage) var onePage
    @Environment(\.stepTitleSize) var v10Size
    var body: some View {
        if v19 {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.sauce(size: 20, weight: .bold)).foregroundStyle(V19.heading)
                    .frame(height: onePage ? Sauce.line(20) : nil)
                // One long page: headings only, no line under them.
                if !subtitle.isEmpty, !onePage {
                    Text(subtitle).font(.sauce(size: 14)).foregroundStyle(V19.grey).fixedSize(horizontal: false, vertical: true)
                }
            }
        } else if v10 {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.sauce(size: v10Size, weight: .semibold)).tracking(-0.4).foregroundStyle(Theme.v10Ink)
                Text(subtitle).font(.sauce(size: 15)).foregroundStyle(Theme.v10Grey).fixedSize(horizontal: false, vertical: true)
            }
        } else { classic }
    }
    var classic: some View {
        VStack(alignment: .leading, spacing: size < 26 ? 4 : 6) {
            Text(title).font(.sauce(size: size, weight: size < 26 ? .semibold : .bold)).tracking(size < 26 ? -0.3 : -0.6).foregroundStyle(Theme.ink)
            Text(subtitle).font(.sauce(size: size < 26 ? 14 : 15)).foregroundStyle(Theme.ink3).fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct SectionHeading: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.ink2)
                .frame(width: 32, height: 32)
                .background(Theme.soft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.sauce(size: 17, weight: .bold)).foregroundStyle(Theme.ink)
                Text(subtitle).font(.sauce(size: 13)).foregroundStyle(Theme.ink3)
            }
        }
    }
}

struct Promises: View {
    var body: some View {
        HStack(spacing: 18) {
            Label("No Visa, No Pay", systemImage: "checkmark.shield")
            Label("Free cancellation for 48h", systemImage: "arrow.uturn.backward")
        }
        .labelStyle(TightLabel())
        .font(.sauce(size: 13, weight: .medium))
        .foregroundStyle(Theme.okDark)
    }
}

struct TightLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 5) { configuration.icon; configuration.title }
    }
}

// MARK: - A name on the border

/// A field alone in its box tells the box its name and whether it is up on the border.
struct EdgeName {
    let text: String
    let up: Bool
    /// Where the answer starts: the name keeps that same left edge, inside and on the border.
    let spot: Anchor<CGRect>
    static let move = Animation.timingCurve(0.32, 0.72, 0, 1, duration: 0.3)
    /// The answer comes in once the name has left its place, so the two never touch.
    static let answer = AnyTransition.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.18).delay(0.14)),
                                                 removal: .opacity.animation(.easeOut(duration: 0.08)))
    /// How wide the name is up there.
    static func wide(_ text: String) -> CGFloat { ceil((text as NSString).size(withAttributes: [.font: Sauce.ui(12)]).width) }
}
struct EdgeNameKey: PreferenceKey {
    static let defaultValue: EdgeName? = nil
    static func reduce(value: inout EdgeName?, nextValue: () -> EdgeName?) { value = value ?? nextValue() }
}

extension View {
    /// The part of a field that holds the answer. `ringed`: the page's moving outline is on this field.
    func edgeName(_ text: String, up: Bool, ringed: Bool = false, in box: Bool) -> some View {
        anchorPreference(key: EdgeNameKey.self, value: .bounds) { box ? EdgeName(text: text, up: up, spot: $0) : nil }
            .anchorPreference(key: V19RingKey.self, value: .bounds) {
                box && up && ringed ? V19Spot(box: nil, name: $0, wide: EdgeName.wide(text)) : nil
            }
    }
    /// The box around it: the border, with a gap where the name sits. `on` is for a box that draws its own dark outline.
    func edgeFrame(wrong: Bool = false, on: Bool = false) -> some View {
        overlayPreferenceValue(EdgeNameKey.self) { name in
            GeometryReader { g in
                EdgeFrame(text: name?.text ?? "", up: name?.up == true, x: name.map { g[$0.spot].minX } ?? 16, wrong: wrong, on: on)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

struct EdgeFrame: View {
    let text: String
    let up: Bool
    let x: CGFloat
    let wrong: Bool
    let on: Bool
    @Environment(\.v19RowHeight) var rowHeight
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var body: some View {
        let box = RoundedRectangle(cornerRadius: 12, style: .continuous)
        ZStack(alignment: .topLeading) {
            ZStack {
                box.strokeBorder(V19.softBorder, lineWidth: 1)
                box.strokeBorder(V19.wrongLine, lineWidth: 1).opacity(wrong ? 1 : 0).animation(.easeOut(duration: 0.2), value: wrong)
                box.strokeBorder(V19.fieldOn, lineWidth: 4 / 3).opacity(on ? 1 : 0).animation(.easeOut(duration: 0.18), value: on)
            }
            .mask { EdgeGap(x: x, wide: up ? EdgeName.wide(text) : 0).fill(style: FillStyle(eoFill: true)) }
            RisingName(text: text, up: up ? 1 : 0, rest: rowHeight / 2).offset(x: x)
        }
        .animation(reduceMotion ? nil : EdgeName.move, value: up)
    }
}

/// Everything but the piece of the top line behind the name, with 4 of air on both sides.
struct EdgeGap: Shape {
    var x: CGFloat
    var wide: CGFloat
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(x, wide) }
        set { x = newValue.first; wide = newValue.second }
    }
    func path(in r: CGRect) -> Path {
        var p = Path(r.insetBy(dx: -4, dy: -4))
        // Opens from the left edge of the name, the way the name gets there.
        if wide > 0.5 { p.addRect(CGRect(x: r.minX + x - 4, y: r.minY - 3, width: wide + 8, height: 6)) }
        return p
    }
}

/// The name on its way: 16 inside the field, 12 on the border.
struct RisingName: View, Animatable {
    let text: String
    var up: CGFloat
    let rest: CGFloat
    var animatableData: CGFloat { get { up } set { up = newValue } }
    var body: some View {
        Text(text).font(.sauce(size: 16 - 4 * up)).foregroundStyle(V19.grey)
            .lineLimit(1).fixedSize()
            .frame(height: 20)
            .offset(y: rest * (1 - up) + 0.5 * up - 10)
    }
}

// MARK: - Fields

struct FieldBox<F: Hashable>: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var focus: FocusState<F?>.Binding
    let id: F
    var keyboard: UIKeyboardType
    var contentType: UITextContentType?
    var caps: TextInputAutocapitalization
    var autocorrect: Bool
    var submit: SubmitLabel
    var error: String?
    var grouped: Bool
    var leading: AnyView?
    var trailing: AnyView?
    var onSubmit: () -> Void

    init(label: String, placeholder: String = "", text: Binding<String>, focus: FocusState<F?>.Binding, id: F,
         keyboard: UIKeyboardType = .default, contentType: UITextContentType? = nil,
         caps: TextInputAutocapitalization = .sentences, autocorrect: Bool = true, submit: SubmitLabel = .next,
         error: String? = nil, grouped: Bool = false, leading: AnyView? = nil, trailing: AnyView? = nil,
         onSubmit: @escaping () -> Void = {}) {
        self.label = label
        self.placeholder = placeholder
        self._text = text
        self.focus = focus
        self.id = id
        self.keyboard = keyboard
        self.contentType = contentType
        self.caps = caps
        self.autocorrect = autocorrect
        self.submit = submit
        self.error = error
        self.grouped = grouped
        self.leading = leading
        self.trailing = trailing
        self.onSubmit = onSubmit
    }

    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19RowHeight) var rowHeight
    @Environment(\.v19Final) var final
    @Environment(\.v19Edge) var edged
    /// One long page: which field this is.
    @Environment(\.foldMark) var mark
    @Environment(FormGuide.self) var guide: FormGuide?
    /// A mobile number says what it is by itself, next to its country code. Its name only holds the empty place and never moves up.
    var edge: Bool { edged && contentType != .telephoneNumber }
    /// In a box of its own the name moves up onto the border, and stays there once there is an answer.
    var up: Bool { isFocused || !text.isEmpty }
    /// An answer that came from the passport or a contact waits a moment, until the name has made room.
    @State var shown = true
    /// Mobile fields with a contacts button: the tick takes its place for a moment, then contacts comes back.
    @State var justDone = false
    var isFocused: Bool { focus.wrappedValue == id }
    /// Email and mobile get a tick the moment they're complete, even while typing. No other field does.
    var complete: Bool {
        guard error == nil else { return false }
        if contentType == .emailAddress { return Validate.email(text) }
        if contentType == .telephoneNumber { return Validate.mobileTick(text) }
        return false
    }
    /// On the one-page bookform fields sit inside a shared card (Airbnb style).
    var inCard: Bool { grouped || onePage }
    var border: Color {
        if error != nil { return Theme.error }
        if isFocused { return sheetStyle ? Theme.v10Ink : Theme.brand }
        return sheetStyle ? Theme.v10Field : Theme.field
    }
    var radius: CGFloat { 12 }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                if let leading { leading }
                VStack(alignment: .leading, spacing: 3) {
                    // On v19 cards the label holds the field's place and gives way to the first letter; it never moves up.
                    if !onePage {
                        Text(label)
                            .font(.sauce(size: 12, weight: sheetStyle ? .regular : .medium))
                            .foregroundStyle(error != nil ? Theme.error : (isFocused ? (sheetStyle ? Theme.v10Ink : Theme.brand) : (sheetStyle ? Theme.v10Grey : Theme.ink3)))
                    }
                    CleanTextField(text: $text, prompt: Text(edge ? "" : (onePage ? label : placeholder))
                        .foregroundStyle(onePage ? (error != nil && !final ? Theme.error : V19.grey) : (sheetStyle ? Theme.v10Placeholder : Theme.ink4)))
                        .accessibilityLabel(label)
                        .font(.sauce(size: 16))
                        .foregroundStyle(sheetStyle ? Theme.v10Ink : Theme.ink)
                        .tint(sheetStyle ? Theme.v10Ink : Theme.brand)
                        .keyboardType(keyboard)
                        .textContentType(contentType)
                        .textInputAutocapitalization(caps)
                        .autocorrectionDisabled(!autocorrect)
                        .submitLabel(submit)
                        .focused(focus, equals: id)
                        .onSubmit(onSubmit)
                        // Never hide this when empty: iOS won't move the cursor into a fully transparent field.
                        .opacity(shown ? 1 : 0.02)
                        .accessibilityHint(error ?? "")
                    if inCard, !final, let error { ErrorText(error).padding(.top, 2) }
                }
                .edgeName(label, up: up, ringed: isFocused || mark.next, in: edge)
                if let trailing {
                    ZStack {
                        trailing
                            .opacity(justDone ? 0 : 1)
                            .scaleEffect(justDone ? 0.8 : 1)
                            .allowsHitTesting(!justDone)
                        if justDone {
                            DrawnTick()
                                .transition(.scale(scale: 0.8).combined(with: .opacity))
                                // Timed from when it's on screen, so a busy moment can't swallow it.
                                .task {
                                    try? await Task.sleep(for: .seconds(TickHold.seconds))
                                    if !Task.isCancelled { withAnimation(.smooth(duration: 0.3)) { justDone = false } }
                                }
                        }
                    }
                } else if complete {
                    OutlinedTick()
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                        .accessibilityHidden(true)
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, trailing == nil ? 16 : 10)
            .padding(.vertical, onePage ? (rowHeight < 56 ? 4 : 8) : 10)
            .frame(minHeight: onePage ? rowHeight : (grouped ? 56 : (sheetStyle ? 56 : 58)))
            .background {
                if !inCard { RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color.white) }
            }
            .overlay {
                if !inCard {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(border, lineWidth: isFocused || error != nil ? (sheetStyle ? 2 : 1.5) : 1)
                } else if onePage, !final, error != nil {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Theme.error, lineWidth: 2)
                }
            }
            // The row being typed in gets the page's one dark outline, which glides here from the last field.
            .v19Ring(onePage && (isFocused || mark.next) && (error == nil || final))
            .contentShape(Rectangle())
            .onTapGesture { focus.wrappedValue = id }
            if !inCard, let error { ErrorText(error) }
        }
        .animation(.easeOut(duration: 0.15), value: isFocused)
        .animation(.easeOut(duration: 0.2), value: error)
        .animation(.smooth(duration: 0.25), value: complete)
        .onChange(of: text) { _, _ in if isFocused, !mark.key.isEmpty { guide?.typing = mark.key } }
        .onChange(of: text.isEmpty) { _, empty in
            guard edge, !empty, !isFocused else { return }
            shown = false
            withAnimation(.easeOut(duration: 0.18).delay(0.14)) { shown = true }
        }
        .onChange(of: complete) { _, done in
            guard trailing != nil else { return }
            withAnimation(.smooth(duration: 0.25)) { justDone = done }
        }
    }
}

/// A text field that shows only what its binding keeps. On its own, a TextField goes on showing
/// digits past the cap, because the saved value never changes when they're dropped.
struct CleanTextField: View {
    @Binding var text: String
    var prompt: Text?
    @State private var typed: String
    /// The saved value as this field last left it.
    @State private var settled: String

    init(text: Binding<String>, prompt: Text? = nil) {
        _text = text
        self.prompt = prompt
        _typed = State(initialValue: text.wrappedValue)
        _settled = State(initialValue: text.wrappedValue)
    }

    var body: some View {
        TextField("", text: $typed, prompt: prompt)
            // A very long name gets a little smaller instead of losing its end.
            .minimumScaleFactor(0.75)
            // Always works from what's in the field now, never the value this change was reported with:
            // someone typing fast is already a key or two ahead, and those keys would be lost.
            .onChange(of: typed) { _, _ in
                if text != typed { text = typed }
                settled = text
                guard typed != settled else { return }
                if typed.filter({ $0 != " " }) == settled.filter({ $0 != " " }) {
                    // Only the space in the number is missing. It waits until the keys rest,
                    // because putting it in while the next key lands loses that key.
                    let was = typed
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(90))
                        if typed == was { typed = settled }
                    }
                } else {
                    typed = settled
                }
            }
            // Only a change from outside, such as a picked contact or a passport scan.
            .onChange(of: text) { _, _ in
                let now = text
                if now != settled { settled = now; typed = now }
            }
    }
}

/// How long the tick stands in for the contacts icon. `-tickHold 8` holds it longer, to look at it in a slow Simulator.
enum TickHold {
    static let seconds: Double = {
        let s = UserDefaults.standard.double(forKey: "tickHold")
        return s > 0 ? s : 1.5
    }()
}

/// The outlined tick, drawn in: the circle first, then the check.
struct DrawnTick: View {
    @State var ring: CGFloat = 0
    @State var check: CGFloat = 0
    var body: some View {
        ZStack {
            Circle().trim(from: 0, to: ring)
                .stroke(LeadTheme.ok, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(0.75)
            TickLine().trim(from: 0, to: check).stroke(LeadTheme.ok, style: TickLine.pen)
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.35)) { ring = 1 }
            withAnimation(.easeOut(duration: 0.25).delay(0.2)) { check = 1 }
        }
    }
}

struct PickerBox: View {
    private static let icons = ["calendar": "calendar", "magnifyingglass": "search", "chevron.down": "chevron-down"]
    let label: String
    let value: String
    var placeholder = "Select"
    var icon = "chevron.down"
    var error: String? = nil
    /// When the bookform guides them here next, the field gets the same dark ring as a focused text field.
    var guideKey: String? = nil
    let action: () -> Void
    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19RowHeight) var rowHeight
    @Environment(\.v19Final) var final
    @Environment(\.v19Edge) var edge
    @Environment(\.foldMark) var mark
    @Environment(FormGuide.self) var guide: FormGuide?
    var ringed: Bool { guideKey != nil && guide?.current == guideKey && (error == nil || final) }
    /// The row's name, with what is wrong under it.
    var nameAndWhy: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.sauce(size: 16)).foregroundStyle(error != nil && !final ? Theme.error : V19.grey).lineLimit(1)
            if final, let error {
                Text(error).font(.sauce(size: 12)).foregroundStyle(V19.wrong).lineLimit(1).padding(.top, 2)
                    // The name has moved up by the time the words come, so they never touch.
                    .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.18).delay(0.12)),
                                            removal: .opacity.animation(.easeOut(duration: 0.08))))
            }
        }
    }
    /// One-page bookform: nothing picked yet, so the label sits where the value goes.
    var collapsed: Bool { onePage && value.isEmpty }
    /// The label is gone before the value comes, so the two never sit on top of each other.
    static let swap = AnyTransition.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.2).delay(0.09)),
                                               removal: .opacity.animation(.easeOut(duration: 0.09)))

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                Haptics.tap()
                action()
                if let guideKey { mark.key.isEmpty ? guide?.ring(guideKey) : guide?.tapped(guideKey) }
            } label: {
                HStack(spacing: 12) {
                    if edge {
                        // In a box of its own: the name is on the border, only the answer is in here.
                        ZStack(alignment: .leading) {
                            Color.clear.frame(height: 20)
                            if !value.isEmpty {
                                Text(value).font(.sauce(size: 16)).foregroundStyle(V19.ink).lineLimit(1)
                                    .id(value)
                                    .transition(EdgeName.answer)
                            }
                        }
                        .edgeName(label, up: !value.isEmpty, ringed: ringed, in: true)
                    } else if collapsed {
                        nameAndWhy
                            .transition(Self.swap)
                    } else {
                        // In a shared card: the small name, with the answer under it.
                        VStack(alignment: .leading, spacing: final ? 2 : 3) {
                            Text(label)
                                .font(.sauce(size: 12, weight: sheetStyle ? .regular : .medium))
                                .foregroundStyle(error != nil ? Theme.error : (onePage ? V19.grey : (sheetStyle ? Theme.v10Grey : Theme.ink3)))
                            Text(value.isEmpty ? placeholder : value)
                                .font(.sauce(size: 16))
                                .foregroundStyle(value.isEmpty ? (sheetStyle ? Theme.v10Placeholder : Theme.ink4) : (sheetStyle ? Theme.v10Ink : Theme.ink))
                                // A long one goes on to a second line, never cut off.
                                .lineLimit(final ? 2 : 1).multilineTextAlignment(.leading)
                        }
                        .transition(Self.swap)
                    }
                    if !edge { Spacer(minLength: 4) }
                    Group {
                        if final, let own = Self.icons[icon] {
                            // As wide a place as before, so the answers keep their edge.
                            Pika(own, own == "chevron-down" ? 16 : 20).frame(width: 16)
                        } else {
                            Image(systemName: icon).font(.system(size: 15, weight: .medium)).frame(width: final ? 16 : nil)
                        }
                    }
                    .foregroundStyle(onePage ? V19.grey : (sheetStyle ? Theme.v10Ink : Theme.ink3))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, final ? 8 : (onePage ? (rowHeight < 56 ? 4 : 8) : 10))
                .frame(minHeight: onePage ? rowHeight : (sheetStyle ? 56 : 58))
                .background {
                    if !onePage { RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white) }
                }
                .overlay {
                    if !onePage {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(error != nil ? Theme.error : (ringed ? Theme.v10Ink : (sheetStyle ? Theme.v10Field : Theme.field)),
                                          lineWidth: error != nil ? 1.5 : (ringed ? 2 : 1))
                    } else if error != nil, !final {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Theme.error, lineWidth: 2)
                    }
                }
                .v19Ring(onePage && ringed)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityValue(value.isEmpty ? (error ?? "Not picked yet") : value)
            if !final, let error { ErrorText(error) }
        }
        .animation(.easeOut(duration: 0.2), value: error)
        .animation(.easeOut(duration: 0.2), value: ringed)
    }
}

struct DialButton: View {
    let country: Country
    /// In a box of its own, beside the number's.
    var boxed = false
    let action: () -> Void
    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v19OnePage) var onePage
    @Environment(\.v19RowHeight) var rowHeight
    @Environment(\.v19Soft) var soft
    @Environment(\.v19Final) var final
    var body: some View { if boxed { box } else if onePage { cell } else { inline } }

    var box: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 4) {
                Text("\(country.flag) \(country.dial)").font(.sauce(size: 16)).foregroundStyle(V19.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                Pika("chevron-down", 16).foregroundStyle(V19.grey)
            }
            .padding(.leading, 16).padding(.trailing, 12)
            .frame(height: rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Country code, \(country.dial)")
    }

    /// In a shared card: its own cell, as wide as the Title cell, with a line running the full height of the row.
    var cell: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 6) {
                Text("\(country.flag) \(country.dial)").font(.sauce(size: 16)).foregroundStyle(V19.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                Pika("chevron-down", 16).foregroundStyle(V19.grey)
            }
            .padding(.trailing, 12)
            .frame(width: 89, height: rowHeight - 16)
            .overlay(alignment: .trailing) { Capsule().fill(soft || final ? V19.softLine : V19.muted).frame(width: 1).padding(.vertical, soft ? 8 : -8) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.trailing, 4)
    }

    var inline: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 4) {
                Text("\(country.flag) \(country.dial)").font(.sauce(size: 16, weight: .medium)).foregroundStyle(Theme.ink)
                Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.ink3)
            }
            .padding(.trailing, 12)
            .frame(height: 34)
            .overlay(alignment: .trailing) { Rectangle().fill(sheetStyle ? Theme.v10Tile : Theme.line).frame(width: 1) }
        }
        .buttonStyle(.plain)
    }
}

struct EmailSuggestion: View {
    let suggestion: String
    let apply: () -> Void
    var body: some View {
        Button { Haptics.tap(); apply() } label: {
            HStack(spacing: 6) {
                Image(systemName: "sparkles").font(.system(size: 13, weight: .semibold))
                Text("Did you mean **\(suggestion)**?").font(.sauce(size: 13))
                Spacer(minLength: 4)
                Text("Fix it").font(.sauce(size: 13, weight: .semibold))
            }
            .foregroundStyle(Theme.ink2)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Theme.note, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

struct ChipGroup: View {
    let options: [String]
    @Binding var selection: String
    var icons: [String]? = nil
    var error: String? = nil
    @Environment(\.inBookSheet) var sheetStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    chip(option, icon: icons?[index])
                }
            }
            if let error { ErrorText(error) }
        }
    }

    func chip(_ option: String, icon: String?) -> some View {
        let on = selection == option
        return Button {
            Haptics.tap()
            withAnimation(.snappy(duration: 0.2)) { selection = option }
        } label: {
            HStack(spacing: 6) {
                if on && !sheetStyle {
                    Image(systemName: "checkmark").font(.system(size: 12, weight: .bold))
                } else if let icon, !sheetStyle {
                    Image(systemName: icon).font(.system(size: 13))
                }
                Text(option).font(.sauce(size: sheetStyle ? 15 : 14, weight: on ? .semibold : .regular))
            }
            .foregroundStyle(sheetStyle ? Theme.v10Ink : (on ? Theme.brand : Theme.ink2))
            .padding(.horizontal, 14)
            .frame(maxWidth: sheetStyle ? .infinity : nil)
            .frame(height: sheetStyle ? 48 : 40)
            .background {
                if sheetStyle {
                    RoundedRectangle(cornerRadius: 12, style: .continuous).fill(on ? Theme.sheetSelected : Color.white)
                } else {
                    Capsule().fill(on ? Theme.brandSubtle : Color.white)
                }
            }
            .overlay {
                if sheetStyle {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(on ? Theme.v10Ink : (error != nil ? Theme.error : Theme.v10Tile), lineWidth: on ? 2 : 1)
                } else {
                    Capsule().strokeBorder(on ? Theme.brand : (error != nil ? Theme.error : Theme.field), lineWidth: on ? 1.5 : 1)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

struct SegOption: Identifiable {
    let title: String
    let icon: String
    var id: String { title }
}

struct Segmented: View {
    let options: [SegOption]
    @Binding var selection: String
    @Namespace var ns

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options) { option in
                let on = selection == option.title
                Button {
                    Haptics.tap()
                    withAnimation(.snappy(duration: 0.25)) { selection = option.title }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: option.icon).font(.system(size: 13, weight: .medium))
                        Text(option.title).font(.sauce(size: 14, weight: on ? .semibold : .medium))
                    }
                    .foregroundStyle(on ? Theme.ink : Theme.ink3)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background {
                        if on {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                                .matchedGeometryEffect(id: "segment", in: ns)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Theme.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct CheckRow: View {
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool
    var error: String? = nil
    @Environment(\.inBookSheet) var sheetStyle
    /// Clean sheet versions: straight on the page, no box around it (as in Figma).
    var plain: Bool { sheetStyle && Look.shared.direction.isSheet }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                Haptics.tap()
                withAnimation(.snappy(duration: 0.2)) { isOn.toggle() }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    RoundedRectangle(cornerRadius: sheetStyle ? 5 : 6, style: .continuous)
                        .fill(isOn && !plain ? (sheetStyle ? Theme.v10Ink : Theme.brand) : Color.white)
                        .frame(width: plain ? 20 : 22, height: plain ? 20 : 22)
                        .overlay {
                            if plain, isOn {
                                // The same outlined green tick as in the fields, in a square instead of a circle.
                                RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(LeadTheme.ok, lineWidth: 1.5)
                                TickLine().stroke(LeadTheme.ok, style: TickLine.pen).frame(width: 18, height: 18)
                            } else if isOn {
                                Image(systemName: "checkmark").font(.system(size: 12, weight: .heavy)).foregroundStyle(.white)
                            } else {
                                RoundedRectangle(cornerRadius: sheetStyle ? 5 : 6, style: .continuous)
                                    .strokeBorder(error != nil ? Theme.error : (sheetStyle ? Theme.v10Field : Theme.field), lineWidth: 1.5)
                            }
                        }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.sauce(size: plain ? 14 : (sheetStyle ? 16 : 15), weight: plain ? .medium : (sheetStyle ? .semibold : .regular)))
                            .foregroundStyle(sheetStyle ? Theme.v10Ink : Theme.ink).multilineTextAlignment(.leading)
                        if let subtitle {
                            Text(subtitle).font(.sauce(size: plain ? 12 : 13)).foregroundStyle(sheetStyle ? Theme.v10Grey : Theme.ink3).multilineTextAlignment(.leading)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, sheetStyle && !plain ? 14 : 0)
                .padding(.horizontal, sheetStyle && !plain ? 16 : 0)
                .background {
                    if sheetStyle && !plain {
                        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white)
                        RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.v10Tile, lineWidth: 1)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if let error { ErrorText(error).padding(.leading, 34) }
        }
    }
}

struct ShortcutCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v19Look) var v19

    var body: some View {
        if v19 { V19ScanCard(action: action) } else { classicBody }
    }

    var classicBody: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 14) {
                Group {
                    if sheetStyle {
                        Image(systemName: icon.replacingOccurrences(of: ".fill", with: ""))
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Theme.v10Ink)
                            .frame(width: 40, height: 40)
                            .background(Color(hex: 0xF5F5F5), in: Circle())
                    } else {
                        Image(systemName: icon)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(Theme.brand)
                            .frame(width: 44, height: 44)
                            .background(Theme.brandSubtle, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.sauce(size: sheetStyle ? 16 : 15, weight: .semibold)).foregroundStyle(sheetStyle ? Theme.v10Ink : Theme.ink)
                    Text(subtitle).font(.sauce(size: 13)).foregroundStyle(sheetStyle ? Theme.v10Grey : Theme.ink3).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(sheetStyle ? Theme.v10Ink : Theme.brand)
            }
            .padding(14)
            .background {
                if sheetStyle {
                    RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white)
                    RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.v10Tile, lineWidth: 1)
                } else {
                    RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.brandTint)
                }
            }
            .overlay {
                if !sheetStyle {
                    RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.brand.opacity(0.55), lineWidth: 1.2)
                }
            }
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Keyboard

/// The bar above the keys: up, down and Done. A page with fields says where they are in it.
@Observable final class KeyBar {
    var index: Int?
    var count = 0
    @ObservationIgnored var move: (Int) -> Void = { _ in }
    /// One long page: the button at the end goes on to the next field, and says so.
    var goes = false
    @ObservationIgnored var on: (() -> Void)?
}

struct KeyBarButtons: View {
    let keys: KeyBar
    var body: some View {
        Button { keys.move(-1) } label: { Image(systemName: "chevron.up") }
            .disabled((keys.index ?? 0) == 0)
        Button { keys.move(1) } label: { Image(systemName: "chevron.down") }
            .disabled((keys.index ?? keys.count) >= keys.count - 1)
        Spacer()
        Button(keys.goes ? "Next" : "Done") {
            if let on = keys.on { on(); return }
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .fontWeight(.semibold)
    }
}

/// The bookform's own bar: a quiet white row that sits right on top of the keys.
struct KeyBarRow: View {
    static let height: CGFloat = 44
    let keys: KeyBar
    var body: some View {
        HStack(spacing: 24) { KeyBarButtons(keys: keys) }
            .font(.sauce(size: 16, weight: .medium))
            .tint(V19.value)
            .padding(.horizontal, 16)
            .frame(height: Self.height)
            .background(alignment: .top) {
                ZStack(alignment: .top) {
                    Color.white
                    Rectangle().fill(V19.softLine).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
            }
    }
}

/// Connects a page's fields to the bar above the keys: the bookform's shared one, or its own when it stands alone.
struct KeyboardNav<F: Hashable>: ViewModifier {
    var focus: FocusState<F?>.Binding
    let order: [F]
    /// One long page: the name the guide has for a field.
    var key: ((F) -> String)?
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(KeyBar.self) var shared: KeyBar?
    @State private var own = KeyBar()

    func body(content: Content) -> some View {
        let keys = shared ?? own
        if shared != nil {
            content.onChange(of: focus.wrappedValue) { _, f in tell(keys, f) }
        } else {
            content
                .onChange(of: focus.wrappedValue) { _, f in tell(keys, f) }
                .toolbar { ToolbarItemGroup(placement: .keyboard) { KeyBarButtons(keys: keys) } }
        }
    }

    /// Leaving a field changes nothing: the bar is on its way down, or the next field is about to speak.
    func tell(_ keys: KeyBar, _ f: F?) {
        guard let f, let i = order.firstIndex(of: f) else { return }
        keys.index = i
        keys.count = order.count
        keys.move = { d in if order.indices.contains(i + d) { focus.wrappedValue = order[i + d] } }
        keys.goes = key.map { guide?.goesOn(after: $0(f)) == true } ?? false
        keys.on = key.map { name in { guide?.onward(from: name(f)) } }
    }
}

// MARK: - Sheets

struct OptionSheet: View {
    let title: String
    let options: [String]
    @Binding var selection: String
    var searchable: Bool
    var allowCustom: Bool
    var flags: Bool
    @Environment(\.dismiss) var dismiss
    /// On the long page a list opens half way, so the field it is for stays in view. Searching takes it all the way up.
    @Environment(\.v19Folding) var folding
    @State var height = PresentationDetent.medium
    @State var query = ""

    init(title: String, options: [String], selection: Binding<String>, searchable: Bool = false, allowCustom: Bool = false, flags: Bool = false) {
        self.title = title
        self.options = options
        self._selection = selection
        self.searchable = searchable
        self.allowCustom = allowCustom
        self.flags = flags
    }

    var filtered: [String] {
        query.isEmpty ? options : options.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            list
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
        }
        .crossOnSystemSheet { dismiss() }
        .presentationDetents(searchable && !folding ? [.custom(UnderCross.self)] : [.medium, .custom(UnderCross.self)], selection: $height)
        .onAppear { if searchable, !folding { height = .custom(UnderCross.self) } }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in if searchable { height = .custom(UnderCross.self) } }
    }

    @ViewBuilder var list: some View {
        if searchable {
            core.searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
        } else {
            core
        }
    }

    var core: some View {
        List {
            if allowCustom, !query.isEmpty, !options.contains(where: { $0.caseInsensitiveCompare(query) == .orderedSame }) {
                Button { pick(query) } label: {
                    Label("Can’t find it? Use “\(query)”", systemImage: "plus.circle.fill").foregroundStyle(Theme.brand)
                }
            }
            ForEach(filtered, id: \.self) { option in
                Button { pick(option) } label: {
                    HStack(spacing: 12) {
                        if flags { Text(Countries.flag(option)).font(.sauce(size: 22)) }
                        Text(option).font(.sauce(size: 16)).foregroundStyle(Theme.ink)
                        Spacer()
                        if option == selection {
                            Image(systemName: "checkmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.brand)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.plain)
    }

    func pick(_ value: String) {
        Haptics.tap()
        selection = value
        dismiss()
    }
}

struct DialSheet: View {
    @Binding var selection: Country
    @Environment(\.dismiss) var dismiss
    @State var query = ""

    init(selection: Binding<Country>) { self._selection = selection }

    var filtered: [Country] {
        query.isEmpty ? Countries.all : Countries.all.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.dial.contains(query) }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { country in
                Button {
                    Haptics.tap()
                    selection = country
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        Text(country.flag).font(.sauce(size: 22))
                        Text(country.name).foregroundStyle(Theme.ink)
                        Spacer()
                        Text(country.dial).foregroundStyle(Theme.ink3)
                        if country == selection {
                            Image(systemName: "checkmark").foregroundStyle(Theme.brand).fontWeight(.semibold)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search country or code")
            .navigationTitle("Country code")
            .navigationBarTitleDisplayMode(.inline)
        }
        .crossOnSystemSheet { dismiss() }
        .presentationDetents([.custom(UnderCross.self)])
    }
}

struct DateSheet: View {
    let title: String
    @Binding var date: Date?
    let range: ClosedRange<Date>
    @State var temp: Date
    @Environment(\.dismiss) var dismiss

    init(title: String, date: Binding<Date?>, defaultDate: Date, range: ClosedRange<Date>) {
        self.title = title
        self._date = date
        self.range = range
        self._temp = State(initialValue: date.wrappedValue ?? defaultDate)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(title).font(.sauce(size: 17, weight: .semibold)).foregroundStyle(Theme.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer()
                Button("Done") {
                    Haptics.tap()
                    date = temp
                    dismiss()
                }
                .font(.sauce(size: 17, weight: .semibold))
                .foregroundStyle(Theme.brand)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            DatePicker("", selection: $temp, in: range, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .crossOnSystemSheet { dismiss() }
        .presentationDetents([.height(320)])
    }
}

// MARK: - Toast

struct ToastView: View {
    @Environment(ToastCenter.self) var toast
    var body: some View {
        ZStack {
            if let message = toast.message {
                HStack(spacing: 8) {
                    Image(systemName: toast.icon).foregroundStyle(Theme.mint)
                    Text(message).font(.sauce(size: 14, weight: .medium)).foregroundStyle(.white)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Theme.night.opacity(0.94), in: Capsule())
                .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
                .padding(.horizontal, 24)
                .padding(.bottom, 118)
                .transition(.opacity)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Tick chips (pick any, like today's three tick boxes)

struct TickChips: View {
    let options: [String]
    @Binding var selection: Set<String>
    var error: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { chip($0) }
            }
            if let error { ErrorText(error) }
        }
    }

    func chip(_ option: String) -> some View {
        let on = selection.contains(option)
        return Button {
            Haptics.tap()
            withAnimation(.snappy(duration: 0.2)) {
                if on { selection.remove(option) } else { selection.insert(option) }
            }
        } label: {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(on ? Theme.brand : Color.white)
                    .frame(width: 18, height: 18)
                    .overlay {
                        if on {
                            Image(systemName: "checkmark").font(.system(size: 10, weight: .heavy)).foregroundStyle(.white)
                        } else {
                            RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Theme.field, lineWidth: 1.5)
                        }
                    }
                Text(option).font(.sauce(size: 15, weight: on ? .semibold : .medium)).foregroundStyle(Theme.ink)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(on ? Theme.brandTint : Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(on ? Theme.brand : (error != nil ? Theme.error : Theme.field), lineWidth: on ? 1.5 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ReachHeading: View {
    var body: some View {
        (Text("Best way to reach you").font(.sauce(size: 14, weight: .medium)).foregroundStyle(Theme.ink2)
         + Text("  ·  pick one or more").font(.sauce(size: 14)).foregroundStyle(Theme.ink3))
    }
}

// MARK: - Multi-line note (medical details)

/// Two things that take turns in one place: a few small words, and the box that takes over from them.
/// Its height goes straight from one to the other, and the box is as tall as the place it has been given on the way.
struct NoteSwap: Layout {
    var open: CGFloat
    static let gap: CGFloat = 16
    var animatableData: CGFloat { get { open } set { open = newValue } }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let across = ProposedViewSize(width: proposal.width, height: nil)
        let words = subviews[0].sizeThatFits(across), box = open <= 0 ? words : subviews[1].sizeThatFits(across)
        return CGSize(width: proposal.width ?? words.width, height: words.height + (box.height - words.height) * max(open, 0))
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: nil))
        subviews[1].place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: open >= 1 ? nil : bounds.height))
    }
}

/// As tall as it is told to be, never taller than what is in it. The words inside stay put at the top.
struct GrownLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let s = subviews[0].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? s.width, height: min(s.height, max(proposal.height ?? s.height, 0)))
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: nil))
    }
}

/// Cut at the bottom only: the name of the box rests on its top edge.
private struct BelowOnly: Shape {
    func path(in r: CGRect) -> Path { Path(CGRect(x: r.minX, y: r.minY - 16, width: r.width, height: r.height + 16)) }
}

extension EnvironmentValues {
    @Entry var noteGrows = false
}

private struct Grown: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        if on { GrownLayout { content }.clipShape(BelowOnly()) } else { content }
    }
}

struct NoteBox<F: Hashable>: View {
    @Environment(\.inBookSheet) var sheetStyle
    let label: String
    let placeholder: String
    @Binding var text: String
    var focus: FocusState<F?>.Binding
    let id: F
    var error: String? = nil
    @Environment(\.v19Final) var final
    @Environment(\.foldMark) var mark
    @Environment(FormGuide.self) var guide: FormGuide?
    @Environment(\.noteGrows) var grows

    var isFocused: Bool { focus.wrappedValue == id }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            box
            V19ErrorLine(text: error)
        }
    }

    var line: Color {
        isFocused ? (sheetStyle ? Theme.v10Ink : Theme.brand) : (sheetStyle ? Theme.v10Field : Theme.field)
    }

    @ViewBuilder var box: some View { if final { edged } else { old } }

    /// The name rests on the first line and moves up onto the border; what to write shows once it has.
    var edged: some View {
        let up = isFocused || !text.isEmpty, hints = isFocused && text.isEmpty
        return ZStack(alignment: .topLeading) {
            TextField("", text: $text, prompt: Text(""), axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .tint(Theme.v10Ink)
                .focused(focus, equals: id)
                .accessibilityLabel(label)
                .accessibilityHint(placeholder)
            Text(placeholder).foregroundStyle(V19.grey)
                .opacity(hints ? 1 : 0)
                .animation(hints ? .easeOut(duration: 0.18).delay(0.14) : .easeOut(duration: 0.08), value: hints)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
        .font(.sauce(size: 16)).foregroundStyle(V19.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .edgeName(label, up: up, in: true)
        .padding(16)
        .modifier(Grown(on: grows))
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .edgeFrame(wrong: error != nil, on: isFocused || mark.next)
        .contentShape(Rectangle())
        .onTapGesture { focus.wrappedValue = id }
        .onChange(of: text) { _, _ in if isFocused, !mark.key.isEmpty { guide?.typing = mark.key } }
    }

    var old: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.sauce(size: 12, weight: sheetStyle ? .regular : .medium)).foregroundStyle(isFocused ? (sheetStyle ? Theme.v10Ink : Theme.brand) : (sheetStyle ? Theme.v10Grey : Theme.ink3))
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Theme.ink4), axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .font(.sauce(size: 16))
                .foregroundStyle(Theme.ink)
                .tint(Theme.brand)
                .focused(focus, equals: id)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(line, lineWidth: isFocused ? (sheetStyle ? 2 : 1.5) : 1)
        )
        .contentShape(Rectangle())
        .onTapGesture { focus.wrappedValue = id }
        .animation(.easeOut(duration: 0.15), value: isFocused)
    }
}

// MARK: - Address block (emergency contact and guarantor, when not the same as yours)

struct AddressIDs<F: Hashable> {
    let zip: F
    let address: F
    let city: F
    let state: F
}

struct AddressFields<F: Hashable>: View {
    var addressLabel = "Their full address"
    @Binding var country: String
    @Binding var zip: String
    @Binding var address: String
    @Binding var city: String
    @Binding var state: String
    var focus: FocusState<F?>.Binding
    let ids: AddressIDs<F>
    @State var showCountry = false
    @State var note: String?
    @State var found = false

    var isIndia: Bool { country == "India" }

    var zipBinding: Binding<String> {
        Binding(get: { zip }, set: { value in
            zip = isIndia ? String(value.filter(\.isNumber).prefix(6)) : String(value.uppercased().prefix(10))
        })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            PickerBox(label: "Country of residence", value: Countries.flagged(country)) {
                focus.wrappedValue = nil; showCountry = true
            }
            FieldBox(label: "Zipcode / Pincode", placeholder: isIndia ? "e.g. 700019" : "e.g. SW8 2LE",
                     text: zipBinding, focus: focus, id: ids.zip,
                     keyboard: isIndia ? .numberPad : .asciiCapable, contentType: .postalCode, caps: .characters,
                     autocorrect: false) { focus.wrappedValue = ids.address }
            if let note {
                HStack(spacing: 6) {
                    Image(systemName: found ? "checkmark.circle.fill" : "info.circle.fill").font(.system(size: 13))
                    Text(note).font(.sauce(size: 13, weight: .medium))
                }
                .foregroundStyle(found ? Theme.okDark : Theme.ink3)
                .transition(.opacity)
            }
            FieldBox(label: addressLabel, placeholder: "House number, street, area", text: $address,
                     focus: focus, id: ids.address, contentType: .fullStreetAddress, caps: .words) { focus.wrappedValue = ids.city }
            HStack(alignment: .top, spacing: 10) {
                FieldBox(label: "City", placeholder: "City", text: $city, focus: focus, id: ids.city,
                         contentType: .addressCity, caps: .words) { focus.wrappedValue = ids.state }
                FieldBox(label: "State / Province", placeholder: "State", text: $state, focus: focus, id: ids.state,
                         contentType: .addressState, caps: .words, submit: .done) { focus.wrappedValue = nil }
            }
        }
        .sheet(isPresented: $showCountry) {
            OptionSheet(title: "Country of residence", options: Countries.names, selection: $country,
                        searchable: true, flags: true)
        }
        .onChange(of: zip) { _, value in lookUp(value) }
    }

    func lookUp(_ value: String) {
        guard isIndia, value.count == 6 else {
            withAnimation { note = nil }
            return
        }
        if let match = Samples.pincodes[value] {
            withAnimation {
                city = match.city
                state = match.state
                found = true
                note = "City and state filled from the pincode"
            }
            Haptics.tap()
            if focus.wrappedValue == ids.zip { focus.wrappedValue = ids.address }
        } else {
            withAnimation {
                found = false
                note = "Prototype knows a few pincodes, like 700019 or 110001. Type the city and state."
            }
        }
    }
}


/// Small contacts button that sits at the right end of a phone field.
struct ContactPickButton: View {
    let action: () -> Void
    @Environment(\.inBookSheet) var sheetStyle
    @Environment(\.v19OnePage) var grouped
    var body: some View {
        Button { Haptics.tap(); action() } label: {
            Pika("contacts", 20)
                .foregroundStyle(grouped ? V19.grey : (sheetStyle ? Theme.v10Ink : Theme.brand))
                .frame(width: 36, height: 36)
                .background(sheetStyle ? Color.clear : Theme.brandSubtle, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Pick from your contacts")
    }
}


// MARK: - Best way to reach you (today's three tick boxes, in one card)

struct ReachCard: View {
    @Binding var selection: Set<String>
    static let options = ["WhatsApp", "Email", "Call"]
    @Environment(\.inBookSheet) var sheetStyle

    var body: some View {
        if sheetStyle { v10Body } else { classicBody }
    }

    var v10Body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Best way to reach you").font(.sauce(size: 16, weight: .semibold)).foregroundStyle(Theme.v10Ink)
            HStack(spacing: 8) {
                ForEach(Self.options, id: \.self) { option in
                    let on = selection.contains(option)
                    Button {
                        Haptics.tap()
                        withAnimation(.snappy(duration: 0.18)) {
                            if on { selection.remove(option) } else { selection.insert(option) }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(on ? Theme.v10Ink : Color.white)
                                .frame(width: 18, height: 18)
                                .overlay {
                                    if on {
                                        Image(systemName: "checkmark").font(.system(size: 10, weight: .heavy)).foregroundStyle(.white)
                                            .transition(.scale.combined(with: .opacity))
                                    } else {
                                        RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Theme.v10Field, lineWidth: 1.5)
                                    }
                                }
                            Text(option).font(.sauce(size: 15, weight: on ? .semibold : .regular)).foregroundStyle(Theme.v10Ink)
                                .lineLimit(1).minimumScaleFactor(0.85)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(on ? Theme.v10Ink : Theme.v10Tile, lineWidth: on ? 2 : 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    var classicBody: some View {
        VStack(spacing: 0) {
            Text("Best way to reach you")
                .font(.sauce(size: 14, weight: .medium))
                .foregroundStyle(Theme.ink3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            Rectangle().fill(sheetStyle ? Theme.sheetDivider : Theme.line).frame(height: 1)
            HStack(spacing: 0) {
                ForEach(Array(Self.options.enumerated()), id: \.offset) { index, option in
                    if index > 0 { Rectangle().fill(sheetStyle ? Theme.sheetDivider : Theme.line).frame(width: 1) }
                    cell(option)
                }
            }
            .frame(height: 50)
        }
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(sheetStyle ? Theme.sheetBorder : Theme.field, lineWidth: 1))
    }

    func cell(_ option: String) -> some View {
        let on = selection.contains(option)
        return Button {
            Haptics.tap()
            withAnimation(.snappy(duration: 0.18)) {
                if on { selection.remove(option) } else { selection.insert(option) }
            }
        } label: {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(on ? Theme.brand : Color.white)
                    .frame(width: 20, height: 20)
                    .overlay {
                        if on {
                            Image(systemName: "checkmark").font(.system(size: 11, weight: .heavy)).foregroundStyle(.white)
                                .transition(.scale.combined(with: .opacity))
                        } else {
                            RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Color(hex: 0xCBD5E1), lineWidth: 1.5)
                        }
                    }
                Text(option).font(.sauce(size: 15)).foregroundStyle(Theme.ink).lineLimit(1).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - Icons

/// The icons of the bookform, from Pikaicons. Drawn as lines, so the line is as thin as asked for at any size, and they take the colour of the
/// words beside them. Small arrows are half as wide as their box; `size` is the box.
struct Pika: View {
    let name: String
    var size: CGFloat = 20
    var line: CGFloat = 1.5
    init(_ name: String, _ size: CGFloat = 20, line: CGFloat = 1.5) { self.name = name; self.size = size; self.line = line }
    /// Drawn in a box of 16: their name in the library is of a box of 24, with a lot of air around them.
    private static let tight: Set<String> = ["chevron-down", "chevron-up", "chevron-left", "chevron-right"]
    var body: some View {
        PikaLine(name: name, box: Self.tight.contains(name) ? 16 : 24)
            .stroke(style: StrokeStyle(lineWidth: line, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

struct PikaLine: Shape {
    let name: String
    let box: CGFloat
    private static var made: [String: Path] = [:]
    static func shape(_ name: String) -> Path {
        if let p = made[name] { return p }
        let p = read(lines[name] ?? "")
        made[name] = p
        return p
    }
    func path(in r: CGRect) -> Path {
        let k = r.width / box
        return Self.shape(name).applying(CGAffineTransform(translationX: r.midX, y: r.midY).scaledBy(x: k, y: k).translatedBy(x: -12, y: -12))
    }

    /// M, L, H, V, C and Z, all in absolute numbers: that is all these icons use.
    private static func read(_ s: String) -> Path {
        var p = Path(), kind: Character = "M", n: [CGFloat] = [], now = CGPoint.zero
        func go() {
            var i = 0
            switch kind {
            case "M": if n.count > 1 { now = CGPoint(x: n[0], y: n[1]); p.move(to: now) }
            case "L": while i + 1 < n.count { now = CGPoint(x: n[i], y: n[i + 1]); p.addLine(to: now); i += 2 }
            case "H": for x in n { now.x = x; p.addLine(to: now) }
            case "V": for y in n { now.y = y; p.addLine(to: now) }
            case "C":
                while i + 5 < n.count {
                    now = CGPoint(x: n[i + 4], y: n[i + 5])
                    p.addCurve(to: now, control1: CGPoint(x: n[i], y: n[i + 1]), control2: CGPoint(x: n[i + 2], y: n[i + 3]))
                    i += 6
                }
            case "Z": p.closeSubpath()
            default: break
            }
            n = []
        }
        var word = ""
        func end() { if let v = Double(word) { n.append(v) }; word = "" }
        var first = true
        for c in s {
            if c.isLetter { end(); if !first { go() }; first = false; kind = c }
            else if c == " " || c == "," { end() }
            else { word.append(c) }
        }
        end(); go()
        return p
    }

    private static let lines: [String: String] = [
        "shield-check": "M9.1334 12.0191L11.1401 14.0237C12.1242 12.303 13.499 10.8499 15.1334 9.73381M10.8837 2.36804L5.4961 4.31356C4.34691 4.72854 3.56421 5.799 3.51725 7.01992L3.39 10.3285C3.23232 14.4282 5.36929 18.2749 8.93337 20.3071L10.454 21.1741C11.3549 21.6878 12.4571 21.6998 13.3689 21.2059L14.8575 20.3995C18.6748 18.3318 20.9189 14.2123 20.586 9.88366L20.359 6.93316C20.2685 5.7566 19.4967 4.74238 18.3868 4.34159L12.9216 2.36804C12.2631 2.13025 11.5422 2.13025 10.8837 2.36804Z",
        "headphones": "M20.9934 15.618C21.3545 14.356 20.6246 13.0399 19.3626 12.678C18.1001 12.316 16.7832 13.046 16.4212 14.3084L15.3724 17.9659C15.0104 19.2284 15.7404 20.5453 17.0029 20.9073C18.2654 21.2693 19.5823 20.5393 19.9443 19.2768L20.9934 15.618ZM20.9934 15.618C21.3295 14.6447 21.512 13.5997 21.512 12.5121C21.512 7.25872 17.2533 3 11.9999 3C6.74651 3 2.48779 7.25872 2.48779 12.5121C2.48779 13.5995 2.67024 14.6442 3.0062 15.6174M20.9934 15.618C20.9909 15.6254 20.9883 15.6327 20.9858 15.6401M3.0062 15.6174C2.64547 14.3555 3.37534 13.0398 4.63718 12.6779C5.89965 12.3159 7.21656 13.0459 7.57856 14.3084L8.62732 17.9658C8.98933 19.2283 8.25936 20.5452 6.99689 20.9072C5.73441 21.2692 4.41751 20.5392 4.0555 19.2768L3.0062 15.6174ZM3.0062 15.6174C3.01213 15.6346 3.01811 15.6518 3.02414 15.6689",
        "back": "M15 18.0005C12.8192 16.4235 10.8636 14.5776 9.18284 12.5106C8.93905 12.2108 8.93905 11.7902 9.18284 11.4904C10.8636 9.42342 12.8192 7.5775 15 6.00049",
        "chevron-down": "M8 10.1392C9.06206 11.601 10.3071 12.9104 11.7021 14.0334C11.8774 14.1744 12.1226 14.1744 12.2979 14.0334C13.6929 12.9104 14.9379 11.601 16 10.1392",
        "chevron-up": "M8 14C9.06206 12.5381 10.3071 11.2287 11.7021 10.1058C11.8774 9.96473 12.1226 9.96473 12.2979 10.1058C13.6929 11.2287 14.9379 12.5381 16 14",
        "chevron-left": "M14.1252 8.13916C12.6634 9.20122 11.354 10.4462 10.231 11.8413C10.09 12.0165 10.09 12.2618 10.231 12.437C11.354 13.8321 12.6634 15.0771 14.1252 16.1392",
        "chevron-right": "M10 8.13916C11.4619 9.20122 12.7713 10.4462 13.8942 11.8413C14.0353 12.0165 14.0353 12.2618 13.8942 12.437C12.7713 13.8321 11.4619 15.0771 10 16.1392",
        "arrow-down": "M6 14.1696C7.55556 16.273 9.37278 18.1622 11.4057 19.7905C11.5801 19.9302 11.79 20 12 20M18 14.1696C16.4444 16.273 14.6272 18.1622 12.5943 19.7905C12.4199 19.9302 12.21 20 12 20M12 20L12 4",
        "close": "M6 18L12 12M12 12L18 6M12 12L6 6M12 12L18 18",
        "calendar": "M8 2V4.12777M8 6V4.12777M16 2V4.12777M16 6V4.12777M8 4.12777C7.50219 4.19536 7.08538 4.29871 6.7039 4.45672C5.23373 5.06569 4.06569 6.23373 3.45672 7.7039C3.20333 8.31564 3.09052 9.01824 3.0403 10C3 10.7878 3 11.7554 3 13C3 15.7956 3 17.1935 3.45672 18.2961C4.06569 19.7663 5.23373 20.9343 6.7039 21.5433C7.80653 22 9.20435 22 12 22C14.7956 22 16.1935 22 17.2961 21.5433C18.7663 20.9343 19.9343 19.7663 20.5433 18.2961C21 17.1935 21 15.7956 21 13C21 11.7554 21 10.7878 20.9597 10M20.9597 10C20.9095 9.01824 20.7967 8.31564 20.5433 7.7039C19.9343 6.23373 18.7663 5.06569 17.2961 4.45672C16.9146 4.29871 16.4978 4.19536 16 4.12777M20.9597 10H3.0403M8 4.12777C8.94106 4 10.1716 4 12 4C13.8284 4 15.0589 4 16 4.12777",
        "search": "M21 21L14.9497 14.9497M14.9497 14.9497C16.2165 13.683 17 11.933 17 10C17 6.13401 13.866 3 10 3C6.13401 3 3 6.13401 3 10C3 13.866 6.13401 17 10 17C11.933 17 13.683 16.2165 14.9497 14.9497Z",
        "contacts": "M18.9946 19.1467C18.893 17.3926 17.3672 16 15.5 16H8.5C6.63276 16 5.10703 17.3926 5.00539 19.1467M5.00539 19.1467C6.80867 20.9119 9.27726 22 12 22C14.7227 22 17.1913 20.9119 18.9946 19.1467C20.8491 17.3314 22 14.8001 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 14.8001 3.15087 17.3314 5.00539 19.1467ZM15 10C15 11.6569 13.6569 13 12 13C10.3431 13 9 11.6569 9 10C9 8.34315 10.3431 7 12 7C13.6569 7 15 8.34315 15 10Z",
        "upload": "M3 15C3 17.7614 5.23858 20 8 20H16C18.7614 20 21 17.7614 21 15M9 6.81153C9.74024 5.82454 10.599 4.93322 11.5564 4.15739C11.6859 4.05246 11.843 4 12 4M15 6.81153C14.2598 5.82454 13.401 4.93322 12.4436 4.15739C12.3141 4.05246 12.157 4 12 4M12 4V15",
        "chat": "M8 10H16M8 14H12M21 12C21 16.9706 16.9706 21 12 21C11.5683 21 11.1437 20.9696 10.7283 20.9108C9.52459 20.7406 8.92273 20.6555 8.76429 20.6433C8.5069 20.6234 8.59919 20.6266 8.34105 20.6286C8.18217 20.6298 8.00106 20.6428 7.6393 20.6686L5.48597 20.8224C4.62856 20.8837 4.19982 20.9143 3.87922 20.7623C3.59778 20.6289 3.37113 20.4022 3.2377 20.1208C3.0857 19.8002 3.11632 19.3715 3.17757 18.514L3.33138 16.3607C3.35723 15.9988 3.37015 15.8179 3.37139 15.6589C3.37339 15.4008 3.37659 15.4931 3.35674 15.2357C3.34452 15.0773 3.2594 14.4754 3.08915 13.2717C3.03039 12.8563 3 12.4317 3 12C3 7.02944 7.02944 3 12 3C16.9706 3 21 7.02944 21 12Z",
        "tag": "M8.5105 8.51245H8.5305M15.7725 5.87298L18.194 8.29448C19.5101 9.6106 20.1682 10.2687 20.5277 10.9743C21.2543 12.4003 21.2543 14.0881 20.5277 15.5142C20.1682 16.2198 19.5101 16.8779 18.194 18.194C16.8779 19.5101 16.2198 20.1682 15.5142 20.5277C14.0881 21.2543 12.4003 21.2543 10.9743 20.5277C10.2687 20.1682 9.6106 19.5101 8.29448 18.194L5.87297 15.7725C4.75976 14.6593 4.20315 14.1026 3.81725 13.45C3.47524 12.8716 3.23281 12.2399 3.1001 11.5811C2.95035 10.8379 2.99172 10.0518 3.07447 8.47968L3.11768 7.65876C3.19793 6.13396 3.23805 5.37156 3.55489 4.78079C3.83397 4.26041 4.26041 3.83397 4.78079 3.55489C5.37156 3.23805 6.13396 3.19793 7.65876 3.11768L8.47968 3.07447C10.0518 2.99172 10.8379 2.95035 11.5811 3.1001C12.2399 3.23281 12.8716 3.47524 13.45 3.81725C14.1026 4.20315 14.6593 4.75976 15.7725 5.87298ZM9.4895 8.48779C9.4895 9.04008 9.04179 9.48779 8.4895 9.48779C7.93722 9.48779 7.4895 9.04008 7.4895 8.48779C7.4895 7.93551 7.93722 7.48779 8.4895 7.48779C9.04179 7.48779 9.4895 7.93551 9.4895 8.48779Z",
        "gift": "M14.5 7H19.5C19.9647 7 20.197 7 20.3902 7.03843C21.1836 7.19624 21.8038 7.81644 21.9616 8.60982C22 8.80302 22 9.03535 22 9.5C22 9.96465 22 10.197 21.9616 10.3902C21.8038 11.1836 21.1836 11.8038 20.3902 11.9616C20.2831 11.9829 20.164 11.9924 20 11.9966C19.8681 12 19.7071 12 19.5 12H12M20 11.9966V16.2C20 17.8802 20 18.7202 19.673 19.362C19.3854 19.9265 18.9265 20.3854 18.362 20.673C17.7202 21 16.8802 21 15.2 21H12M9.5 7H4.5C4.03534 7 3.80302 7 3.60982 7.03843C2.81644 7.19624 2.19624 7.81644 2.03843 8.60982C2 8.80302 2 9.03535 2 9.5C2 9.96465 2 10.197 2.03843 10.3902C2.19624 11.1836 2.81644 11.8038 3.60982 11.9616C3.7169 11.9829 3.83599 11.9924 4 11.9966C4.13189 12 4.29291 12 4.5 12H12M4 11.9966V16.2C4 17.8802 4 18.7202 4.32698 19.362C4.6146 19.9265 5.07354 20.3854 5.63803 20.673C6.27976 21 7.11984 21 8.8 21H12M14.5 7C15.8807 7 17 5.88071 17 4.5C17 3.11929 15.8807 2 14.5 2C13.1193 2 12 3.11929 12 4.5M14.5 7H12M12 4.5C12 3.11929 10.8807 2 9.5 2C8.11929 2 7 3.11929 7 4.5C7 5.88071 8.11929 7 9.5 7M12 4.5V7M9.5 7H12M12 21V12M12 12V7",
        "refresh": "M17.4999 2.47363C18.0091 3.66573 18.3614 4.91832 18.5484 6.2C18.5805 6.41989 18.4578 6.63253 18.2513 6.71469C18.191 6.7387 18.1305 6.7623 18.0699 6.78551M6.49987 21.5262C5.99066 20.3341 5.63833 19.0815 5.4513 17.7998C5.41921 17.5799 5.54198 17.3673 5.74846 17.2851C5.80879 17.2611 5.86926 17.2375 5.92987 17.2143M14.4999 7.66979C15.7224 7.5225 16.9213 7.22534 18.0699 6.78551M18.0699 6.78551C17.4972 6.11891 16.8041 5.53603 15.9999 5.07171C12.1735 2.86257 7.28081 4.17357 5.07167 7.99991C4.05722 9.75698 3.78506 11.7389 4.15789 13.5826M19.9085 10.7925C20.1745 12.5275 19.874 14.3615 18.9281 15.9999C16.7189 19.8263 11.8262 21.1373 7.99987 18.9281C7.19564 18.4638 6.50253 17.8809 5.92987 17.2143M9.49987 16.33C8.27739 16.4773 7.07842 16.7745 5.92987 17.2143",
        "clock": "M11.9995 8V12.8164C11.9995 12.9874 12.0869 13.1465 12.2311 13.2383L14.9995 15M21.1496 12.0001C21.1496 17.0535 17.053 21.1501 11.9996 21.1501C6.9462 21.1501 2.84961 17.0535 2.84961 12.0001C2.84961 6.94669 6.9462 2.8501 11.9996 2.8501C17.053 2.8501 21.1496 6.94669 21.1496 12.0001Z",
        "edit": "M3 20.9955L5.72665 20.9999C6.11608 21.0005 6.31079 21.0008 6.49406 20.9568C6.65654 20.9178 6.81188 20.8534 6.95435 20.7658C7.11505 20.6669 7.25274 20.5287 7.52811 20.2521L20.5014 7.22177C21.0315 6.68941 21.1632 5.86631 20.7594 5.21582C20.2713 4.42948 19.6037 3.75331 18.8267 3.25131C18.204 2.84896 17.3862 2.93708 16.8626 3.46297L3.8099 16.573C3.54444 16.8396 3.41171 16.973 3.31544 17.1282C3.23007 17.2658 3.16608 17.4156 3.12568 17.5726C3.08011 17.7497 3.07546 17.9381 3.06616 18.3151L3 20.9955Z",
    ]
}
