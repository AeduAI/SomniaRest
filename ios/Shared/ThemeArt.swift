import SwiftUI

// The crescent of the app icon, the theme picker and the widget. Drawn here
// because SF Symbols may not be used in app icons.
struct Crescent: Shape {
    func path(in rect: CGRect) -> Path {
        let d = min(rect.width, rect.height)
        let moon = CGRect(x: rect.midX - d / 2, y: rect.midY - d / 2, width: d, height: d)
        let bite = moon.offsetBy(dx: d * 0.36, dy: -d * 0.24).insetBy(dx: d * 0.05, dy: d * 0.05)
        return Path(ellipseIn: moon).subtracting(Path(ellipseIn: bite))
    }
}
// A theme's app icon: its night sky (Paper Moon: its paper), the crescent,
// a few stars and the horizon line of the in-app MoonArt. The theme picker
// shows this view live and scripts/render_icons.swift renders it into the
// asset catalog, so the preview and the installed icon cannot drift apart.
struct ThemeIconArt: View {
    let theme: AppTheme
    private static let stars: [(x: CGFloat, y: CGFloat, r: CGFloat)] = [
        (0.20, 0.27, 0.014), (0.31, 0.16, 0.009), (0.77, 0.21, 0.012),
        (0.84, 0.47, 0.009), (0.17, 0.55, 0.010), (0.64, 0.12, 0.008),
    ]
    var body: some View {
        let colors = theme.iconColors
        Canvas { context, size in
            let s = min(size.width, size.height)
            let rect = CGRect(origin: .zero, size: size)
            context.fill(Path(rect), with: .color(Color(hex: colors.background)))
            context.fill(Path(rect), with: .radialGradient(
                Gradient(colors: [Color(hex: colors.glow), Color(hex: colors.background)]),
                center: CGPoint(x: size.width / 2, y: 0), startRadius: 0, endRadius: s * 0.95))
            for star in Self.stars {
                let r = star.r * s
                context.fill(Path(ellipseIn: CGRect(x: star.x * s - r, y: star.y * s - r, width: r * 2, height: r * 2)),
                             with: .color(Color(hex: colors.secondary).opacity(0.6)))
            }
            var horizon = Path()
            horizon.move(to: CGPoint(x: -0.02 * s, y: 0.80 * s))
            horizon.addQuadCurve(to: CGPoint(x: 1.02 * s, y: 0.87 * s), control: CGPoint(x: 0.42 * s, y: 0.60 * s))
            context.stroke(horizon, with: .color(Color(hex: colors.accent).opacity(0.3)), lineWidth: 0.012 * s)
            let d = 0.44 * s
            let moon = Crescent().path(in: CGRect(x: -d / 2, y: -d / 2, width: d, height: d))
                .applying(CGAffineTransform(rotationAngle: -.pi / 12))
                .applying(CGAffineTransform(translationX: 0.53 * s, y: 0.43 * s))
            context.fill(moon, with: .color(Color(hex: colors.accent)))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
