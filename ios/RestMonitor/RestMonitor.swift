import Foundation
import DeviceActivity

final class RestMonitor: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        Protection.apply()
    }
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        if activity == Protection.access {
            // Only a callback well before `until` is stale; one slightly early is this window ending.
            if let until = Protection.accessUntil, !Schedule.hasReached(until) { return }
            Protection.accessUntil = nil
            Protection.defaults.removeObject(forKey: "accessToken")
            Protection.apply()
        } else if activity == Protection.night {
            // Reaching this callback with `wake` still set is itself the evidence
            // that protection stayed scheduled through the night: every path that
            // ends a session early calls `Protection.stop()`, which clears `wake`
            // and stops monitoring. Do not gate this on `AuthorizationCenter`,
            // whose status has usually not loaded yet in this short-lived
            // extension process, which would drop the marker every morning.
            if let wake = Protection.wake, Schedule.hasReached(wake),
               let sessionID = Protection.defaults.string(forKey: "sessionID") {
                Protection.defaults.set(sessionID, forKey: "completedSession")
            }
            Protection.wake = nil
            Protection.deadline = nil
            Protection.store.clearAllSettings()
        }
    }
}
