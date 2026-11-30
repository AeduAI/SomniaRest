import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

extension Path {
    init(_ commands: [IconDrawing.Command], transform: CGAffineTransform = .identity) {
        self.init()
        for command in commands {
            switch command {
            case .move(let p): move(to: p.applying(transform))
            case .line(let p): addLine(to: p.applying(transform))
            case .curve(let c1, let c2, let p): addCurve(to: p.applying(transform), control1: c1.applying(transform), control2: c2.applying(transform))
            case .close: closeSubpath()
            }
        }
    }
}
// One layer of a design icon, fitted from its 24-unit box into the frame.
struct IconPath: Shape {
    let commands: [IconDrawing.Command]
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 24
        return Path(commands, transform: CGAffineTransform(translationX: rect.midX - 12 * scale, y: rect.midY - 12 * scale).scaledBy(x: scale, y: scale))
    }
}
// A design icon drawn like the prototype's `.ic` class: round strokes in the
// current foreground style. `weight` is in the icon's own 24-unit grid (the
// prototype uses 1.5, and 1.6 for its small 18px size), so lines keep their
// proportion at any size. Sizes follow Dynamic Type unless `scales` is off.
struct Icon: View {
    let name: IconName
    var size: CGFloat = 20
    var weight: CGFloat = 1.6
    var scales = true
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1
    init(_ name: IconName, size: CGFloat = 20, weight: CGFloat = 1.6, scales: Bool = true) {
        self.name = name
        self.size = size
        self.weight = weight
        self.scales = scales
    }
    var body: some View {
        let side = scales ? size * textScale : size
        let drawing = name.drawing
        ZStack {
            IconPath(commands: drawing.stroked)
                .stroke(style: StrokeStyle(lineWidth: weight * side / 24, lineCap: .round, lineJoin: .round))
            if !drawing.filled.isEmpty { IconPath(commands: drawing.filled).fill() }
        }
        .frame(width: side, height: side)
        // Beside text, sit centred on the capitals rather than on the
        // baseline (a custom view otherwise aligns its bottom edge there).
        .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + side * 0.3 }
        .alignmentGuide(.lastTextBaseline) { $0[VerticalAlignment.center] + side * 0.3 }
        .accessibilityHidden(true)
    }
    #if canImport(UIKit)
    // Tab bar items take an Image, so the icon is rendered once as a template
    // image and tinted by the system like an SF Symbol.
    @MainActor private static var tabImages: [IconName: UIImage] = [:]
    @MainActor static func tabImage(_ name: IconName) -> UIImage {
        if let image = tabImages[name] { return image }
        let renderer = ImageRenderer(content: Icon(name, size: 25, weight: 1.6, scales: false).foregroundStyle(.black))
        renderer.scale = 3
        let image = (renderer.uiImage ?? UIImage()).withRenderingMode(.alwaysTemplate)
        tabImages[name] = image
        return image
    }
    #endif
}
// The prototype's `.tick`: an empty 22pt ring, or a filled accent disc with a
// check (or another mark, such as the pen of "Something else") once chosen.
struct SelectionTick: View {
    let selected: Bool
    var mark: IconName = .check
    @Environment(\.palette) private var p
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 22
    var body: some View {
        ZStack {
            Circle().fill(selected ? p.accent : .clear)
            Circle().strokeBorder(selected ? p.accent : p.border, lineWidth: 1.5)
            if selected { Icon(mark, size: side * 14 / 22, weight: 2.4, scales: false).foregroundStyle(p.onAccent) }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}
// The prototype's `.ic-box`: an icon on a rounded tile, accent on the quiet
// fill when `on`, secondary on the raised fill otherwise.
struct IconBox: View {
    let icon: IconName
    var on = true
    var side: CGFloat = 32
    @Environment(\.palette) private var p
    var body: some View {
        Icon(icon, size: 18, scales: false)
            .foregroundStyle(on ? p.accent : p.secondary)
            .frame(width: side, height: side)
            .background(on ? p.quiet : p.raised, in: RoundedRectangle(cornerRadius: min(14, side * 0.35), style: .continuous))
            .accessibilityHidden(true)
    }
}
// The prototype's note rows (`card quiet row` with an accent info icon, or a
// plain `card row` with a secondary icon) for short explanations.
struct NoteCard: View {
    let icon: IconName
    let text: Text
    var quiet = true
    @Environment(\.palette) private var p
    init(icon: IconName, quiet: Bool = true, _ text: Text) {
        self.icon = icon
        self.quiet = quiet
        self.text = text
    }
    init(icon: IconName, quiet: Bool = true, _ string: LocalizedStringResource) {
        self.init(icon: icon, quiet: quiet, Text(string))
    }
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Icon(icon, size: 18).foregroundStyle(quiet ? p.accent : p.secondary)
            text.font(.footnote).foregroundStyle(p.secondary).lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(quiet ? p.quiet : p.surface, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}
// Primary-button titles that lead on, like the prototype's "Continue ›".
struct ContinueLabel: View {
    let title: LocalizedStringResource
    init(_ title: LocalizedStringResource) { self.title = title }
    var body: some View {
        HStack(spacing: 6) { Text(title); Icon(.chev, size: 17, weight: 2) }
            .accessibilityElement(children: .combine)
    }
}
// Disclosure rows with the design's thin `i-chev`, turning down when open,
// in place of the heavier system indicator.
struct ChevronDisclosureStyle: DisclosureGroupStyle {
    @Environment(\.palette) private var p
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.24)) { configuration.isExpanded.toggle() }
            } label: {
                HStack(spacing: 8) {
                    configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                    Icon(.chev, size: 18).foregroundStyle(p.secondary)
                        .rotationEffect(.degrees(configuration.isExpanded ? 90 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isButton)
            .accessibilityValue(configuration.isExpanded ? "Expanded" : "Collapsed")
            if configuration.isExpanded { configuration.content }
        }
    }
}
