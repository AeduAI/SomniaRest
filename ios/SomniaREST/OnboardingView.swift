import SwiftUI
import FamilyControls

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.palette) private var p
    @State private var step = 0
    // What an 8:30 start means with the routine as set (prototype frame 02),
    // in the user's own time format.
    private var sample: (start: String, deadline: String) {
        let commitment = Calendar.current.date(bySettingHour: 8, minute: 30, second: 0, of: Planning.commitmentDay()) ?? Date()
        return (Copy.time(commitment), Copy.time(NightPlan(commitment: commitment, routine: store.data.routine).deadline))
    }
    var body: some View {
        Page {
            if step == 0 {
                MoonArt().padding(.top, 35)
                Heading(eyebrow: "Somnia REST", title: "Tomorrow starts\nwith tonight.")
                VStack(alignment: .leading, spacing: 22) {
                    Label { Text("A deadline based on tomorrow") } icon: { Icon(.clock) }
                    Label { Text("A pause before you keep scrolling") } icon: { Icon(.wave) }
                    Label { Text("Progress you can look back on") } icon: { Icon(.chart) }
                }.labelStyle(AlignedLabelStyle(iconColor: p.accent)).padding(.vertical, 16)
                Button { step = 1 } label: { ContinueLabel("Make room for rest") }.buttonStyle(PrimaryButton())
                Text("No account. Saved on this device.").font(.footnote).frame(maxWidth: .infinity)
            } else {
                HStack {
                    Button { step -= 1 } label: { Icon(.back, size: 22).frame(width: 44, height: 44).contentShape(Rectangle()) }
                        .accessibilityLabel("Previous step")
                    Spacer()
                    Text("\(step) OF 4").font(.caption).eyebrowCaps(2)
                }
                if step == 1 {
                    Heading(eyebrow: "Your routine", title: "A night that fits you.", subtitle: "Start with what you need. You can adjust these anytime.")
                    Card { RoutineEditor(routine: $store.data.routine) }
                    NoteCard(icon: .info, Text("With these, a first commitment at \(Text(sample.start).bold()) puts tonight’s deadline at \(Text(sample.deadline).bold()). You can change any of it later."))
                } else if step == 2 {
                    Heading(eyebrow: "Your apps", title: "A little less scrolling.", subtitle: "Choose the individual apps you want to put aside at night.")
                    Card {
                        HStack(spacing: 12) {
                            IconBox(icon: .shield, side: 34)
                            Text("Your choice, your boundary").font(.headline)
                        }
                        Text("Screen Time lets iOS protect the apps you select. Somnia cannot see what you browse.")
                        Button(store.authorizationInProgress ? "Requesting access…" : (store.authorized ? "Choose apps" : "Enable Screen Time")) {
                            Task { await store.chooseProtectedApps() }
                        }.buttonStyle(SecondaryButton()).disabled(store.authorizationInProgress)
                        Text(Copy.appsSelected(store.selection.applicationTokens.count)).font(.footnote)
                    }
                    EssentialsCard()
                } else if step == 3 {
                    Heading(eyebrow: "Your feedback", title: "In your own words.", subtitle: "Same plan. A voice that feels right for you.")
                    ToneOptions(tone: $store.data.tone)
                    NoteCard(icon: .info, "Tone only changes wording. It never changes what’s restricted, and it’s never used to judge you.")
                }
                if step == 4 {
                    Heading(eyebrow: "Your theme", title: "A look for your nights.", subtitle: "Your app icon and widgets follow it too. You can change it anytime in Settings.")
                    ThemePicker(selection: $store.data.theme)
                }
                Button {
                    if step < 4 { step += 1 } else {
                        store.data.onboardingComplete = true
                        // The icon changes once, for the theme the user settled on.
                        Task { await store.applyAppIcon() }
                    }
                    store.save()
                } label: {
                    if step == 4 { Text("Ready for tonight") }
                    else { ContinueLabel(step == 2 && !store.authorized ? "Continue with planning only" : "Continue") }
                }.buttonStyle(PrimaryButton())
            }
        }
    }
}
// The prototype's essentials card (frame 03), with the app's honest wording:
// Screen Time only restricts what is selected, so these stay open as long as
// they are left out of the selection.
struct EssentialsCard: View {
    @Environment(\.palette) private var p
    var body: some View {
        Card {
            Label { Text("Leave essentials out").font(.headline) } icon: { Icon(.lock).foregroundStyle(p.accent) }
            HStack(spacing: 18) {
                ForEach([IconName.phone, .alarm, .msg, .map, .transit, .id], id: \.self) { Icon($0) }
            }.foregroundStyle(p.secondary)
            Text("Keep Phone, alarms, Messages, Maps, transit and campus authentication out of your selection and they stay open. Category and website selections are not applied.")
                .font(.footnote).foregroundStyle(p.secondary)
        }
    }
}
