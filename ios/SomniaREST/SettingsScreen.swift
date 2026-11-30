import SwiftUI
import FamilyControls
import EventKit
import UIKit

struct SettingsScreen: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.palette) private var p
    private var routineSummary: LocalizedStringResource {
        "\(Copy.duration(hours: store.data.routine.sleepHours)) sleep · \(Int(store.data.routine.windDown)) min wind-down"
    }
    private var appsSummary: LocalizedStringResource {
        let count = store.selection.applicationTokens.count
        return store.authorized ? "\(count) selected · Screen Time on" : "\(count) selected · Screen Time off"
    }
    private var weekdaysSummary: LocalizedStringResource {
        let count = store.data.rememberedTimes.count
        return count == 1 ? "1 weekday saved" : "\(count) weekdays saved"
    }
    var body: some View {
        Page {
            // Same heading style as the Tonight and Progress tabs.
            Heading(eyebrow: "Settings", title: "Make it work for you.", subtitle: "A few preferences that keep your nights simple.")

            VStack(spacing: 0) {
                SettingsLink(icon: .moon, title: "Sleep & morning routine", subtitle: routineSummary) { RoutineSettings() }
                SettingsLink(icon: .shield, title: "Distracting apps", subtitle: appsSummary) { AppProtectionSettings() }
                SettingsLink(icon: .msg, title: "Feedback style", subtitle: store.data.tone.title) { FeedbackSettings() }
                SettingsLink(icon: .palette, title: "Theme", subtitle: "\(String(localized: store.data.theme.name)) · icon & widgets") { ThemeSettings() }
                SettingsLink(icon: .globe, title: "Language", verbatimSubtitle: Copy.languageName) { LanguageSettings() }
                SettingsLink(icon: .bell, title: "Evening reminders", subtitle: store.data.reminders ? "On · deadline & wind-down" : "Off") { ReminderSettings() }
                SettingsLink(icon: .sliders, title: "System permissions", subtitle: "Screen Time, calendar & notifications") { SystemPermissionSettings() }
                SettingsLink(icon: .lock, title: "Privacy & data", subtitle: "What Somnia saves on this device") { PrivacySettings() }
            }

            NoteCard(icon: .info, "Routine changes apply to your next plan. To update tonight’s confirmed times, use Adjust tonight.")

            VStack(alignment: .leading, spacing: 12) {
                Text("Saved weekday schedules").font(.headline).accessibilityAddTraits(.isHeader)
                if store.data.rememberedTimes.isEmpty {
                    Text("Save a weekday time in Quick Set to reuse it next week.").font(.footnote).foregroundStyle(p.secondary)
                } else {
                    SettingsLink(icon: .calendar, title: "Your usual first commitments", subtitle: weekdaysSummary) { WeekdaySettings() }
                }
            }
        }.untitledBar("Settings")
    }
}

private struct SettingsLink<Destination: View>: View {
    @Environment(\.palette) private var p
    let icon: IconName
    let title: LocalizedStringResource
    let subtitle: Text
    let destination: () -> Destination
    init(icon: IconName, title: LocalizedStringResource, subtitle: LocalizedStringResource, @ViewBuilder destination: @escaping () -> Destination) {
        self.icon = icon; self.title = title; self.subtitle = Text(subtitle); self.destination = destination
    }
    // For text that is already in the user's language, such as a language name.
    init(icon: IconName, title: LocalizedStringResource, verbatimSubtitle: String, @ViewBuilder destination: @escaping () -> Destination) {
        self.icon = icon; self.title = title; self.subtitle = Text(verbatim: verbatimSubtitle); self.destination = destination
    }
    var body: some View {
        VStack(spacing: 0) {
            NavigationLink(destination: destination) {
                HStack(spacing: 16) {
                    Icon(icon, size: 22, weight: 1.5).frame(width: 22)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title).font(.body)
                        subtitle.font(.caption).foregroundStyle(p.secondary)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    Icon(.chev, size: 18).foregroundStyle(p.secondary)
                }.foregroundStyle(p.text).padding(.vertical, 23).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityElement(children: .combine)
            Rectangle().fill(p.secondary.opacity(0.16)).frame(height: 0.5).accessibilityHidden(true)
        }
    }
}

private struct RoutineSettings: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Page {
            PageTitle("Time for sleep, and space for your morning.")
            Card { RoutineEditor(routine: $store.data.routine) }.disabled(store.active != nil)
            Text(store.active != nil ? "You can edit your routine when this REST session ends." : "Saved automatically for your next plan. Use Adjust tonight to change a plan you have already confirmed.").font(.footnote)
        }.navigationTitle("Sleep & morning routine").navigationBarTitleDisplayMode(.inline)
            .onChange(of: store.data.routine) { _, _ in store.save() }
    }
}

