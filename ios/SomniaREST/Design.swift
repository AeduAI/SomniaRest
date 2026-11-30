import SwiftUI

struct PrimaryButton: ButtonStyle {
    @Environment(\.palette) var p
    @Environment(\.isEnabled) var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.body.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 17)
            .foregroundStyle(p.onAccent).background(p.accent.opacity(enabled ? (configuration.isPressed ? 0.75 : 1) : 0.35), in: Capsule())
    }
}
struct SecondaryButton: ButtonStyle {
    @Environment(\.palette) var p
    @Environment(\.isEnabled) var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.body.weight(.medium)).frame(maxWidth: .infinity).padding(.vertical, 15)
            .foregroundStyle(p.accent.opacity(enabled ? (configuration.isPressed ? 0.6 : 1) : 0.4))
            .overlay(Capsule().stroke(p.border, lineWidth: 1))
            .contentShape(Capsule())
    }
}
struct QuietButton: ButtonStyle {
    var destructive = false
    // Escape hatches in the vigil state: DESIGN.md keeps saturated colour
    // (red included) off the dark night screens.
    var muted = false
    @Environment(\.palette) var p
    @Environment(\.isEnabled) var enabled
    private var tint: Color { destructive ? .red : (muted ? p.secondary : p.accent) }
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.body).multilineTextAlignment(.leading)
            .foregroundStyle(tint.opacity(enabled ? (configuration.isPressed ? 0.6 : 1) : 0.4))
            .frame(minHeight: 44).frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
    }
}
struct Card<Content: View>: View {
    @Environment(\.palette) var p
    @ViewBuilder var content: Content
    var body: some View { VStack(alignment: .leading, spacing: 18) { content }.frame(maxWidth: .infinity, alignment: .leading).padding(22).background(p.surface, in: RoundedRectangle(cornerRadius: 22)) }
}
// The prototype's `.opt`: a choice on the surface fill (radius --r-md); once
// chosen, the raised fill with a 1px accent border.
struct OptionCard<Content: View>: View {
    let selected: Bool
    var padding: CGFloat = 16
    @ViewBuilder var content: Content
    @Environment(\.palette) private var p
    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(selected ? p.raised : p.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(p.accent, lineWidth: selected ? 1 : 0))
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
struct Page<Content: View>: View {
    @Environment(\.palette) var p
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 26) { content }.padding(24).frame(maxWidth: 600).frame(maxWidth: .infinity) }
            .background(p.background).foregroundStyle(p.text)
    }
}
// Text parameters of the shared components are LocalizedStringResource: a
// literal at the call site is extracted into the String Catalog, and copy
// built in the model (tone messages, theme names) passes straight through.
struct Heading: View {
    let eyebrow: LocalizedStringResource
    let title: LocalizedStringResource
    var subtitle: LocalizedStringResource? = nil
    @Environment(\.palette) var p
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(eyebrow).font(.caption.weight(.semibold)).eyebrowCaps(2).foregroundStyle(p.secondary)
            Text(title).font(.system(.largeTitle, design: p.display)).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle { Text(subtitle).font(.body).foregroundStyle(p.secondary).lineSpacing(5) }
        }
    }
}
extension View {
    // Root tabs name themselves with a large page heading. The bar stays — it
    // supplies the soft scroll-edge fade under the status bar — but shows no
    // title, which only overlapped the scrolled heading. The title still
    // names the screen for VoiceOver and back navigation.
    func untitledBar(_ title: LocalizedStringResource) -> some View {
        navigationTitle(Text(title)).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
    }
}
// Label and value side by side; stacked at accessibility text sizes, where
// sharing one line squeezed labels into hyphenated fragments ("morn-ing").
struct ValueRow<Title: View, Value: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    @ViewBuilder var title: Title
    @ViewBuilder var value: Value
    var body: some View {
        if size.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) { title; value }.frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline) { title; Spacer(minLength: 12); value }
        }
    }
}
// The bold title on each settings detail page; a header for VoiceOver's rotor.
struct PageTitle: View {
    let text: LocalizedStringResource
    init(_ text: LocalizedStringResource) { self.text = text }
    var body: some View { Text(text).font(.title2.bold()).accessibilityAddTraits(.isHeader) }
}
// The moon illustrations of the design prototype (prototype/index.html), drawn
// in the prototype's own SVG coordinates: a solid accent crescent on a soft
// sky disc with small stars — plus two hills on the welcome scene (frame 01),
// the strip in the planned card (frame 07), and the smaller REST Mode scene
// of frame 08. The earlier version used the
// hairline "moon" SF Symbol in a flat ellipse, which read as a UI icon, not
// as the artwork of the design.
struct MoonArt: View {
    enum Scene { case welcome, planned, rest }
    var scene: Scene = .welcome
    @Environment(\.palette) var p
    @Environment(\.dynamicTypeSize) private var size
    var body: some View {
        // Purely decorative; at accessibility text sizes it only pushed the
        // plan and actions off screen.
        if !size.isAccessibilitySize { art }
    }
    private var viewBox: CGSize {
        switch scene {
        case .welcome: CGSize(width: 330, height: 200)
        case .planned: CGSize(width: 300, height: 68)
        case .rest: CGSize(width: 200, height: 92)
        }
    }
    private var art: some View {
        Canvas { context, canvas in
            let box = viewBox
            let scale = min(canvas.width / box.width, canvas.height / box.height)
            context.translateBy(x: (canvas.width - box.width * scale) / 2, y: (canvas.height - box.height * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            // The hills are circles reaching past the scene; the SVG clips them to its box.
            context.clip(to: Path(CGRect(origin: .zero, size: box)))
            switch scene {
            case .welcome:
                stars(context, [(42, 34, 1.6, 0.8), (86, 18, 1.1, 0.55), (128, 46, 1.4, 0.65), (272, 28, 1.3, 0.6), (300, 62, 1, 0.45), (60, 74, 1, 0.4)])
                context.fill(circle(215, 62, 52), with: .color(p.quiet.opacity(0.55)))
                context.fill(Self.moon("M239 40a30 30 0 1 1-25.6 45.5A24 24 0 0 0 239 40Z"), with: .color(p.accent))
                context.fill(circle(66, 284, 142), with: .color(p.raised.opacity(0.9)))
                context.fill(circle(256, 266, 120), with: .color(p.border))
            case .planned:
                stars(context, [(24, 16, 1.3, 0.6), (62, 34, 1, 0.45), (238, 14, 1.2, 0.55), (276, 40, 1, 0.4)])
                context.fill(Self.moon("M158 8a26 26 0 1 0 22 39.5A21 21 0 0 1 158 8Z"), with: .color(p.accent))
                var horizon = Path(); horizon.move(to: CGPoint(x: 0, y: 60)); horizon.addLine(to: CGPoint(x: 300, y: 60))
                context.stroke(horizon, with: .color(p.border), lineWidth: 1.5)
            case .rest:
                context.fill(circle(100, 48, 44), with: .color(p.quiet.opacity(0.45)))
                context.fill(Self.moon("M116 22a26 26 0 1 0 22 39.5A21 21 0 0 1 116 22Z"), with: .color(p.accent))
                stars(context, [(44, 24, 1.3, 0.55), (164, 72, 1.1, 0.4)])
            }
        }
        .modifier(SceneFrame(scene: scene, viewBox: viewBox))
        // DESIGN.md §2: illustration drops to 60% in the vigil state.
        .opacity(p.vigil ? 0.6 : 1)
        .accessibilityHidden(true)
    }
    // As sized in the prototype: the welcome scene spans the width, the
    // planned strip is 46pt tall with its drawing centred, REST is 200pt wide.
    private struct SceneFrame: ViewModifier {
        let scene: Scene
        let viewBox: CGSize
        func body(content: Content) -> some View {
            switch scene {
            case .welcome: content.aspectRatio(viewBox.width / viewBox.height, contentMode: .fit).frame(maxWidth: .infinity)
            case .planned: content.frame(height: 46).frame(maxWidth: .infinity)
            case .rest: content.aspectRatio(viewBox.width / viewBox.height, contentMode: .fit).frame(maxWidth: viewBox.width).frame(maxWidth: .infinity)
            }
        }
    }
    private func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
    }
    private func stars(_ context: GraphicsContext, _ points: [(CGFloat, CGFloat, CGFloat, Double)]) {
        for (x, y, r, opacity) in points { context.fill(circle(x, y, r), with: .color(p.secondary.opacity(opacity))) }
    }
    // The crescents are the prototype's SVG path data, read by the same parser
    // as the icons, so they cannot drift from the design file.
    private static func moon(_ d: String) -> Path { Path(IconDrawing.path(d)) }
}
struct RoutineEditor: View {
    @Binding var routine: Routine
    var body: some View {
        VStack(spacing: 24) {
            slider("Sleep time", value: $routine.sleepHours, range: 5...10, step: 0.5, display: Copy.duration(hours: routine.sleepHours))
            slider("Wind-down", value: $routine.windDown, range: 5...90, step: 5, display: Copy.minutes(Int(routine.windDown)))
            slider("Getting ready", value: $routine.preparation, range: 0...120, step: 5, display: Copy.minutes(Int(routine.preparation)))
            slider("Travel time", value: $routine.travel, range: 0...120, step: 5, display: Copy.minutes(Int(routine.travel)))
        }
    }
    func slider(_ title: LocalizedStringResource, value: Binding<Double>, range: ClosedRange<Double>, step: Double, display: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text(title); Spacer(); Text(display).fontWeight(.medium).monospacedDigit() }
            Slider(value: value, in: range, step: step).accessibilityLabel(Text(title)).accessibilityValue(display)
        }
    }
}
struct PlanTimeline: View {
    var plan: NightPlan
    // Off where the deadline is already shown large above the timeline.
    var showsDeadline = true
    @Environment(\.palette) var p
    var body: some View {
        // Leading, not centred: without the Spacer of the regular layout each
        // row would be centred by its own width and indent differently.
        VStack(alignment: .leading, spacing: 22) {
            if showsDeadline { row(.moon, "REST deadline", String(localized: "\(Int(plan.routine.windDown)) min to wind down"), plan.deadline) }
            row(.bed, "Intended bedtime", String(localized: "\(Copy.duration(hours: plan.routine.sleepHours)) for sleep"), plan.bedtime)
            row(.sunrise, "Wake up", String(localized: "\(Int(plan.routine.preparation)) min to get ready"), plan.wake)
            row(.leave, "Leave", String(localized: "\(Int(plan.routine.travel)) min to travel"), plan.leave)
            row(.flag, "First commitment", "\(Copy.weekday(Calendar.current.component(.weekday, from: plan.commitment))) · \(plan.sourceName)", plan.commitment)
        }
    }
    @Environment(\.dynamicTypeSize) private var size
    func row(_ icon: IconName, _ title: LocalizedStringResource, _ detail: String, _ date: Date) -> some View {
        HStack(alignment: .top, spacing: 14) {
            // Decorative; at accessibility sizes the glyph outgrew its column
            // and ran into the title, so the text takes the full width instead.
            if !size.isAccessibilitySize {
                Icon(icon).foregroundStyle(p.secondary).frame(width: 22).padding(.top, 1)
            }
            if size.isAccessibilitySize {
                // The time moves under its title instead of crushing it.
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                    Text(date, style: .time).font(.body.weight(.medium)).monospacedDigit()
                    Text(detail).font(.caption).foregroundStyle(p.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 4) { Text(title); Text(detail).font(.caption).foregroundStyle(p.secondary) }
                Spacer(minLength: 8)
                Text(date, style: .time).font(.body.weight(.medium)).monospacedDigit()
            }
        }.accessibilityElement(children: .combine)
    }
}

