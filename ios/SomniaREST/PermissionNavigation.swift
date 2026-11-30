import SwiftUI
import UIKit

enum PermissionKind { case screenTime, calendar, notifications }
struct PermissionNotice: Identifiable {
    let id = UUID()
    let kind: PermissionKind
    let message: String
    var offersSettings = true
    var title: String {
        switch kind {
        case .screenTime: String(localized: "Screen Time access")
        case .calendar: String(localized: "Calendar access")
        case .notifications: String(localized: "Notification access")
        }
    }
}

// Calendar alerts belong to the plan sheet; the other permission flows belong to the root.
// A separate presenter keeps these alerts independent of generic data/error alerts.
struct PermissionAlerts: ViewModifier {
    @EnvironmentObject var store: AppStore
    var calendarOnly = false
    // Off when an enclosing view already presents the same alerts.
    var enabled = true
    private var notice: PermissionNotice? {
        guard enabled, let notice = store.permissionNotice,
              (notice.kind == .calendar) == calendarOnly else { return nil }
        return notice
    }
    func body(content: Content) -> some View {
        content.background {
            Color.clear.alert(notice?.title ?? String(localized: "Access"), isPresented: Binding(
                get: { notice != nil },
                set: { if !$0, notice != nil { store.permissionNotice = nil } }
            ), presenting: notice) { notice in
                if notice.offersSettings {
                    Button(notice.kind == .notifications ? "Open notification settings" : "Open app settings") {
                        Task { await store.openPermissionSettings(notice.kind) }
                    }
                }
                if notice.kind == .screenTime && notice.offersSettings {
                    Button("Try authorization again") { Task { await store.authorize() } }
                }
                Button("Not now", role: .cancel) {}
            } message: { notice in Text(notice.message) }
        }
    }
}

// A root alert cannot present while a sheet is up, so an error raised inside
// the access or plan sheet (a failed grant, a rejected plan) would never show.
// Each sheet hosts its own copy; the root skips while the access sheet is open.
struct ErrorAlert: ViewModifier {
    @EnvironmentObject var store: AppStore
    var enabled = true
    func body(content: Content) -> some View {
        content.alert("Somnia REST", isPresented: Binding(
            get: { enabled && store.error != nil },
            set: { if !$0 { store.error = nil } }
        )) { Button("OK") { store.error = nil } } message: { Text(store.error ?? "") }
    }
}
