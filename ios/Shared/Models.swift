import Foundation

// All user-visible copy goes through the String Catalogs (English source,
// Simplified Chinese translation). Dates follow the same language the app is
// running in, so a sentence never mixes an English weekday into Chinese text
// or the other way round.
enum Copy {
    // The localization iOS picked for this bundle ("en" or "zh-Hans"), with
    // the user's own region conventions — 24-hour time, first weekday — kept.
    // Extensions resolve it against their own bundle, which carries the same
    // catalog, so the Shield and the widget always match the app.
    static let locale: Locale = {
        var components = Locale.Components(locale: .autoupdatingCurrent)
        var language = Locale.Language.Components(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        // The region sits inside the language components; dropping it would
        // turn a 24-hour zh_CN device into 12-hour formatting.
        language.region = components.languageComponents.region ?? Locale.autoupdatingCurrent.region
        components.languageComponents = language
        return Locale(components: components)
    }()
    // The app's current language, named in that language ("English", "中文（简体）").
    static var languageName: String {
        let id = Bundle.main.preferredLocalizations.first ?? "en"
        let own = Locale(identifier: id)
        return own.localizedString(forIdentifier: id).map { $0.prefix(1).uppercased(with: own) + $0.dropFirst() } ?? id
    }
    static func time(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: locale))
    }
    static func day(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(locale: locale).month(.abbreviated).day())
    }
    static let weekdays: [String] = {
        let formatter = DateFormatter()
        formatter.locale = locale
        return formatter.weekdaySymbols
    }()
    static func weekday(_ index: Int) -> String {
        weekdays.indices.contains(index - 1) ? weekdays[index - 1] : ""
    }
    // Counted phrases. English needs a singular; Chinese has one form, so the
    // catalog maps both keys to the same pattern.
    static func accessRequests(_ count: Int) -> String {
        count == 1 ? String(localized: "1 access request") : String(localized: "\(count) access requests")
    }
    static func nights(_ count: Int) -> String {
        count == 1 ? String(localized: "1 night") : String(localized: "\(count) nights")
    }
    static func appsSelected(_ count: Int) -> String {
        count == 1 ? String(localized: "1 individual app selected") : String(localized: "\(count) individual apps selected")
    }
    static func weekdaysSaved(_ count: Int) -> String {
        count == 1 ? String(localized: "1 weekday saved") : String(localized: "\(count) weekdays saved")
    }
    static func minutes(_ count: Int) -> String { String(localized: "\(count) min") }
    // One sleep-duration format everywhere: sliders, timeline and summaries
    // previously mixed "7.5 hours" with "7h 30m".
    static func duration(hours: Double) -> String {
        let minutes = Int((hours * 60).rounded())
        let h = minutes / 60, m = minutes % 60
        return m == 0 ? String(localized: "\(h)h") : String(localized: "\(h)h \(m)m")
    }
}
// The App Group shared by the app and its extensions; it must match every
// target's entitlements.
enum AppGroup {
    static let id = "group.com.somnia.rest"
    static var defaults: UserDefaults? { UserDefaults(suiteName: id) }
}
// A colour set as sRGB hex, so the same values drive SwiftUI, the Shield
// (UIKit) and the icon renderer.
struct ThemeColors: Equatable {
    let background, surface, border, text, secondary, accent, onAccent, glow: UInt32
    // --accent-quiet (the sky disc behind the moon) and --surface-raised (the
    // far hill) of the illustrations.
    let quiet, raised: UInt32
}
// The four looks of design/tokens.css. Each is one colour family by day and
// by night. Night is always dark: the vigil state is forced dark whatever the
// theme (DESIGN.md §2). The app icon, the widget and the Shield follow it.
enum AppTheme: String, Codable, CaseIterable, Identifiable {
    case dusk, moonlit, lavender, paper
    var id: String { rawValue }
    var name: LocalizedStringResource {
        switch self {
        case .dusk: "Warm Dusk"
        case .moonlit: "Moonlit Ink"
        case .lavender: "Lavender Hush"
        case .paper: "Paper Moon"
        }
    }
    var summary: LocalizedStringResource {
        switch self {
        case .dusk: "Terracotta and amber. A warm light for winding down."
        case .moonlit: "Night-sky indigo. The quietest of the four."
        case .lavender: "Misty lavender. Soft and forgiving."
        case .paper: "Warm paper by day, graphite by night."
        }
    }
    // Alternate icon set in the asset catalog; nil is the primary icon.
    var iconName: String? { self == .dusk ? nil : "AppIcon-\(rawValue.capitalized)" }
    // Lavender carries its softness in colour, not letterforms (DESIGN.md §4).
    var serifDisplay: Bool { self != .lavender }
    // Night sets are design/tokens.css verbatim, except Paper Moon's: tokens.css
    // has paper as light-only, so its graphite night is derived here. Day sets
    // of the three dark directions are companions in the same hue. ModelTests
    // checks every text colour against WCAG AA on background and surface.
    var night: ThemeColors {
        switch self {
        case .dusk: .init(background: 0x1A1512, surface: 0x262019, border: 0x3E332A, text: 0xF5EDE3, secondary: 0xB0A091, accent: 0xE5A063, onAccent: 0x1A1512, glow: 0x2E2018, quiet: 0x3A2A1D, raised: 0x332A21)
        case .moonlit: .init(background: 0x0E1320, surface: 0x19202F, border: 0x2C3549, text: 0xEEF1F8, secondary: 0x99A3BA, accent: 0x8FA9DB, onAccent: 0x0E1320, glow: 0x1E2942, quiet: 0x2A3550, raised: 0x232B3D)
        case .lavender: .init(background: 0x15131E, surface: 0x211D2E, border: 0x38314D, text: 0xEFECF7, secondary: 0xA099B8, accent: 0xB9A8E0, onAccent: 0x15131E, glow: 0x272038, quiet: 0x2F2842, raised: 0x2C2740)
        case .paper: .init(background: 0x1B1A18, surface: 0x262522, border: 0x3A3834, text: 0xF2EFE8, secondary: 0xACA69C, accent: 0xD8C6A2, onAccent: 0x1B1A18, glow: 0x2A2824, quiet: 0x37342D, raised: 0x33312D)
        }
    }
    var day: ThemeColors {
        switch self {
        case .dusk: .init(background: 0xFBF3EB, surface: 0xFFFFFF, border: 0xEBDACA, text: 0x2D221A, secondary: 0x6D5B4D, accent: 0xA0522D, onAccent: 0xFFFFFF, glow: 0xFFF8F1, quiet: 0xF0E0D4, raised: 0xF4EADE)
        case .moonlit: .init(background: 0xF4F6FA, surface: 0xFFFFFF, border: 0xDDE2EC, text: 0x1A2132, secondary: 0x596275, accent: 0x3B5694, onAccent: 0xFFFFFF, glow: 0xFBFCFE, quiet: 0xDEE3EE, raised: 0xEAEEF5)
        case .lavender: .init(background: 0xF7F5FB, surface: 0xFFFFFF, border: 0xE4DFEE, text: 0x24202E, secondary: 0x645E76, accent: 0x6650A4, onAccent: 0xFFFFFF, glow: 0xFDFBFF, quiet: 0xE6E1F1, raised: 0xEFECF5)
        case .paper: .init(background: 0xFAF7F1, surface: 0xFFFFFF, border: 0xE2DACB, text: 0x2A2825, secondary: 0x6B665E, accent: 0x8A5A2B, onAccent: 0xFFFFFF, glow: 0xFFFCF6, quiet: 0xF0E4D2, raised: 0xF3EEE4)
        }
    }
    // Icons sit on the night set; Paper Moon's identity is the paper itself.
    var iconColors: ThemeColors { self == .paper ? day : night }
}
// What the widget shows, written by the app into the App Group. Times only:
// never event titles, app choices or access reasons.
struct WidgetSnapshot: Codable, Equatable {
    var theme: AppTheme = .dusk
    var deadline: Date?
    var bedtime: Date?
    var wake: Date?
    // Set while REST Mode runs: the wake-up it protects until.
    var restUntil: Date?
    enum State: Equatable {
        case unplanned
        case planned(deadline: Date, wake: Date)
        case windDown(deadline: Date, wake: Date)
        case resting(until: Date)
    }
    func state(at now: Date) -> State {
        if let restUntil, now < restUntil { return .resting(until: restUntil) }
        if let deadline, let wake, now < wake {
            return now < deadline ? .planned(deadline: deadline, wake: wake) : .windDown(deadline: deadline, wake: wake)
        }
        return .unplanned
    }
    // Moments the state changes; the widget timeline gets an entry at each,
    // so it moves on at the deadline and in the morning without the app.
    func changes(after now: Date) -> [Date] {
        Set([deadline, wake, restUntil].compactMap { $0 }.filter { $0 > now }).sorted()
    }
    static let key = "widget"
    static func load(from defaults: UserDefaults? = AppGroup.defaults) -> WidgetSnapshot? {
        guard let data = defaults?.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }
    func save(to defaults: UserDefaults? = AppGroup.defaults) {
        defaults?.set(try? JSONEncoder().encode(self), forKey: Self.key)
    }
}
struct Routine: Codable, Equatable {
    var sleepHours = 8.0
    var windDown = 20.0
    var preparation = 40.0
    var travel = 20.0
}
enum FeedbackTone: String, Codable, CaseIterable, Identifiable {
    // Raw values are what is saved; `title` is what is shown.
    case supportive = "Supportive", direct = "Direct", analytical = "Analytical"
    var id: String { rawValue }
    var title: LocalizedStringResource {
        switch self {
        case .supportive: "Supportive"
        case .direct: "Direct"
        case .analytical: "Analytical"
        }
    }
    var message: LocalizedStringResource {
        switch self {
        case .supportive: "A little space for yourself. Tomorrow can wait until morning."
        case .direct: "Your plan is set. Put the scrolling aside for tonight."
        case .analytical: "A consistent stopping point makes tomorrow’s routine easier to follow."
        }
    }
    // Shown when temporary access has been requested several nights running.
    // A light note, never a penalty: the request flow stays exactly the same.
    func accessStreakMessage(nights: Int) -> LocalizedStringResource {
        switch self {
        case .supportive: "You’ve reached for an app \(nights) nights in a row. That’s worth noticing, not a reason to be hard on yourself."
        case .direct: "\(nights) nights in a row with temporary access. If the deadline keeps feeling early, adjust your routine instead."
        case .analytical: "Temporary access has been requested on \(nights) consecutive nights. Progress shows which weekdays it clusters on."
        }
    }
}
struct NightPlan: Codable, Identifiable {
    var id = UUID()
    var commitment: Date
    var routine: Routine
    // Saved as "Quick Set" or "Calendar"; `sourceName` is what is shown.
    var source = "Quick Set"
    var sourceName: String { source == "Calendar" ? String(localized: "Calendar") : String(localized: "Quick Set") }
    var leave: Date { commitment.addingTimeInterval(-routine.travel * 60) }
    var wake: Date { leave.addingTimeInterval(-routine.preparation * 60) }
    var bedtime: Date { wake.addingTimeInterval(-routine.sleepHours * 3600) }
    var deadline: Date { bedtime.addingTimeInterval(-routine.windDown * 60) }
}
// A night is planned by its next morning. Before the rollover hour, someone
// still awake (the persona's days can end at 2am) is planning the morning
// that is already today, not the day after.
enum Planning {
    static let rolloverHour = 5
    static func commitmentDay(now: Date = Date(), calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: now)
        return calendar.component(.hour, from: now) < rolloverHour ? today : calendar.date(byAdding: .day, value: 1, to: today)!
    }
    static func latestCommitment(now: Date = Date(), calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: 1, to: commitmentDay(now: now, calendar: calendar))!
    }
    // The evening a session belongs to. A session begun at 1am is still
    // Sunday night, not a Monday record.
    static func night(of date: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: calendar.date(byAdding: .hour, value: -rolloverHour, to: date)!)
    }
}
// DeviceActivity does not promise second-exact delivery of an interval's end.
// A callback that lands just before the scheduled second must still count as
// the end, or the extension skips re-shielding (apps stay open until the main
// app next runs) or drops the morning completion marker.
enum Schedule {
    static let callbackTolerance: TimeInterval = 60
    static func hasReached(_ date: Date, now: Date = Date()) -> Bool {
        date.timeIntervalSince(now) <= callbackTolerance
    }
}
extension NightPlan {
    // One night at a time: a plan for a later day would keep apps shielded
    // from Begin until that later wake-up.
    func isPlannable(now: Date = Date(), calendar: Calendar = .current) -> Bool {
        wake > now && commitment < Planning.latestCommitment(now: now, calendar: calendar)
    }
}
// The preset reasons for temporary access. The English raw value is what is
// saved, so records keep their meaning if the app's language changes.
enum AccessReason: String, CaseIterable, Identifiable {
    case message = "An important message", task = "A quick task", scroll = "Just want to scroll", other = "Something else"
    var id: String { rawValue }
    var title: LocalizedStringResource {
        switch self {
        case .message: "An important message"
        case .task: "A quick task"
        case .scroll: "Just want to scroll"
        case .other: "Something else"
        }
    }
}
struct AccessRecord: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var until: Date
    // A preset reason's raw value, or the user's own note.
    var reason: String
    var displayReason: String {
        if reason.isEmpty { return String(localized: "Temporary access") }
        return AccessReason(rawValue: reason).map { String(localized: $0.title) } ?? reason
    }
}
struct RestSession: Codable, Identifiable {
    var id = UUID()
    var plan: NightPlan
    var startedAt: Date
    var endedAt: Date?
    var reachedMorning = false
    var access: [AccessRecord] = []
    var accessMinutes: Int {
        Int(access.reduce(0) { total, item in
            total + max(0, min(item.until, endedAt ?? Date(), plan.wake).timeIntervalSince(item.date))
        } / 60)
    }
}
struct AppData: Codable {
    var onboardingComplete = false
    var routine = Routine()
    var tone = FeedbackTone.supportive
    var plan: NightPlan?
    var sessions: [RestSession] = []
    var rememberedTimes: [String: Int] = [:]
    var reminders = false
    // Optional so data saved before calendar choice existed still decodes.
    var calendarID: String?
    // Optional for the same reason; read and written through `theme`.
    var appTheme: AppTheme?
    var theme: AppTheme {
        get { appTheme ?? .dusk }
        set { appTheme = newValue }
    }
    // The evening tonight's session belongs to (or the current one).
    var tonight: Date { sessions.first { $0.endedAt == nil }.map { Planning.night(of: $0.startedAt) } ?? Planning.night(of: Date()) }
    // Consecutive evenings before `tonight` that each had temporary access,
    // counted one calendar night at a time: a skipped night breaks the run,
    // and several sessions in one evening count once.
    func accessStreak(before tonight: Date, calendar: Calendar = .current) -> Int {
        var hadAccess: [Date: Bool] = [:]
        for session in sessions where session.endedAt != nil {
            let night = Planning.night(of: session.startedAt, calendar: calendar)
            hadAccess[night] = (hadAccess[night] ?? false) || !session.access.isEmpty
        }
        var count = 0
        var night = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: tonight))!
        while hadAccess[night] == true {
            count += 1
            night = calendar.date(byAdding: .day, value: -1, to: night)!
        }
        return count
    }
    var accessStreak: Int { accessStreak(before: tonight) }
    // Requests across every session of this evening, so ending and restarting
    // REST Mode does not reset the same-night note.
    var accessRequestsTonight: Int {
        sessions.filter { Planning.night(of: $0.startedAt) == tonight }.reduce(0) { $0 + $1.access.count }
    }
}
