import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

// This group must match the app and all three extensions' provisioning profiles.
enum Protection {
    static let group = AppGroup.id
    static let defaults = UserDefaults(suiteName: group)!
    static let store = ManagedSettingsStore(named: .init("somnia.rest"))
    static let night = DeviceActivityName("somnia.night")
    static let access = DeviceActivityName("somnia.access")
    static var selection: FamilyActivitySelection {
        get {
            guard let data = defaults.data(forKey: "selection"),
                  let value = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return .init() }
            return value
        }
        set { defaults.set(try? JSONEncoder().encode(newValue), forKey: "selection") }
    }
    static var wake: Date? {
        get { defaults.object(forKey: "wake") as? Date }
        set { defaults.set(newValue, forKey: "wake") }
    }
    // Tonight's REST deadline, so the Shield can speak in the user's own terms.
    static var deadline: Date? {
        get { defaults.object(forKey: "deadline") as? Date }
        set { defaults.set(newValue, forKey: "deadline") }
    }
    static var accessUntil: Date? {
        get { defaults.object(forKey: "accessUntil") as? Date }
        set { defaults.set(newValue, forKey: "accessUntil") }
    }
    static func apply() {
        guard let wake, wake > Date() else { store.clearAllSettings(); return }
        var tokens = selection.applicationTokens
        if let until = accessUntil, until > Date(),
           let data = defaults.data(forKey: "accessToken"),
           let token = try? JSONDecoder().decode(ApplicationToken.self, from: data) {
            tokens.remove(token)
        }
        store.shield.applications = tokens.isEmpty ? nil : tokens
    }
    static func schedule(_ name: DeviceActivityName, from start: Date, to end: Date) throws {
        let calendar = Calendar.current
        let fields: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        try DeviceActivityCenter().startMonitoring(name, during: .init(
            intervalStart: calendar.dateComponents(fields, from: start),
            intervalEnd: calendar.dateComponents(fields, from: end), repeats: false))
    }
    static func stop() {
        wake = nil
        deadline = nil
        defaults.removeObject(forKey: "accessRequested")
        defaults.removeObject(forKey: "requestedToken")
        accessUntil = nil
        defaults.removeObject(forKey: "accessToken")
        DeviceActivityCenter().stopMonitoring([night, access])
        store.clearAllSettings()
    }
}
