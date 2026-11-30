import ManagedSettings
import SwiftUI
import FamilyControls
import DeviceActivity
import EventKit
import UserNotifications
import UIKit
import Combine
import WidgetKit

enum AppTab: Hashable { case tonight, progress, settings }

@MainActor final class AppStore: ObservableObject {
    @Published var data: AppData
    @Published var selection: FamilyActivitySelection { didSet { Protection.selection = selection } }
    @Published var authorized = false
    @Published var error: String?
    @Published var showAccessRequest = false
    @Published var showAppPicker = false
    @Published var authorizationInProgress = false
    @Published var permissionNotice: PermissionNotice?
    @Published var calendarChoiceRequested = false
    // While a sheet owns the error alert, the root one must stay quiet.
    @Published var planEditorOpen = false
    @Published var tab = AppTab.tonight
    // Set by the widget's "Plan tonight" link; Tonight opens its plan sheet.
    @Published var planRequested = false
    private var publishedSnapshot: WidgetSnapshot?
    var pendingSettingsPermission: PermissionKind?
    private var authorizationSubscription: AnyCancellable?
    private var revocationCheck: Task<Void, Never>?
    private let file: URL
    private let calendarStore = EKEventStore()
    var active: RestSession? { data.sessions.first { $0.endedAt == nil } }