// SF Symbols have different widths; a fixed icon column keeps a stack of
// labels starting their text on one edge.
struct AlignedLabelStyle: LabelStyle {
    // The welcome rows tint their icons with the accent, as in the prototype.
    var iconColor: Color? = nil
    @ScaledMetric(relativeTo: .body) private var iconWidth = 26.0
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            configuration.icon.frame(width: iconWidth)
                .foregroundStyle(iconColor.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.foreground))
            configuration.title
        }
    }
}
// Selected option cards (feedback tone) get an accent outline, not only a checkmark.
struct SelectedOutline: ViewModifier {
    let selected: Bool
    @Environment(\.palette) var p
    func body(content: Content) -> some View {
        content.overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(p.accent, lineWidth: selected ? 1 : 0))
    }
}

struct DeadlineText: View {
    let date: Date
    @Environment(\.palette) private var p
    @ScaledMetric(relativeTo: .largeTitle) private var size = 48.0
    // DESIGN.md §4: display numerals tighten to -0.03em.
    var body: some View { Text(date, style: .time).font(.system(size: size, weight: .regular, design: p.display)).kerning(-size * 0.03).minimumScaleFactor(0.7) }
}

// DESIGN.md §7: the one deliberately long motion in the app. Rings breathe on
// a 4 s in / 6 s out rhythm while a ring fills over the pause; with Reduce
// Motion on, nothing scales and only the countdown advances.
struct BreathingTimer: View {
    let remaining: Int
    let total: Int
    @Environment(\.palette) private var p
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var number = 56.0
    private var progress: CGFloat { total > 0 ? CGFloat(total - remaining) / CGFloat(total) : 1 }
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                if reduceMotion { rings(inhale: false) } else {
                    PhaseAnimator([false, true]) { inhale in rings(inhale: inhale) } animation: { inhale in
                        .easeInOut(duration: inhale ? 4 : 6)
                    }
                }
                Circle().stroke(p.border, lineWidth: 3)
                Circle().trim(from: 0, to: progress)
                    .stroke(p.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(reduceMotion ? nil : .linear(duration: 1), value: remaining)
                // The ring is a fixed-size graphic, so the type inside it is capped;
                // the accessibility label and the text around it still scale fully.
                VStack(spacing: 2) {
                    Text(verbatim: "\(remaining)").font(.system(size: min(number, 72), weight: .light, design: p.display)).monospacedDigit()
                        .lineLimit(1).minimumScaleFactor(0.5)
                    Text("seconds").font(.caption).foregroundStyle(p.secondary).dynamicTypeSize(...DynamicTypeSize.xxLarge)
                }.frame(width: 120)
            }
            .frame(width: 236, height: 236)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(remaining > 0 ? "\(remaining) seconds remaining" : "Pause complete")
            // One steady line: swapping in/out prompts on the breathing phase
            // cross-faded two strings over seconds and read as garbled text.
            if remaining > 0 { cue("Breathe in gently. Let it go slowly.") }
        }.frame(maxWidth: .infinity)
    }
    private func cue(_ text: LocalizedStringResource) -> some View {
        Text(text).foregroundStyle(p.secondary).multilineTextAlignment(.center).accessibilityHidden(true)
    }
    private func rings(inhale: Bool) -> some View {
        ZStack {
            Circle().stroke(p.accent.opacity(0.25), lineWidth: 1)
            Circle().stroke(p.accent.opacity(0.35), lineWidth: 1).padding(22)
            Circle().stroke(p.accent.opacity(0.5), lineWidth: 1).padding(44)
            Circle().fill(p.accent.opacity(0.14)).padding(66)
        }.scaleEffect(inhale ? 1.045 : 0.9)
    }
}
// The three feedback tones as the prototype draws them (frame 04): a leading
// tick, the tone's name, and its sample line under it; Supportive is marked
// as the default. Onboarding and Settings share it.
struct ToneOptions: View {
    @Binding var tone: FeedbackTone
    var onChange: () -> Void = {}
    @Environment(\.palette) private var p
    var body: some View {
        VStack(spacing: 12) {
            ForEach(FeedbackTone.allCases) { option in
                let selected = tone == option
                Button { tone = option; onChange() } label: {
                    OptionCard(selected: selected) {
                        HStack(alignment: .top, spacing: 12) {
                            SelectionTick(selected: selected)
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(option.title).font(.headline)
                                    Spacer(minLength: 8)
                                    if option == .supportive { Text("Default").font(.caption).foregroundStyle(p.secondary) }
                                }
                                Text(option.message).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}
