import SwiftUI

// MARK: - Payment (Figma "8 · Payment")

/// Payment happens on a third party's page, so there is nothing of ours to draw here: just its name, and a tap
/// anywhere goes on, the way it does in Figma. It takes its turn after Check your details.
struct V19PayPage: View {
    @Environment(Nav.self) var nav
    @Environment(V19Bar.self) var bar

    var body: some View {
        Button {
            Haptics.tap()
            // The door opens over this page, so nothing else is seen in between.
            nav.goSheet(8)
        } label: {
            Text("Payment gateway").font(.sauce(size: 24, weight: .bold)).foregroundStyle(V19.heading)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .ignoresSafeArea()
        .modifier(V19Turn(on: bar.paying, side: 1))
        .accessibilityHint("Goes on to the booking")
        .accessibilityHidden(!bar.paying)
    }
}