    init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        file = directory.appendingPathComponent("somnia.json")
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: file.path) {
                data = try JSONDecoder().decode(AppData.self, from: Data(contentsOf: file))
            } else { data = AppData() }
        } catch {
            data = AppData()
            self.error = String(localized: "Your saved data could not be loaded. \(error.localizedDescription)")
        }
        selection = Protection.selection
        authorizationSubscription = AuthorizationCenter.shared.$authorizationStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refresh() }
        refresh()
        // Extensions read these from the App Group; bring them up to date at launch.
        Protection.defaults.set(data.theme.rawValue, forKey: "theme")
        publishWidgetSnapshot()
    }
    func save() {
        do { try JSONEncoder().encode(data).write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]) }
        catch { self.error = String(localized: "Could not save on this device. \(error.localizedDescription)") }
        Protection.defaults.set(data.tone.rawValue, forKey: "tone")
        // The Shield draws in the theme's night colours.
        Protection.defaults.set(data.theme.rawValue, forKey: "theme")
        publishWidgetSnapshot()
    }
    func refresh() {
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
        if active != nil, Protection.defaults.bool(forKey: "accessRequested") {
            showAccessRequest = true
            Protection.defaults.set(false, forKey: "accessRequested")
        }
        if active == nil, let plan = data.plan, plan.wake <= Date() {
            // A plan that was never begun expires with its morning; otherwise
            // Tonight keeps offering a Begin that can only fail.
            data.plan = nil
            save()
        }
        guard let index = data.sessions.firstIndex(where: { $0.endedAt == nil }) else { return }
        let session = data.sessions[index]
        if Date() >= session.plan.wake {
            // The extension writes completion only if it observes authorization at the end.
            let completed = Protection.defaults.string(forKey: "completedSession") == session.id.uuidString
            data.sessions[index].endedAt = session.plan.wake
            data.sessions[index].reachedMorning = completed
            data.plan = nil
            Protection.stop()
            save()
        } else if !authorized {
            confirmLostAuthorization(for: session.id)
        } else {
            revocationCheck?.cancel()
            revocationCheck = nil
            Protection.apply()
        }
    }
    // Family Controls reports `.notDetermined` for a short window after a cold
    // launch, before the real status loads. Ending a live session on that first
    // reading would cancel the night the app was launched to protect, so an
    // unauthorized reading is only acted on once it survives a re-check.
    private func confirmLostAuthorization(for sessionID: UUID) {
        guard revocationCheck == nil else { return }
        revocationCheck = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled, let self else { return }
            self.revocationCheck = nil
            guard AuthorizationCenter.shared.authorizationStatus != .approved else { self.refresh(); return }
            guard let index = self.data.sessions.firstIndex(where: { $0.id == sessionID && $0.endedAt == nil }) else { return }
            self.data.sessions[index].endedAt = Date()
            self.data.plan = nil
            self.authorized = false
            Protection.stop()
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["deadline", "windDown"])
            self.save()
            self.error = String(localized: "Screen Time access is unavailable. This session ended; app blocking is not active.")
        }
    }
    func authorize() async {
        guard !authorizationInProgress else { return }
        authorizationInProgress = true
        defer { authorizationInProgress = false }
        #if targetEnvironment(simulator)
        permissionNotice = .init(kind: .screenTime,
            message: String(localized: "Screen Time authorization needs a signed app on a physical iPhone. You can continue planning in the simulator."), offersSettings: false)
        #else
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            refresh()
            if authorized { showAppPicker = true }
            else { screenTimeDenied() }
        } catch {
            refresh()
            permissionNotice = .init(kind: .screenTime,
                message: String(localized: "Screen Time was not enabled. Try again, or open Settings and navigate to Screen Time to review Somnia’s access. Opening app settings does not grant access.\n\n\(error.localizedDescription)"))
        }
        #endif
    }
    private func screenTimeDenied() {
        permissionNotice = .init(kind: .screenTime,
            message: String(localized: "Screen Time was not enabled. Try authorization again, or open Settings and navigate to Screen Time to review Somnia’s access. App blocking remains off."))
    }
    func chooseProtectedApps() async {
        refresh()
        if authorized { showAppPicker = true } else { await authorize() }
    }
    func openPermissionSettings(_ kind: PermissionKind, resumeRequest: Bool = true) async {
        permissionNotice = nil
        let address = kind == .notifications ? UIApplication.openNotificationSettingsURLString : UIApplication.openSettingsURLString
        guard let url = URL(string: address) else { return }
        pendingSettingsPermission = resumeRequest ? kind : nil
        if !(await UIApplication.shared.open(url)) {
            pendingSettingsPermission = nil
            permissionNotice = .init(kind: kind, message: String(localized: "Settings could not be opened. Open the Settings app manually and find Somnia REST."), offersSettings: false)
        }
    }
    func resumePermissionNavigation() async {
        refresh()
        switch pendingSettingsPermission {
        case .screenTime:
            pendingSettingsPermission = nil
            // Returning from Settings never implicitly starts a REST session.
            if authorized { showAppPicker = true }
        case .notifications:
            pendingSettingsPermission = nil
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
                data.reminders = true
                save()
                await scheduleReminders()
            }
        case .calendar, nil: break // The plan sheet owns calendar continuation.
        }
    }
    func confirm(_ plan: NightPlan, remember: Bool) {
        guard plan.wake > Date() else { error = String(localized: "Choose a commitment that leaves a future wake-up time."); return }
        guard plan.isPlannable() else { error = String(localized: "Plan one night at a time. Choose a first commitment no later than \(Copy.day(Planning.commitmentDay()))."); return }
        data.plan = plan
        data.routine = plan.routine
        if remember {
            let calendar = Calendar.current
            data.rememberedTimes[String(calendar.component(.weekday, from: plan.commitment))] = calendar.component(.hour, from: plan.commitment) * 60 + calendar.component(.minute, from: plan.commitment)
        }
        save()
        Task { await scheduleReminders() }
    }
    func begin() {
        refresh()
        guard active == nil, let plan = data.plan else { return }
        guard authorized else { Task { await authorize() }; return }
        guard !selection.applicationTokens.isEmpty else { showAppPicker = true; return }
        guard plan.wake.timeIntervalSinceNow >= 16 * 60 else { error = String(localized: "REST Mode needs at least 16 minutes before wake-up. Adjust tonight’s plan."); return }
        do {
            let session = RestSession(plan: plan, startedAt: Date())
            Protection.wake = plan.wake
            Protection.deadline = plan.deadline
            Protection.defaults.set(session.id.uuidString, forKey: "sessionID")
            Protection.defaults.removeObject(forKey: "completedSession")
            try Protection.schedule(Protection.night, from: Date(), to: plan.wake)
            Protection.apply()
            data.sessions.insert(session, at: 0)
            save()
            // Both reminders only prompt the user to start; once REST Mode is on they are noise.
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["deadline", "windDown"])
        } catch { Protection.stop(); self.error = String(localized: "Could not schedule app protection. \(error.localizedDescription)") }
    }
    func end() {
        if let index = data.sessions.firstIndex(where: { $0.endedAt == nil }) {
            data.sessions[index].endedAt = Date()
        }
        data.plan = nil
        Protection.stop()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["deadline", "windDown"])
        save()
    }
    func grant(_ token: ApplicationToken, reason: String) -> Bool {
        refresh()
        guard authorized, let index = data.sessions.firstIndex(where: { $0.endedAt == nil }),
              selection.applicationTokens.contains(token) else { return false }
        guard Protection.accessUntil.map({ $0 > Date() }) != true else {
            error = String(localized: "Let the current access window finish before requesting another."); return false
        }
        let now = Date(), until = Date().addingTimeInterval(15 * 60)
        guard until < data.sessions[index].plan.wake else { error = String(localized: "Morning is less than 15 minutes away. You can end this session if you need access now."); return false }
        do {
            // Register the background re-shield BEFORE removing any restriction.
            try Protection.schedule(Protection.access, from: now, to: until)
            Protection.defaults.set(try JSONEncoder().encode(token), forKey: "accessToken")
            Protection.accessUntil = until
            Protection.apply()
            data.sessions[index].access.append(.init(date: now, until: until, reason: reason))
            save()
            return true
        } catch { self.error = String(localized: "Temporary access could not be scheduled. Apps remain protected. \(error.localizedDescription)"); return false }
    }
    func calendarAccess() async -> Bool {
        do {
            let status = EKEventStore.authorizationStatus(for: .event)
            if status == .restricted {
                permissionNotice = .init(kind: .calendar, message: String(localized: "Calendar access is restricted on this iPhone. Quick Set is still available."), offersSettings: false)
                return false
            }
            if status == .denied {
                permissionNotice = .init(kind: .calendar, message: String(localized: "Allow calendar access for Somnia REST in Settings, then return here to use tomorrow’s first event. Quick Set is always available."))
                return false
            }
            let granted = status == .fullAccess ? true : try await calendarStore.requestFullAccessToEvents()
            guard granted else {
                permissionNotice = .init(kind: .calendar, message: String(localized: "Calendar access was not granted. You can enable it in app settings or keep using Quick Set."))
                return false
            }
            return true
        } catch { permissionNotice = .init(kind: .calendar, message: String(localized: "Calendar is unavailable. \(error.localizedDescription)"), offersSettings: false); return false }
    }
    // The free plan reads a single calendar the user picks. Reading every
    // calendar also let shared or subscribed calendars decide "first thing".
    var eventCalendars: [EKCalendar] {
        // Birthdays holds only all-day events, which planning ignores.
        calendarStore.calendars(for: .event).filter { $0.type != .birthday }
            .sorted { ($0.source.title, $0.title) < ($1.source.title, $1.title) }
    }
    var planningCalendar: EKCalendar? { data.calendarID.flatMap { calendarStore.calendar(withIdentifier: $0) } }
    func chooseCalendar(_ calendar: EKCalendar) {
        data.calendarID = calendar.calendarIdentifier
        save()
    }
    func firstCalendarTime() async -> Date? {
        guard await calendarAccess() else { return nil }
        guard let planning = planningCalendar else {
            // A removed calendar leaves a stale identifier; ask again.
            if data.calendarID != nil { data.calendarID = nil; save() }
            calendarChoiceRequested = true
            return nil
        }
        let now = Date()
        let start = Planning.commitmentDay(now: now)
        let end = Planning.latestCommitment(now: now)
        let events = calendarStore.events(matching: calendarStore.predicateForEvents(withStart: start, end: end, calendars: [planning]))
        guard let first = events.filter({ !$0.isAllDay && $0.startDate >= max(start, now) && $0.startDate < end }).map(\.startDate).min() else {
            let day = Copy.weekday(Calendar.current.component(.weekday, from: start))
            permissionNotice = .init(kind: .calendar, message: String(localized: "No upcoming timed events in “\(planning.title)” on \(day). Choose a time with Quick Set."), offersSettings: false); return nil
        }
        return first
    }
    func scheduleReminders() async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["deadline", "windDown"])
        guard data.reminders else { return }
        do {
            guard try await center.requestAuthorization(options: [.alert, .sound]) else {
                data.reminders = false; save(); permissionNotice = .init(kind: .notifications, message: String(localized: "Allow notifications in Settings to receive evening reminders. Return to Somnia to finish enabling them.")); return
            }
            guard let plan = data.plan else { return }
            for (id, date, message) in [("deadline", plan.deadline.addingTimeInterval(-300), String(localized: "Your REST deadline is in five minutes.")), ("windDown", plan.deadline, String(localized: "Time to wind down. Your plan for tomorrow is ready."))] where date > Date() {
                let content = UNMutableNotificationContent()
                content.title = "Somnia REST"; content.body = message
                let trigger = UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date), repeats: false)
                try await center.add(.init(identifier: id, content: content, trigger: trigger))
            }
        } catch { self.error = String(localized: "Reminders could not be scheduled. \(error.localizedDescription)") }
    }
    // Hands the widget tonight's times and the theme. Reloads only on a real
    // change, since save() runs on every edit.
    func publishWidgetSnapshot() {
        let snapshot = WidgetSnapshot(theme: data.theme, deadline: data.plan?.deadline, bedtime: data.plan?.bedtime,
                                      wake: data.plan?.wake ?? active?.plan.wake, restUntil: active?.plan.wake)
        guard snapshot != publishedSnapshot else { return }
        publishedSnapshot = snapshot
        snapshot.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
    // The app icon follows the theme. Called when a choice is committed (end
    // of onboarding, leaving the theme page), not on every tap, because iOS
    // confirms each icon change with its own alert.
    func applyAppIcon() async {
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.alternateIconName != data.theme.iconName else { return }
        do { try await app.setAlternateIconName(data.theme.iconName) }
        catch { self.error = String(localized: "The app icon could not be changed. Your theme is still applied. \(error.localizedDescription)") }
    }
    // somniarest://plan (the widget's unplanned state) opens tonight's plan;
    // any other link just brings Tonight forward.
    func open(_ url: URL) {
        guard url.scheme == "somniarest", data.onboardingComplete else { return }
        tab = .tonight
        if url.host == "plan", active == nil { planRequested = true }
    }
    func erase() {
        Protection.stop()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        Protection.defaults.removePersistentDomain(forName: Protection.group)
        let exportFile = FileManager.default.temporaryDirectory.appendingPathComponent("Somnia-history.json")
        if FileManager.default.fileExists(atPath: exportFile.path) {
            do { try FileManager.default.removeItem(at: exportFile) }
            catch { self.error = String(localized: "History was cleared, but the temporary export could not be removed. \(error.localizedDescription)") }
        }
        showAccessRequest = false
        calendarChoiceRequested = false
        pendingSettingsPermission = nil
        permissionNotice = nil
        publishedSnapshot = nil
        selection = .init(); data = AppData(); save()
    }
    func export() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Somnia-history.json")
        do { try JSONEncoder().encode(data).write(to: url, options: .atomic); return url }
        catch { self.error = error.localizedDescription; return nil }
    }
}
