import SwiftUI
import WidgetKit

struct TonightEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}
extension WidgetSnapshot {
    // The widget gallery shows a sample night in the user's theme, not an empty state.
    static func sample(theme: AppTheme) -> WidgetSnapshot {
        let calendar = Calendar.current
        let deadline = calendar.nextDate(after: Date(), matching: DateComponents(hour: 23, minute: 10), matchingPolicy: .nextTime)!
        return .init(theme: theme, deadline: deadline, bedtime: deadline.addingTimeInterval(20 * 60), wake: deadline.addingTimeInterval(8 * 3600 + 20 * 60))
    }
}
struct TonightProvider: TimelineProvider {
    func placeholder(in context: Context) -> TonightEntry { .init(date: .now, snapshot: .sample(theme: .dusk)) }
    func getSnapshot(in context: Context, completion: @escaping (TonightEntry) -> Void) {
        let saved = WidgetSnapshot.load()
        completion(.init(date: .now, snapshot: context.isPreview ? .sample(theme: saved?.theme ?? .dusk) : (saved ?? .init())))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<TonightEntry>) -> Void) {
        let snapshot = WidgetSnapshot.load() ?? .init()
        let now = Date()
        let entries = ([now] + snapshot.changes(after: now)).map { TonightEntry(date: $0, snapshot: snapshot) }
        // The app reloads this whenever the plan or theme changes; the policy
        // only matters if the app is not opened for a while.
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(6 * 3600))))
    }
}
@main struct RestWidgetBundle: WidgetBundle {
    var body: some Widget { TonightWidget() }
}
struct TonightWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Tonight", provider: TonightProvider()) { entry in
            TonightWidgetView(entry: entry)
        }
        .configurationDisplayName("Tonight")
        .description("Your REST deadline and wake-up, in your theme.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}

struct TonightWidgetView: View {
    let entry: TonightEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    private var state: WidgetSnapshot.State { entry.snapshot.state(at: entry.date) }
    private var resting: Bool { if case .resting = state { true } else { false } }
    // Night colours whenever the system is dark, and always during REST Mode,
    // matching the app's forced-dark vigil state.
    private var palette: Palette { Palette(theme: entry.snapshot.theme, dark: resting || scheme == .dark, vigil: resting) }
    var body: some View {
        Group {
            switch family {
            case .accessoryInline: inline
            case .accessoryRectangular: rectangular
            case .systemMedium: medium
            default: small
            }
        }
        .environment(\.palette, palette)
        .environment(\.locale, Copy.locale)
        .containerBackground(for: .widget) {
            if family == .systemSmall || family == .systemMedium {
                ZStack {
                    palette.background
                    RadialGradient(colors: [palette.glow, palette.background], center: .top, startRadius: 0, endRadius: 220)
                }
            } else { Color.clear }
        }
        .widgetURL(URL(string: state == .unplanned ? "somniarest://plan" : "somniarest://tonight"))
    }

    // MARK: Home screen
    private var eyebrow: LocalizedStringResource {
        switch state {
        case .unplanned: "TONIGHT"
        case .planned: "REST DEADLINE"
        case .windDown: "WIND DOWN"
        case .resting: "REST MODE"
        }
    }
    @ViewBuilder private var headline: some View {
        switch state {
        case .planned(let deadline, _):
            Text(deadline, style: .time).font(.system(size: 36, weight: .regular, design: palette.display))
                .monospacedDigit().minimumScaleFactor(0.6).lineLimit(1)
        case .windDown: title("Time to rest.")
        case .resting: title("The day can wait.")
        case .unplanned: title("Plan tonight.")
        }
    }
    private var footer: LocalizedStringResource {
        switch state {
        case .planned(_, let wake): "Wake-up \(Copy.time(wake))"
        case .windDown: "Open Somnia to begin."
        case .resting(let until): "Protected until \(Copy.time(until))"
        case .unplanned: "One time to start with."
        }
    }
    private func title(_ text: LocalizedStringResource) -> some View {
        Text(text).font(.system(.title3, design: palette.display)).lineLimit(3).minimumScaleFactor(0.8)
    }
    private var small: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text(eyebrow).font(.caption2.weight(.semibold)).eyebrowCaps(1.2).foregroundStyle(palette.secondary)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Crescent().fill(palette.accent).frame(width: 16, height: 16).rotationEffect(.degrees(-15))
                    .widgetAccentable().accessibilityHidden(true)
            }
            Spacer(minLength: 6)
            headline.foregroundStyle(palette.text).widgetAccentable()
            Spacer(minLength: 6)
            Text(footer).font(.caption).foregroundStyle(palette.secondary).lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
    private var medium: some View {
        HStack(spacing: 18) {
            small
            VStack(alignment: .leading, spacing: 10) {
                switch state {
                case .unplanned:
                    Text("What does tomorrow have in store? Set one time, and Somnia works the evening backwards.")
                        .font(.footnote).foregroundStyle(palette.secondary)
                default:
                    if let deadline = entry.snapshot.deadline { row("REST deadline", deadline) }
                    if let bedtime = entry.snapshot.bedtime { row("Bedtime", bedtime) }
                    if let wake = entry.snapshot.wake { row("Wake-up", wake) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private func row(_ label: LocalizedStringResource, _ date: Date) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).font(.caption).foregroundStyle(palette.secondary)
            Spacer(minLength: 6)
            Text(date, style: .time).font(.subheadline.weight(.medium)).monospacedDigit().foregroundStyle(palette.text)
        }
    }

    // MARK: Lock Screen (system-tinted; the theme does not apply there)
    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            switch state {
            case .planned(let deadline, let wake):
                Text("REST \(Copy.time(deadline))").font(.headline).widgetAccentable()
                Text("Wake-up \(Copy.time(wake))").font(.caption)
            case .windDown(_, let wake):
                Text("Time to rest").font(.headline).widgetAccentable()
                Text("Wake-up \(Copy.time(wake))").font(.caption)
            case .resting(let until):
                Text("REST Mode").font(.headline).widgetAccentable()
                Text("Until \(Copy.time(until))").font(.caption)
            case .unplanned:
                Text("Plan tonight").font(.headline).widgetAccentable()
                Text("Somnia REST").font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private var inline: some View {
        switch state {
        case .planned(let deadline, let wake): Text("REST \(Copy.time(deadline)) · wake \(Copy.time(wake))")
        case .windDown(_, let wake): Text("Time to rest · wake \(Copy.time(wake))")
        case .resting(let until): Text("REST Mode until \(Copy.time(until))")
        case .unplanned: Text("Plan tonight")
        }
    }
}
