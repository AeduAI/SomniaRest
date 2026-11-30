import SwiftUI
import Charts

struct ProgressScreen: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.palette) var p
    @State private var fourWeeks = false
    var start: Date {
        let calendar = Calendar.current
        let week = calendar.dateInterval(of: .weekOfYear, for: Date())!.start
        return fourWeeks ? calendar.date(byAdding: .day, value: -21, to: week)! : week
    }
    // Sessions are filed under the evening they belong to (a 1am start is the night before).
    var sessions: [RestSession] { store.data.sessions.filter { Planning.night(of: $0.startedAt) >= start && $0.endedAt != nil } }
    var nights: Int { Set(sessions.map { Planning.night(of: $0.startedAt) }).count }
    var completed: Int { sessions.filter(\.reachedMorning).count }
    var rate: String { sessions.isEmpty ? "—" : "\(Int((Double(sessions.filter { $0.reachedMorning && $0.access.isEmpty }.count) / Double(sessions.count) * 100).rounded()))%" }
    // The axis always spans the whole period, so bar widths stay stable as the
    // week fills in and the last axis label has room; only past days get marks.
    var end: Date { Calendar.current.date(byAdding: .day, value: fourWeeks ? 28 : 7, to: start)! }
    var days: [Date] {
        let today = Calendar.current.startOfDay(for: Date())
        return (0..<(fourWeeks ? 28 : 7)).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }.filter { $0 <= today }
    }
    var body: some View {
        Page {
            Heading(eyebrow: "Your progress", title: "Small steps.\nQuiet progress.")
            Picker("Period", selection: $fourWeeks) { Text("This week").tag(false); Text("Last 4 weeks").tag(true) }.pickerStyle(.segmented)
            Card {
                metric("Reached morning", value: "\(completed)")
                metric("No-override finish rate", value: rate)
                metric("Temporary-access minutes", value: "\(sessions.reduce(0) { $0 + $1.accessMinutes })")
            }
            Card {
                Text("YOUR NIGHTS").font(.caption).eyebrowCaps(2)
                Chart(days, id: \.self) { day in
                    let records = sessions.filter { Calendar.current.isDate(Planning.night(of: $0.startedAt), inSameDayAs: day) }
                    let access = records.contains { !$0.access.isEmpty }
                    // Reached morning is the headline metric, so it sets bar height.
                    let height = records.contains(where: \.reachedMorning) ? 1.0 : 0.5
                    if records.isEmpty {
                        PointMark(x: .value("Night", day, unit: .day), y: .value("Recorded", 0)).symbol(.square).foregroundStyle(p.secondary.opacity(0.3))
                    } else {
                        BarMark(x: .value("Night", day, unit: .day), y: .value("Recorded", height)).cornerRadius(5).foregroundStyle(p.accent.opacity(access ? 0.4 : 1))
                            .accessibilityLabel(barLabel(day: day, reached: height == 1, access: access))
                        PointMark(x: .value("Night", day, unit: .day), y: .value("Recorded", height + 0.1)).symbol(access ? .diamond : .circle).foregroundStyle(p.secondary)
                    }
                }.chartXScale(domain: start...end).chartYScale(domain: 0...1.3).chartYAxis(.hidden).frame(height: 130)
                    // Labels centred in their day so the last one never runs off the edge.
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: fourWeeks ? 7 : 1)) { _ in
                            AxisGridLine()
                            // Charts ignores the environment locale; pass it to the format itself.
                            AxisValueLabel(format: (fourWeeks ? Date.FormatStyle.dateTime.month(.abbreviated).day() : .dateTime.weekday(.abbreviated)).locale(Copy.locale), centered: true)
                        }
                    }
                    // Seven axis labels cannot grow with the text size without
                    // overlapping; each bar's accessibility label carries the full date.
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                Text("Tall bar: reached morning · Short bar: ended early or not confirmed · Diamond: temporary access · Square: no session").font(.caption)
            }
            // The prototype's feedback card (frame 12): the tone named beside a
            // sparkle, on the quiet fill.
            VStack(alignment: .leading, spacing: 12) {
                Label { Text(store.data.tone.title).foregroundStyle(p.secondary) } icon: { Icon(.sparkle, size: 18).foregroundStyle(p.accent) }
                    .font(.footnote)
                feedbackText
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(p.quiet, in: RoundedRectangle(cornerRadius: 22))
            Heading(eyebrow: "Session history", title: sessions.isEmpty ? "Your first night is ahead." : "A look back.")
            ForEach(sessions) { session in
                Card {
                    DisclosureGroup {
                        // Details sit below the summary in weight: footnote, secondary.
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Started \(Copy.time(session.startedAt)) · planned wake-up \(Copy.time(session.plan.wake))")
                            ForEach(session.access) { record in Text(verbatim: "\(record.displayReason) · \(Copy.time(record.date))") }
                        }.font(.footnote).foregroundStyle(p.secondary).padding(.top, 10)
                        .frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
                    } label: {
                        HStack(spacing: 14) {
                            badge(session)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(Planning.night(of: session.startedAt), format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                                Text(verbatim: "\(status(session)) · \(Copy.accessRequests(session.access.count))").font(.footnote)
                            }.frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
                        }
                    }
                }
            }
            Text("These numbers describe your REST sessions. They do not measure sleep duration or quality. Temporary-access minutes are time made available, not measured app usage.").font(.footnote).foregroundStyle(p.secondary)
        }.untitledBar("Progress")
    }
    // The prototype's history badges: a check on the accent tile for a night
    // finished without temporary access, a timer when access was used. A night
    // ended early gets the neutral moon, never a mark of failure (DESIGN.md §6).
    func badge(_ session: RestSession) -> some View {
        if !session.access.isEmpty { return IconBox(icon: .timer, on: false) }
        return session.reachedMorning ? IconBox(icon: .check) : IconBox(icon: .moon, on: false)
    }
    func barLabel(day: Date, reached: Bool, access: Bool) -> String {
        let night = reached ? String(localized: "reached morning") : String(localized: "ended early or not confirmed")
        let use = access ? String(localized: "temporary access") : String(localized: "no temporary access")
        return String(localized: "\(Copy.day(day)), \(night), \(use)")
    }
    func metric(_ title: LocalizedStringResource, value: String) -> some View { ValueRow { Text(title) } value: { Text(value).font(.system(.title, design: p.display)) }.accessibilityElement(children: .combine) }
    // An early end the user or the system recorded, versus a morning the
    // extension did not confirm; the old label merged the two.
    func status(_ session: RestSession) -> String {
        if session.reachedMorning { return String(localized: "Reached morning") }
        if let ended = session.endedAt, ended < session.plan.wake.addingTimeInterval(-Schedule.callbackTolerance) { return String(localized: "Ended at \(Copy.time(ended))") }
        return String(localized: "Morning not confirmed")
    }
    // DESIGN.md §8: tone changes layout weight too — Supportive centred and
    // airy, Direct leads with bold numbers, Analytical stays dense and left.
    @ViewBuilder var feedbackText: some View {
        let supportive = store.data.tone == .supportive && !sessions.isEmpty
        Text((try? AttributedString(markdown: feedback)) ?? AttributedString(feedback))
            .lineSpacing(supportive ? 9 : 5)
            .multilineTextAlignment(supportive ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: supportive ? .center : .leading)
    }
    var feedback: String {
        guard !sessions.isEmpty else { return String(localized: "Your own pattern will take shape here after your first REST session.") }
        switch store.data.tone {
        case .supportive: return String(localized: "You made room for rest on \(Copy.nights(nights)). Each evening is another chance to find what works for you.")
        case .direct:
            return sessions.count == 1
                ? String(localized: "**\(completed) of 1** session reached morning. Set tomorrow’s time before your evening gets busy.")
                : String(localized: "**\(completed) of \(sessions.count)** sessions reached morning. Set tomorrow’s time before your evening gets busy.")
        case .analytical:
            let grouped = Dictionary(grouping: sessions.filter { !$0.access.isEmpty }, by: { Calendar.current.component(.weekday, from: Planning.night(of: $0.startedAt)) })
            guard let top = grouped.values.map(\.count).max() else { return String(localized: "No temporary access was recorded in this period.") }
            let leaders = grouped.filter { $0.value.count == top }.keys
            // A tie, or a single night, is not a pattern; do not name a weekday.
            guard top >= 2, leaders.count == 1, let day = leaders.first else {
                return String(localized: "Temporary access was requested on \(Copy.nights(grouped.values.map(\.count).reduce(0, +))) in this period, with no weekday standing out yet. This is a description of your records, not a sleep assessment.")
            }
            return String(localized: "\(Copy.weekday(day)) has the most nights with access requests in this period (\(top)). This is a description of your records, not a sleep assessment.")
        }
    }
}