private struct AppProtectionSettings: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Page {
            PageTitle("Choose what can wait until morning.")
            Card {
                Label { Text(store.authorized ? "Screen Time enabled" : "Screen Time not enabled") } icon: { Icon(.shield) }
                Text(Copy.appsSelected(store.selection.applicationTokens.count))
                Button(store.authorizationInProgress ? "Requesting access…" : (store.authorized ? "Choose protected apps" : "Enable Screen Time")) {
                    Task { await store.chooseProtectedApps() }
                }.buttonStyle(PrimaryButton()).disabled(store.active != nil || store.authorizationInProgress)
            }
            Text("Keep Phone, Messages, Maps, transit and campus authentication out of your selection. Categories and websites are not restricted.").font(.footnote)
            if store.active != nil { Text("App choices can be changed after this REST session ends.").font(.footnote) }
            Card {
                Text("Temporary access").font(.headline)
                Text("15 minutes for one app, after a 15-second pause. Other selected apps stay protected.")
            }
        }.navigationTitle("Distracting apps").navigationBarTitleDisplayMode(.inline)
    }
}

private struct FeedbackSettings: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Page {
            PageTitle("A voice that feels right for you.")
            ToneOptions(tone: $store.data.tone) { store.save() }
            NoteCard(icon: .info, "Tone only changes wording. It never changes what’s restricted, and it’s never used to judge you.")
        }.navigationTitle("Feedback style").navigationBarTitleDisplayMode(.inline)
    }
}

private struct ReminderSettings: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Page {
            PageTitle("A gentle heads-up for tonight.")
            Card {
                Toggle("Evening reminders", isOn: $store.data.reminders)
                Text("A reminder five minutes before your REST deadline, and another when wind-down begins.").font(.footnote)
            }
            Button("Open notification settings") { Task { await store.openPermissionSettings(.notifications, resumeRequest: false) } }.buttonStyle(QuietButton())
            Text("Reminders use your confirmed plan. Your iPhone alarm is managed separately.").font(.footnote)
        }.navigationTitle("Evening reminders").navigationBarTitleDisplayMode(.inline)
            .onChange(of: store.data.reminders) { _, _ in
                store.save()
                Task { await store.scheduleReminders() }
            }
    }
}

// iOS keeps each app's language in the system Settings app (Settings ›
// Somnia REST › Language); an app cannot switch it for itself. This page says
// so and opens that page directly.
private struct LanguageSettings: View {
    @Environment(\.palette) private var p
    var body: some View {
        Page {
            PageTitle("Choose the app’s language.")
            Card {
                ValueRow { Text("Current language") } value: { Text(verbatim: Copy.languageName).foregroundStyle(p.secondary) }
                Text("Somnia REST comes in English and Simplified Chinese. Other languages show English.").font(.footnote)
            }
            Button("Open iPhone Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }.buttonStyle(PrimaryButton())
            Text("In Settings, tap Language and pick one. iOS restarts Somnia REST to apply it; your plans and history stay.").font(.footnote)
            NoteCard(icon: .info, "No Language option there? It appears once your iPhone has a second language, added in Settings › General › Language & Region.")
        }.navigationTitle("Language").navigationBarTitleDisplayMode(.inline)
    }
}

private struct SystemPermissionSettings: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.palette) private var p
    var body: some View {
        Page {
            Card {
                Label { Text("Screen Time") } icon: { Icon(.shield) }.font(.headline)
                Text(store.authorized ? "Access is enabled." : "Access is not enabled. App blocking is off.")
                Button(store.authorizationInProgress ? "Requesting access…" : "Review Screen Time access") { Task { await store.chooseProtectedApps() } }
                    .buttonStyle(QuietButton()).disabled(store.active != nil || store.authorizationInProgress)
                Text("You can also review access under Screen Time in iPhone Settings.").font(.footnote)
            }
            Card {
                Label { Text("Calendar") } icon: { Icon(.calendar) }.font(.headline)
                Text("Optional. Somnia uses event start times from one calendar you choose. Event titles and details are not saved.")
                NavigationLink { CalendarChoiceView() } label: {
                    HStack {
                        ValueRow { Text("Planning calendar") } value: { (store.planningCalendar.map { Text(verbatim: $0.title) } ?? Text("Not chosen")).foregroundStyle(p.secondary) }
                        Icon(.chev, size: 18).foregroundStyle(p.secondary)
                    }.frame(minHeight: 44).contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityElement(children: .combine)
                Button("Open app settings") { Task { await store.openPermissionSettings(.calendar, resumeRequest: false) } }.buttonStyle(QuietButton())
            }
            Card {
                Label { Text("Notifications") } icon: { Icon(.bell) }.font(.headline)
                Text("Allow evening reminders in your iPhone’s notification settings.")
                Button("Open notification settings") { Task { await store.openPermissionSettings(.notifications, resumeRequest: false) } }.buttonStyle(QuietButton())
            }
        }.navigationTitle("System permissions").navigationBarTitleDisplayMode(.inline)
    }
}

