import SwiftUI

// MARK: - Bookform steps in the chosen direction
//
// The steps, fields, skeleton swap, answer pills and footer are the same in every direction.
// Only what the step sits on changes: a pinned card (v14), a clipboard (v15),
// or the plain white page (v17 and v19).

/// How far the step's content sits from the edge of whatever it's drawn on.
private struct StepInsetKey: EnvironmentKey { static let defaultValue: CGFloat = 24 }
private struct StepTitleSizeKey: EnvironmentKey { static let defaultValue: CGFloat = 26 }
extension EnvironmentValues {
    var stepInset: CGFloat {
        get { self[StepInsetKey.self] }
        set { self[StepInsetKey.self] = newValue }
    }
    var stepTitleSize: CGFloat {
        get { self[StepTitleSizeKey.self] }
        set { self[StepTitleSizeKey.self] = newValue }
    }
}

struct BookStepSurface<Content: View>: View {
    let direction: Direction
    let step: Int
    @ViewBuilder let content: Content

    static var icons: [String] { ["person", "person.text.rectangle", "graduationcap", "cross.case", "checkmark.shield"] }

    var body: some View {
        switch direction {
        case .pinned: pinned
        case .clipboard: sheet.padding(.top, 8)
        case .stayCard, .sheet, .joined, .onePage, .folds: content
        }
    }

    // v14: the step on a white card, two blank sheets behind it, the badge in a notch on top.
    var pinned: some View {
        ZStack(alignment: .top) {
            blank.modifier(LeadCardPose(x: -3, y: 13, rotation: -1.6, scale: 0.94))
            blank.modifier(LeadCardPose(x: 3, y: 8, rotation: 2.2, scale: 0.97))
            content
                .padding(.top, 16)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: LeadTheme.navy.opacity(0.28), radius: 16, y: 14)
                .shadow(color: LeadTheme.navy.opacity(0.12), radius: 2, y: 2)
        }
        .compositingGroup()
        .mask {
            ZStack(alignment: .top) {
                Rectangle().padding(-900)
                Circle().frame(width: 46, height: 46).offset(y: -23).blendMode(.destinationOut)
            }
            .compositingGroup()
        }
        .overlay(alignment: .top) {
            StepMedal(icon: Self.icons[min(max(step - 1, 0), 4)], done: false, progress: CGFloat(step - 1) / 5)
                .offset(y: -22)
                .animation(LeadMotion.card, value: step)
        }
        .environment(\.stepInset, 20)
        .environment(\.stepTitleSize, 22)
        .padding(.horizontal, 16)
        .padding(.top, 30)
        .padding(.bottom, 14)
    }

    var blank: some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.white)
            .shadow(color: LeadTheme.navy.opacity(0.2), radius: 16, y: 14)
    }

    // v15: the clipboard belongs to the lead form only. Once the bookform starts, the step is on a plain white sheet.
    // v15 and v16: a white sheet with rounded top (under the ID card on v16), running into the footer.
    var sheet: some View {
        content
            .padding(.top, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.white)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous))
            .environment(\.stepTitleSize, 22)
    }
}

/// v16: the ID card fills in as each step is answered. Tap a filled line to go back to that step,
/// like the answer pills.
struct BookIDCard: View {
    @Environment(Nav.self) var nav
    @Environment(Booking.self) var booking
    let step: Int

    var body: some View {
        let b = booking
        let from = [b.city, b.residence].filter { !$0.isEmpty }.joined(separator: ", ")
        let em = b.emName.isEmpty ? "" : (b.relation.isEmpty ? b.emName : "\(b.emName) (\(b.relation))")
        let values = [b.fullName, step > 1 ? from : "", b.university, em]
        let keys = ["NAME", "FROM", "STUDYING", "EMERGENCY"]
        return IDCard(rows: keys.indices.map { i in
            IDCard.Row(key: keys[i], value: values[i], action: i + 1 < step ? { nav.goSheet(i + 1) } : nil)
        }, compact: true)
        .padding(.horizontal, 24)
        .padding(.top, 4)
        .padding(.bottom, 16)
    }
}
