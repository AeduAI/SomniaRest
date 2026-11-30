import SwiftUI

extension Color {
    init(hex: UInt32) { self.init(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, opacity: 1) }
}
// The colours a view draws with: the chosen theme's day or night set.
struct Palette {
    var theme: AppTheme = .dusk
    let dark: Bool
    // Vigil is the after-deadline state. DESIGN.md dims body copy to the
    // secondary tone and fades illustration there only; plain system dark mode
    // during planning keeps the full text/secondary hierarchy.
    var vigil = false
    init(theme: AppTheme = .dusk, dark: Bool, vigil: Bool = false) {
        self.theme = theme
        self.dark = dark
        self.vigil = vigil
    }
    private var colors: ThemeColors { dark ? theme.night : theme.day }
    var background: Color { Color(hex: colors.background) }
    var surface: Color { Color(hex: colors.surface) }
    var text: Color { Color(hex: dark && vigil ? colors.secondary : colors.text) }
    var secondary: Color { Color(hex: colors.secondary) }
    var accent: Color { Color(hex: colors.accent) }
    var onAccent: Color { Color(hex: colors.onAccent) }
    var border: Color { Color(hex: colors.border) }
    var glow: Color { Color(hex: colors.glow) }
    var quiet: Color { Color(hex: colors.quiet) }
    var raised: Color { Color(hex: colors.raised) }
    // Headings and display numerals: serif except for Lavender Hush.
    var display: Font.Design { theme.serifDisplay ? .serif : .default }
}
extension View {
    // Spaced capitals are a Latin typographic device (DESIGN.md eyebrows and
    // captions). Chinese spaced that far reads as scattered characters, and
    // uppercasing turned "App" inside Chinese labels into "APP".
    func eyebrowCaps(_ tracking: CGFloat) -> some View {
        let latin = Copy.locale.language.languageCode != .chinese
        return self.textCase(latin ? .uppercase : nil).tracking(latin ? tracking : 0.5)
    }
}
struct PaletteKey: EnvironmentKey { static let defaultValue = Palette(dark: false) }
extension EnvironmentValues {
    var palette: Palette { get { self[PaletteKey.self] } set { self[PaletteKey.self] = newValue } }
}