// One calendar on the free plan. The plan sheet presents this without its own
// alerts (it already hosts the calendar alerts); Settings pushes it with them.
struct CalendarChoiceView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.palette) private var p
    var showsAlerts = true
    var onChoose: () -> Void = {}
    @State private var calendars: [EKCalendar] = []
    @State private var loaded = false
    @State private var allowed = false
    var body: some View {
        Page {
            PageTitle("Choose one calendar to plan from.")
            Text("Somnia uses the start time of the first timed event in this calendar. Event titles and details are not saved.").font(.footnote)
            if loaded && !allowed {
                Card {
                    Text("Calendar access is off. Quick Set still works without it.")
                    Button("Allow calendar access") { Task { await load() } }.buttonStyle(QuietButton())
                }
            } else if loaded && calendars.isEmpty {
                Card { Text("No calendars were found on this iPhone. Quick Set still works without one.") }
            } else if !calendars.isEmpty {
                Card {
                    ForEach(calendars, id: \.calendarIdentifier) { calendar in
                        let selected = calendar.calendarIdentifier == store.data.calendarID
                        Button {
                            store.chooseCalendar(calendar)
                            onChoose()
                            dismiss()
                        } label: {
                            HStack(spacing: 14) {
                                Circle().fill(Color(cgColor: calendar.cgColor)).frame(width: 12, height: 12).accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(calendar.title)
                                    Text(calendar.source.title).font(.caption).foregroundStyle(p.secondary)
                                }.frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
                                // Trailing, as in the prototype's calendar list (frame 13).
                                SelectionTick(selected: selected)
                            }.frame(minHeight: 44).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityElement(children: .combine).accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }.navigationTitle("Planning calendar").navigationBarTitleDisplayMode(.inline)
            .modifier(PermissionAlerts(calendarOnly: true, enabled: showsAlerts))
            .task { await load() }
    }
    private func load() async {
        allowed = await store.calendarAccess()
        calendars = allowed ? store.eventCalendars : []
        loaded = true
    }
}

private struct PrivacySettings: View {
    @EnvironmentObject var store: AppStore
    private var versionLine: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "–", build = info?["CFBundleVersion"] as? String ?? "–"
        return String(localized: "Somnia REST · Version \(version) (\(build))")
    }
    @State private var erase = false
    @State private var exportURL: URL?
    var body: some View {
        Page {
            PageTitle("Your data stays here.")
            Card {
                Text("There is no account, analytics SDK or server. Plans and session history are stored on this iPhone. App choices are private Screen Time tokens.")
                Text("Calendar access is optional. Only event start times from the one calendar you choose are used for planning. Somnia does not set an alarm or measure sleep.")
            }
            Card {
                Text("Your records").font(.headline)
                Button("Prepare data export") { exportURL = store.export() }.buttonStyle(QuietButton())
                if let exportURL { ShareLink("Share JSON export", item: exportURL).buttonStyle(QuietButton()) }
                Button("Clear local data") { erase = true }.buttonStyle(QuietButton(destructive: true))
            }
            Text(versionLine).font(.footnote)
        }.navigationTitle("Privacy & data").navigationBarTitleDisplayMode(.inline)
            .confirmationDialog("Clear all local plans and history?", isPresented: $erase, titleVisibility: .visible) {
                Button("Clear data and stop protection", role: .destructive) { store.erase(); exportURL = nil }
            } message: { Text("This cannot be undone. Any active REST session will end.") }
    }
}

private struct WeekdaySettings: View {
    @EnvironmentObject var store: AppStore
    private var weekdays: [Int] { store.data.rememberedTimes.keys.compactMap(Int.init).filter { (1...7).contains($0) }.sorted() }
    var body: some View {
        Page {
            PageTitle("A head start for your next plan.")
            Text("These are the first-commitment times saved in Quick Set. Changes apply the next time you plan that weekday.").font(.footnote)
            if weekdays.isEmpty {
                Text("No saved weekdays. Turn on “Remember for …” when you plan a night to save one.").font(.footnote)
            }
            ForEach(weekdays, id: \.self) { day in
                Card {
                    DatePicker(Copy.weekday(day), selection: timeBinding(day), displayedComponents: .hourAndMinute)
                    // A saved time could be edited but never removed.
                    Button("Forget \(Copy.weekday(day))") {
                        store.data.rememberedTimes[String(day)] = nil
                        store.save()
                    }.buttonStyle(QuietButton())
                }
            }
        }.navigationTitle("Saved weekdays").navigationBarTitleDisplayMode(.inline)
    }
    private func timeBinding(_ day: Int) -> Binding<Date> {
        Binding(get: {
            let minutes = store.data.rememberedTimes[String(day)] ?? 510
            return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
        }, set: { date in
            let calendar = Calendar.current
            store.data.rememberedTimes[String(day)] = calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
            store.save()
        })
    }
}
