import SwiftUI
import EventKit

struct TodayView: View {
    @EnvironmentObject var store: AppStore
    @State private var planning = false
    @State private var endConfirmation = false
    // One primary action that says what tapping will actually do: without
    // Screen Time, Begin requests it; without apps, Begin opens the picker.
    private var beginTitle: LocalizedStringResource {
        if store.authorizationInProgress { return "Requesting access…" }
        if !store.authorized { return "Enable Screen Time to begin" }
        if store.selection.applicationTokens.isEmpty { return "Choose apps to begin" }
        return "Begin REST Mode now"
    }
    var body: some View {
        Page {
            if let session = store.active {
                Heading(eyebrow: "Rest mode", title: "The day can wait.", subtitle: store.data.tone.message)
                MoonArt(scene: .rest)
                Card {
                    // The timeline wraps the whole stack: as a separate, usually
                    // empty child it still took a spacing slot and padded the card.
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        VStack(alignment: .leading, spacing: 18) {
                            Label { Text("Selected apps are protected") } icon: { Icon(.lock) }
                            ValueRow { Text("Until morning") } value: { Text(session.plan.wake, style: .time).monospacedDigit() }
                            if let until = Protection.accessUntil, until > context.date {
                                Text("Temporary access ends \(Copy.time(until))").font(.footnote)
                            }
                        }
                    }
                }
                // Escape hatches, not the goal of this screen: no accent fill, no red (DESIGN.md §2, §5).
                Button("I need an app right now") { store.showAccessRequest = true }.buttonStyle(SecondaryButton())
                Text("Apps you haven’t selected remain available.").font(.footnote)
                Button("End session") { endConfirmation = true }.buttonStyle(QuietButton(muted: true))
            } else if let plan = store.data.plan {
                Heading(eyebrow: "Tonight, planned", title: "A softer landing.", subtitle: "Your first commitment shapes tonight’s stopping point.")
                Card {
                    MoonArt(scene: .planned)
                    Text("REST DEADLINE · \(Int(plan.routine.windDown)) MIN TO WIND DOWN").font(.caption).eyebrowCaps(2)
                    DeadlineText(date: plan.deadline)
                    PlanTimeline(plan: plan, showsDeadline: false)
                }
                if plan.deadline < Date() { Text("Your deadline has passed. You can begin now or adjust your plan.").font(.footnote) }
                Button { store.begin() } label: { Text(beginTitle) }.buttonStyle(PrimaryButton()).disabled(store.authorizationInProgress)
                Button("Adjust tonight") { planning = true }.buttonStyle(QuietButton())
                Text(store.authorized
                     ? "REST Mode starts when you tap Begin. Your iPhone alarm is managed separately."
                     : "App blocking is off until Screen Time is enabled. Your plan and reminders still work.").font(.footnote)
            } else {
                MoonArt()
                Heading(eyebrow: "Make room for tomorrow", title: "What does tomorrow\nhave in store?", subtitle: "One time to start with. A whole evening you don’t have to work out.")
                Card { Label { Text("Work backwards, rest easier") } icon: { Icon(.clock) }; Text("Your first commitment → wake-up → bedtime → your REST deadline.").lineSpacing(5) }
                Button("Plan tonight") { planning = true }.buttonStyle(PrimaryButton())
                Text("A plan for your phone, not a measure of your sleep.").font(.footnote)
            }
            if !store.authorized && store.active == nil && store.data.plan == nil { Card { Label { Text("Planning only") } icon: { Icon(.info) }; Text("Enable Screen Time to protect selected apps. Blocking is currently off.").font(.footnote); Button("Enable Screen Time") { Task { await store.chooseProtectedApps() } }.buttonStyle(SecondaryButton()).disabled(store.authorizationInProgress) } }
        }.untitledBar("Tonight")
            .sheet(isPresented: $planning) { NavigationStack { PlanEditor() } }
            // The widget's "Plan tonight" link, whether the app was running or not.
            .onChange(of: store.planRequested, initial: true) { _, requested in
                guard requested else { return }
                store.planRequested = false
                planning = true
            }
            .confirmationDialog("End REST Mode now?", isPresented: $endConfirmation, titleVisibility: .visible) { Button("End session and restore access") { store.end() }; Button("Keep resting", role: .cancel) {} } message: { Text("This night will be recorded as ended before morning.") }
            .task { while !Task.isCancelled { try? await Task.sleep(for: .seconds(15)); if !Task.isCancelled { store.refresh() } } }
    }
}
struct PlanEditor: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var commitment = Date()
    @State private var routine = Routine()
    @State private var source = "Quick Set"
    @State private var remember = false
    @State private var loading = false
    @State private var readAfterChoice = false
    @Environment(\.scenePhase) private var scenePhase
    var plan: NightPlan { .init(commitment: commitment, routine: routine, source: source) }
    func readCalendar() {
        loading = true
        Task { if let date = await store.firstCalendarTime() { commitment = date; source = "Calendar" }; loading = false }
    }
    var body: some View {
        Page {
            Heading(eyebrow: "Plan tonight", title: "Tomorrow’s first thing.", subtitle: "When do you need to be there?")
            Card {
                Text("First commitment").fontWeight(.medium)
                DatePicker("First commitment", selection: Binding(
                    get: { commitment },
                    set: { commitment = $0; source = "Quick Set" }
                ), in: Date()...Planning.latestCommitment().addingTimeInterval(-60), displayedComponents: [.date, .hourAndMinute]).labelsHidden()
                Button { readCalendar() } label: {
                    Label { Text(loading ? "Reading calendar…" : "Use \(Copy.weekday(Calendar.current.component(.weekday, from: Planning.commitmentDay())))’s first calendar event") } icon: { Icon(.calendar) }
                }.buttonStyle(QuietButton()).disabled(loading)
                if let calendar = store.planningCalendar {
                    Button("From “\(calendar.title)” · Change calendar") { store.calendarChoiceRequested = true }
                        .buttonStyle(QuietButton()).font(.footnote).disabled(loading)
                }
                Text("iOS asks for full calendar access. Somnia uses only event start times from one calendar you choose and does not save event titles or details.").font(.footnote)
                Toggle("Remember for \(Copy.weekday(Calendar.current.component(.weekday, from: commitment)))s", isOn: $remember)
            }
            Card { DisclosureGroup("Adjust your routine") { RoutineEditor(routine: $routine).padding(.top) } }
            Card { Text("YOUR EVENING, WORKED BACKWARDS").font(.caption).eyebrowCaps(1); PlanTimeline(plan: plan) }
            if !plan.isPlannable() {
                // Say why Confirm is unavailable instead of leaving a dimmed button.
                Text(plan.wake <= Date()
                     ? "That wake-up time has already passed. Choose a later first commitment."
                     : "Plan one night at a time. Choose a first commitment no later than \(Copy.day(Planning.commitmentDay())).")
                    .font(.footnote)
            }
            Button("Confirm tonight’s plan") {
                store.confirm(plan, remember: remember)
                if store.error == nil { dismiss() }
            }.buttonStyle(PrimaryButton()).disabled(!plan.isPlannable())
        }.navigationTitle("Tonight").navigationBarTitleDisplayMode(.inline)
            .modifier(PermissionAlerts(calendarOnly: true))
            .modifier(ErrorAlert())
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active, store.pendingSettingsPermission == .calendar else { return }
                store.pendingSettingsPermission = nil
                guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return }
                readCalendar()
            }
            .sheet(isPresented: $store.calendarChoiceRequested, onDismiss: {
                // Read only after the sheet is gone, so a "no events" alert can present.
                if readAfterChoice { readAfterChoice = false; readCalendar() }
            }) {
                NavigationStack {
                    CalendarChoiceView(showsAlerts: false) { readAfterChoice = true }
                        .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { store.calendarChoiceRequested = false } } }
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .onDisappear { store.planEditorOpen = false }
            .onAppear {
                store.planEditorOpen = true
                routine = store.data.routine
                if let existing = store.data.plan { commitment = existing.commitment; routine = existing.routine; source = existing.source }
                else {
                    let calendar = Calendar.current
                    let day = Planning.commitmentDay()
                    let minutes = store.data.rememberedTimes[String(calendar.component(.weekday, from: day))] ?? 510
                    commitment = calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day)!
                }
            }
    }
}
