import SwiftUI
import FamilyControls

@main struct SomniaApp: App {
    @StateObject private var store = AppStore()
    var body: some Scene { WindowGroup { RootView().environmentObject(store).environment(\.locale, Copy.locale) } }
}
struct RootView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.colorScheme) var scheme
    @Environment(\.scenePhase) var scenePhase
    var body: some View {
        let dark = store.active != nil || scheme == .dark
        let palette = Palette(theme: store.data.theme, dark: dark, vigil: store.active != nil)
        Group {
            if store.data.onboardingComplete {
                // Bound to the store so a widget link can bring Tonight forward.
                TabView(selection: $store.tab) {
                    // The prototype's own tab icons (i-moon, i-chart, i-gear), as templates.
                    NavigationStack { TodayView() }.tabItem { Label { Text("Tonight") } icon: { Image(uiImage: Icon.tabImage(.moon)) } }.tag(AppTab.tonight)
                    NavigationStack { ProgressScreen() }.tabItem { Label { Text("Progress") } icon: { Image(uiImage: Icon.tabImage(.chart)) } }.tag(AppTab.progress)
                    NavigationStack { SettingsScreen() }.tabItem { Label { Text("Settings") } icon: { Image(uiImage: Icon.tabImage(.gear)) } }.tag(AppTab.settings)
                }
            } else { OnboardingView() }
        }
        .environment(\.palette, palette).tint(palette.accent)
        .disclosureGroupStyle(ChevronDisclosureStyle())
        .preferredColorScheme(store.active != nil ? .dark : nil)
        .modifier(ErrorAlert(enabled: !store.showAccessRequest && !store.planEditorOpen))
        .modifier(PermissionAlerts())
        .familyActivityPicker(isPresented: $store.showAppPicker, selection: $store.selection)
        // Presented from the root, not from Tonight: arriving from the Shield
        // must open this whichever tab was last selected, and a sheet owned by
        // an unselected tab may never present.
        .sheet(isPresented: $store.showAccessRequest) {
            NavigationStack { AccessView() }.environment(\.palette, palette).tint(palette.accent).preferredColorScheme(.dark)
                .modifier(ErrorAlert())
        }
        .onOpenURL { store.open($0) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await store.resumePermissionNavigation() } }
        }
    }
}
