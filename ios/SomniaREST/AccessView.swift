import ManagedSettings
import SwiftUI
import FamilyControls

struct AccessView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.scenePhase) var phase
    @State private var token: ApplicationToken?
    @State private var reason = AccessReason.message
    @State private var customReason = ""
    @State private var remaining = 15
    @State private var waiting = false
    @State private var task: Task<Void, Never>?
    @Environment(\.palette) private var p
    // What is saved: a preset reason's raw value, or the user's own note.
    private var savedReason: String { reason == .other ? customReason : reason.rawValue }
    // What is shown back to the user, in their language.
    // Non-optional, so the String Catalog extraction sees both literals (in
    // the optional `subtitle:` position it only picked up the first).
    private var subtitle: LocalizedStringResource {
        waiting ? "Nothing to earn here. When the pause ends, you choose." : "No judgment. A moment to choose, then 15 minutes for one app."
    }
    private var shownReason: String { reason == .other ? customReason : String(localized: reason.title) }
    var body: some View {
        Page {
            Heading(eyebrow: "Temporary access", title: waiting ? "Take a small pause." : "What do you need?", subtitle: subtitle)
            if waiting {
                BreathingTimer(remaining: remaining, total: 15)
                NoteCard(icon: .timer, quiet: false, shownReason.isEmpty
                         ? "Then 15 minutes for this app. It re-locks on its own."
                         : "Then 15 minutes for this app. It re-locks on its own. Reason saved: \(shownReason).")
                if remaining == 0 { Text("You can continue, or leave it until morning.").frame(maxWidth: .infinity) }
                Button("Allow 15 minutes") {
                    if let token, store.grant(token, reason: savedReason) { dismiss() }
                }.buttonStyle(PrimaryButton()).disabled(remaining > 0 || token == nil)
            } else {
                // One option per protected app; a single app arrives preselected,
                // but stays visible so it is clear what will open.
                if !store.selection.applicationTokens.isEmpty {
                    Text("Choose one protected app").font(.headline)
                    VStack(spacing: 10) {
                        ForEach(Array(store.selection.applicationTokens), id: \.self) { item in
                            Button { token = item } label: {
                                OptionCard(selected: token == item, padding: 12) {
                                    HStack(spacing: 12) { SelectionTick(selected: token == item); Label(item) }
                                }
                            }.buttonStyle(.plain)
                            // The app's own name, read by VoiceOver from the system label, identifies the row.
                            .accessibilityElement(children: .combine).accessibilityAddTraits(token == item ? .isSelected : [])
                        }
                    }
                }
                VStack(spacing: 10) {
                    ForEach(AccessReason.allCases) { item in
                        let selected = reason == item
                        Button { reason = item } label: {
                            OptionCard(selected: selected, padding: 12) {
                                HStack(alignment: .top, spacing: 12) {
                                    SelectionTick(selected: selected, mark: item == .other ? .pen : .check)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.title)
                                        // The honest answer is recorded like any other (PRD US3).
                                        if selected && item == .scroll {
                                            Text("Fair enough. It’s logged the same as any other reason.").font(.footnote).foregroundStyle(p.secondary)
                                        }
                                    }.frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
                                }
                            }
                        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
                    }
                    if reason == .other {
                        // On the theme's surface, not the system's white/black field.
                        TextField("Add a note (optional)", text: $customReason)
                            .padding(.horizontal, 14).frame(minHeight: 44)
                            .background(p.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(p.border, lineWidth: 1))
                    }
                }
                if store.data.accessStreak >= 2 { streakNote(store.data.tone.accessStreakMessage(nights: store.data.accessStreak + 1)) }
                else if store.data.accessRequestsTonight >= 2 { streakNote("You’ve needed a few pauses tonight. You can return to your plan whenever you’re ready.") }
                NoteCard(icon: .timer, quiet: false, "It re-locks on its own 15 minutes after you allow it. Your other selected apps stay protected.")
                Button("Pause for 15 seconds") { startPause() }.buttonStyle(PrimaryButton()).disabled(token == nil)
            }
            // DESIGN.md §2: in the vigil state only the primary button carries full accent.
            Button("Leave it until morning") { dismiss() }.buttonStyle(QuietButton(muted: true))
        }.toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .onAppear {
                if let data = Protection.defaults.data(forKey: "requestedToken"),
                   let requested = try? JSONDecoder().decode(ApplicationToken.self, from: data),
                   store.selection.applicationTokens.contains(requested) { token = requested }
                // With a single protected app there is nothing to choose.
                else if store.selection.applicationTokens.count == 1 { token = store.selection.applicationTokens.first }
                Protection.defaults.removeObject(forKey: "requestedToken")
            }
            .onDisappear { task?.cancel() }
            .onChange(of: phase) { _, value in if value != .active { task?.cancel(); waiting = false; remaining = 15 } }
    }
    // Tone-aware layout of the prototype's streak note (frame 15).
    private func streakNote(_ message: LocalizedStringResource) -> some View {
        let centred = store.data.tone == .supportive
        return Text(message).font(.footnote).foregroundStyle(p.secondary).lineSpacing(centred ? 6 : 3)
            .multilineTextAlignment(centred ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: centred ? .center : .leading)
    }
    func startPause() {
        waiting = true; remaining = 15
        task = Task { @MainActor in
            for count in (0..<15).reversed() {
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                remaining = count
            }
        }
    }
}
