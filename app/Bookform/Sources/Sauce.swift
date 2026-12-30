import SwiftUI
import UIKit
import CoreText

/// Open Sauce One, the font of Amber's own iOS app. Icons (SF Symbols) stay on the system font so their weights keep working.
enum Sauce {
    static func name(_ weight: Font.Weight) -> String {
        switch weight {
        case .bold: "OpenSauceOne-Bold"
        case .heavy, .black: "OpenSauceOne-ExtraBold"
        case .semibold: "OpenSauceOne-SemiBold"
        case .medium: "OpenSauceOne-Medium"
        default: "OpenSauceOne-Regular"
        }
    }

    /// The fonts ship inside the app; this makes them available before the first screen draws.
    static func register() {
        let files = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        for file in files { CTFontManagerRegisterFontsForURL(file as CFURL, .process, nil) }
        assert(UIFont(name: "OpenSauceOne-SemiBold", size: 16) != nil, "Open Sauce One is missing from the app")

        let bar = UINavigationBar.appearance()
        bar.titleTextAttributes = [.font: ui(17, .semibold)]
        bar.largeTitleTextAttributes = [.font: ui(32, .bold)]
        UIBarButtonItem.appearance().setTitleTextAttributes([.font: ui(17)], for: .normal)
    }

    /// 120% of the text size, rounded the way Figma does it.
    static func line(_ size: CGFloat) -> CGFloat { (size * 1.2).rounded() }

    static func ui(_ size: CGFloat, _ weight: Font.Weight = .regular) -> UIFont {
        UIFont(name: name(weight), size: size) ?? .systemFont(ofSize: size)
    }
}

extension Font {
    /// Fixed sizes, like the `.system(size:)` calls this replaced.
    static func sauce(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(Sauce.name(weight), fixedSize: size)
    }
}

extension View {
    /// Every text in the app sits on a line 120% of its size, whatever the size.
    @ViewBuilder func sauceLines() -> some View {
        if #available(iOS 26.0, *) { lineHeight(.multiple(factor: 1.2)) } else { self }
    }

    /// A heading that runs onto a second line gets more room between its lines (130% on the enquiry form).
    @ViewBuilder func sauceLines(exactly points: CGFloat) -> some View {
        if #available(iOS 26.0, *) { lineHeight(.exact(points: points)) } else { lineSpacing(1) }
    }
}
