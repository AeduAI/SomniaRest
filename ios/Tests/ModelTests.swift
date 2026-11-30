import Foundation

@main struct ModelTests {
    static func main() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
        }
        let plan = NightPlan(commitment: date(2026, 9, 10, 8, 30), routine: Routine())
        assert(plan.leave == date(2026, 9, 10, 8, 10))
        assert(plan.wake == date(2026, 9, 10, 7, 30))
        assert(plan.bedtime == date(2026, 9, 9, 23, 30))
        assert(plan.deadline == date(2026, 9, 9, 23, 10))
        for (month, day) in [(3, 8), (11, 1)] {
            let dst = NightPlan(commitment: date(2026, month, day, 8, 30), routine: Routine())
            assert(dst.wake.timeIntervalSince(dst.bedtime) == 8 * 3600, "DST must preserve elapsed sleep duration")
        }
        var changed = plan
        changed.routine.travel += 15
        assert(changed.deadline == plan.deadline.addingTimeInterval(-900))
        var session = RestSession(plan: plan, startedAt: plan.deadline)
        session.access = [.init(date: plan.deadline, until: plan.deadline.addingTimeInterval(900), reason: "A task")]
        session.endedAt = plan.deadline.addingTimeInterval(120)
        assert(session.accessMinutes == 2, "Early ending must clip access minutes")
        var data = AppData(); data.plan = plan; data.sessions = [session]
        let decoded = try JSONDecoder().decode(AppData.self, from: JSONEncoder().encode(data))
        assert(decoded.plan?.deadline == plan.deadline)
        assert(decoded.sessions[0].accessMinutes == 2)
        // Data saved before the planning calendar existed must still load.
        let legacy = #"{"onboardingComplete":true,"routine":{"sleepHours":8,"windDown":20,"preparation":40,"travel":20},"tone":"Direct","sessions":[],"rememberedTimes":{},"reminders":false}"#
        let migrated = try JSONDecoder().decode(AppData.self, from: Data(legacy.utf8))
        assert(migrated.onboardingComplete && migrated.calendarID == nil, "Missing calendarID must decode as nil")
        var chosen = AppData(); chosen.calendarID = "CAL-1"
        let roundTrip = try JSONDecoder().decode(AppData.self, from: JSONEncoder().encode(chosen))
        assert(roundTrip.calendarID == "CAL-1")
        // Copy helpers: weekday names in the app's language,
        // and singular/plural agreement in the session history subtitle.
        assert(Copy.weekdays.count == 7)
        // Without a bundled translation (as in this test binary) copy and
        // weekday names fall back to English.
        assert(Copy.weekday(1) == "Sunday" && Copy.weekday(5) == "Thursday", "Weekday names follow the app language")
        assert(Copy.weekday(0).isEmpty && Copy.weekday(8).isEmpty, "Out-of-range weekday must not crash")
        assert(Copy.accessRequests(0) == "0 access requests")
        assert(Copy.accessRequests(1) == "1 access request", "Singular must not read \"1 access requests\"")
        assert(Copy.accessRequests(2) == "2 access requests")
        assert(Copy.weekdaysSaved(1) == "1 weekday saved" && Copy.appsSelected(0) == "0 individual apps selected")
        assert(Copy.nights(1) == "1 night" && Copy.nights(3) == "3 nights" && Copy.minutes(20) == "20 min")
        // Preset reasons are saved by raw value and shown in the app's language;
        // a user's own note is shown as written.
        assert(AccessRecord(date: .now, until: .now, reason: "Just want to scroll").displayReason == "Just want to scroll")
        assert(AccessRecord(date: .now, until: .now, reason: "").displayReason == "Temporary access")
        assert(AccessRecord(date: .now, until: .now, reason: "Group chat").displayReason == "Group chat")
        assert(NightPlan(commitment: .now, routine: Routine(), source: "Calendar").sourceName == "Calendar")
        assert(Copy.duration(hours: 8) == "8h" && Copy.duration(hours: 7.5) == "7h 30m" && Copy.duration(hours: 5) == "5h")
        // Planning day: still awake after midnight means planning this morning,
        // not the day after; plans later than the next morning are rejected.
        assert(Planning.commitmentDay(now: date(2026, 9, 9, 23, 0), calendar: calendar) == date(2026, 9, 10, 0, 0))
        assert(Planning.commitmentDay(now: date(2026, 9, 10, 1, 30), calendar: calendar) == date(2026, 9, 10, 0, 0), "1:30am must plan the same day")
        assert(Planning.commitmentDay(now: date(2026, 9, 10, 4, 59), calendar: calendar) == date(2026, 9, 10, 0, 0))
        assert(Planning.commitmentDay(now: date(2026, 9, 10, 5, 0), calendar: calendar) == date(2026, 9, 11, 0, 0))
        assert(plan.isPlannable(now: date(2026, 9, 9, 22, 0), calendar: calendar))
        assert(plan.isPlannable(now: date(2026, 9, 10, 1, 30), calendar: calendar))
        assert(!plan.isPlannable(now: date(2026, 9, 10, 7, 45), calendar: calendar), "Wake-up already passed")
        let dayAfter = NightPlan(commitment: date(2026, 9, 11, 8, 30), routine: Routine())
        assert(!dayAfter.isPlannable(now: date(2026, 9, 10, 1, 30), calendar: calendar), "At 1:30am the day after tomorrow is out of range")
        assert(dayAfter.isPlannable(now: date(2026, 9, 10, 21, 0), calendar: calendar))
        // Access streak: consecutive evenings before tonight with temporary
        // access. A gap breaks it; several sessions in one evening count once.
        func night(_ day: Int, access: Bool, ended: Bool = true, hour: Int = 23) -> RestSession {
            var s = RestSession(plan: NightPlan(commitment: date(2026, 9, day, 8, 30), routine: Routine()), startedAt: date(2026, 9, day - 1, hour, 0))
            if access { s.access = [.init(date: s.startedAt, until: s.startedAt.addingTimeInterval(900), reason: "")] }
            if ended { s.endedAt = s.plan.wake }
            return s
        }
        let tonight = date(2026, 9, 13, 0, 0)
        var streak = AppData()
        assert(streak.accessStreak(before: tonight, calendar: calendar) == 0)
        streak.sessions = [night(14, access: false, ended: false), night(13, access: true), night(12, access: true), night(11, access: false), night(10, access: true)]
        assert(streak.accessStreak(before: tonight, calendar: calendar) == 2, "Evenings of Sep 12 and 11; Sep 10 has no access")
        streak.sessions.insert(night(14, access: true), at: 1)
        assert(streak.accessStreak(before: tonight, calendar: calendar) == 2, "An earlier session tonight is not a previous night")
        streak.sessions.remove(at: 3)
        assert(streak.accessStreak(before: tonight, calendar: calendar) == 1, "A night without any session breaks the run")
        streak.sessions.append(night(13, access: false, hour: 21))
        assert(streak.accessStreak(before: tonight, calendar: calendar) == 1, "Any access in an evening makes it an access night")
        assert(FeedbackTone.allCases.allSatisfy { String(localized: $0.accessStreakMessage(nights: 3)).contains("3") })
        // A session begun after midnight belongs to the evening before.
        assert(Planning.night(of: date(2026, 9, 28, 23, 0), calendar: calendar) == date(2026, 9, 28, 0, 0))
        assert(Planning.night(of: date(2026, 9, 29, 1, 30), calendar: calendar) == date(2026, 9, 28, 0, 0), "1:30am is still the previous night")
        assert(Planning.night(of: date(2026, 9, 29, 5, 0), calendar: calendar) == date(2026, 9, 29, 0, 0))
        // Dates in the app's language; time format still follows the user's region.
        assert(Copy.locale.language.languageCode == .english)
        assert(Copy.day(date(2026, 9, 30, 9, 0)).contains("Sep"), "Dates follow the app language (English here)")
        // Themes: every text colour clears WCAG AA (4.5:1) on background and
        // surface, day and night, and the button label clears it on the accent.
        func luminance(_ hex: UInt32) -> Double {
            let c = [(hex >> 16) & 255, (hex >> 8) & 255, hex & 255].map { v -> Double in
                let s = Double(v) / 255
                return s <= 0.03928 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
        }
        func contrast(_ a: UInt32, _ b: UInt32) -> Double {
            let (x, y) = (luminance(a), luminance(b))
            return (max(x, y) + 0.05) / (min(x, y) + 0.05)
        }
        assert(abs(contrast(0xF5EDE3, 0x1A1512) - 15.61) < 0.01, "Matches the ratio documented in tokens.css")
        for theme in AppTheme.allCases {
            for (mode, c) in [("day", theme.day), ("night", theme.night)] {
                for (name, fg) in [("text", c.text), ("secondary", c.secondary), ("accent", c.accent)] {
                    for (surface, bg) in [("background", c.background), ("surface", c.surface)] {
                        assert(contrast(fg, bg) >= 4.5, "\(theme.name) \(mode): \(name) on \(surface) is below AA")
                    }
                }
                assert(contrast(c.onAccent, c.accent) >= 4.5, "\(theme.name) \(mode): button label is below AA")
                assert(luminance(theme.night.background) < 0.02, "\(theme.name): night must stay dark")
            }
        }
        assert(AppTheme.dusk.iconName == nil && AppTheme.moonlit.iconName == "AppIcon-Moonlit" && AppTheme.paper.iconName == "AppIcon-Paper")
        assert(migrated.theme == .dusk, "Data saved before themes existed loads as Warm Dusk")
        var themed = AppData(); themed.theme = .lavender
        let themedRoundTrip = try JSONDecoder().decode(AppData.self, from: JSONEncoder().encode(themed))
        assert(themedRoundTrip.theme == .lavender)
        // Widget: planned → wind-down at the deadline → unplanned after wake-up;
        // REST Mode overrides both until morning.
        var snapshot = WidgetSnapshot(theme: .moonlit, deadline: plan.deadline, bedtime: plan.bedtime, wake: plan.wake)
        assert(snapshot.state(at: plan.deadline.addingTimeInterval(-60)) == .planned(deadline: plan.deadline, wake: plan.wake))
        assert(snapshot.state(at: plan.deadline) == .windDown(deadline: plan.deadline, wake: plan.wake))
        assert(snapshot.state(at: plan.wake) == .unplanned)
        assert(snapshot.changes(after: plan.deadline.addingTimeInterval(-60)) == [plan.deadline, plan.wake])
        snapshot.restUntil = plan.wake
        assert(snapshot.state(at: plan.deadline.addingTimeInterval(-600)) == .resting(until: plan.wake), "REST Mode begun early")
        assert(snapshot.state(at: plan.wake.addingTimeInterval(1)) == .unplanned)
        assert(snapshot.changes(after: plan.bedtime) == [plan.wake], "Duplicate change moments collapse")
        assert(WidgetSnapshot().state(at: plan.deadline) == .unplanned)
        let widgetData = try JSONEncoder().encode(snapshot)
        let widgetRoundTrip = try JSONDecoder().decode(WidgetSnapshot.self, from: widgetData)
        assert(widgetRoundTrip == snapshot)
        // Design icons: every prototype icon parses, stays inside its 24-unit
        // box, and path syntax (relative commands, compact numbers and arc
        // flags, implicit line-tos, S reflection, arc direction) reads correctly.
        func near(_ a: CGPoint, _ b: CGPoint) -> Bool { abs(a.x - b.x) < 1e-6 && abs(a.y - b.y) < 1e-6 }
        func ends(_ commands: [IconDrawing.Command]) -> [CGPoint] {
            commands.compactMap { if case .move(let p) = $0 { p } else if case .line(let p) = $0 { p } else if case .curve(_, _, let p) = $0 { p } else { nil } }
        }
        func sameEnds(_ a: [IconDrawing.Command], _ b: [CGPoint]) -> Bool { ends(a).count == b.count && zip(ends(a), b).allSatisfy(near) }
        assert(IconName.allCases.count == 39)
        for icon in IconName.allCases {
            let drawing = icon.drawing
            assert(!drawing.stroked.isEmpty, "\(icon) has no outline")
            for p in ends(drawing.stroked + drawing.filled) { assert(p.x >= -0.5 && p.x <= 24.5 && p.y >= -0.5 && p.y <= 24.5, "\(icon) leaves its box at \(p)") }
        }
        assert(!IconName.camera.drawing.filled.isEmpty && IconName.moon.drawing.filled.isEmpty, "Only fill=currentColor dots are filled")
        assert(sameEnds(IconDrawing.path("M4 20h16M7.6 20v-5.6"), [CGPoint(x: 4, y: 20), CGPoint(x: 20, y: 20), CGPoint(x: 7.6, y: 20), CGPoint(x: 7.6, y: 14.4)]))
        assert(sameEnds(IconDrawing.path("M1 2 3 4"), [CGPoint(x: 1, y: 2), CGPoint(x: 3, y: 4)]), "Pairs after M are line-tos")
        assert(sameEnds(IconDrawing.path("M8.2 20.6l1.6-4.2"), [CGPoint(x: 8.2, y: 20.6), CGPoint(x: 9.8, y: 16.4)]), "Numbers without separators")
        let semicircle = IconDrawing.path("M0 0A5 5 0 0 1 10 0")
        assert(sameEnds(semicircle, [.zero, CGPoint(x: 5, y: -5), CGPoint(x: 10, y: 0)]), "Sweep 1 bends toward negative y in SVG space")
        assert(ends(IconDrawing.path("M0 0a5 5 0 0110 0")).count == 3 && sameEnds(IconDrawing.path("M0 0a5 5 0 0110 0"), ends(semicircle)), "Compact arc flags")
        if case .curve(let c1, _, _) = IconDrawing.path("M0 0C1 1 2 1 3 0S5 -1 6 0")[2] { assert(near(c1, CGPoint(x: 4, y: -1)), "S reflects the previous control point") } else { assert(false) }
        let crescent = IconDrawing.path("M239 40a30 30 0 1 1-25.6 45.5A24 24 0 0 0 239 40Z")
        assert(crescent.last == .close && near(ends(crescent).last!, CGPoint(x: 239, y: 40)), "The welcome crescent closes where it starts")
        assert(ends(crescent).contains { near($0, CGPoint(x: 213.4, y: 85.5)) })
        assert(IconDrawing.ellipse(cx: 12, cy: 12, rx: 8.5, ry: 8.5).count == 6 && IconDrawing.rect(x: 0, y: 0, width: 10, height: 8, rx: 2, ry: 2).count == 10)
        // Note cards put secondary text on the quiet fill, badges put icons on
        // the quiet or raised fill: text needs AA, icons 3:1.
        for theme in AppTheme.allCases {
            for (mode, c) in [("day", theme.day), ("night", theme.night)] {
                assert(contrast(c.secondary, c.quiet) >= 4.5 && contrast(c.secondary, c.raised) >= 4.5, "\(theme.name) \(mode): note text below AA")
                assert(contrast(c.accent, c.quiet) >= 3 && contrast(c.secondary, c.raised) >= 3, "\(theme.name) \(mode): badge icon below 3:1")
            }
        }
        // Extension callbacks: slightly early delivery still counts as the end,
        // a callback long before the end does not.
        let end = date(2026, 9, 10, 7, 30)
        assert(Schedule.hasReached(end, now: end))
        assert(Schedule.hasReached(end, now: end.addingTimeInterval(-1)), "One second early must still re-shield")
        assert(Schedule.hasReached(end, now: end.addingTimeInterval(-60)))
        assert(!Schedule.hasReached(end, now: end.addingTimeInterval(-61)))
        assert(!Schedule.hasReached(end, now: end.addingTimeInterval(-600)), "A stale callback must not end a live window")
        print("Passed: reverse timeline, midnight, both DST transitions, parameter recalculation, clipped access accounting, persistence round-trip, copy helpers, planning day, access streak, legacy data without planning calendar, callback tolerance, night attribution, app-language dates, theme contrast, widget states, design icons.")
    }
}
