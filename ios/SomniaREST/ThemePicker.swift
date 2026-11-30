import SwiftUI

// The four themes, each with its app icon and a day/night swatch. Selecting
// one re-themes the app at once; onboarding and Settings commit the matching
// app icon when the user moves on.
struct ThemePicker: View {
    @Binding var selection: AppTheme
    var body: some View {
        VStack(spacing: 14) {
            ForEach(AppTheme.allCases) { theme in
                Button { selection = theme } label: { ThemeRow(theme: theme, selected: selection == theme) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(selection == theme ? .isSelected : [])
            }
        }
    }
}
private struct ThemeRow: View {
    let theme: AppTheme
    let selected: Bool
    @Environment(\.palette) private var p
    @Environment(\.dynamicTypeSize) private var size
    var body: some View {
        let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 16))
        layout {
            // The icon this theme installs, with the Home Screen corner radius.
            ThemeIconArt(theme: theme).frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 13.5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13.5, style: .continuous).stroke(p.border, lineWidth: 0.5))
            VStack(alignment: .leading, spacing: 6) {
                Text(theme.name).font(.headline)
                Text(theme.summary).font(.footnote).foregroundStyle(p.secondary).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) { swatch(theme.day, "Day"); swatch(theme.night, "Night") }.padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
            SelectionTick(selected: selected)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(selected ? p.raised : p.surface, in: RoundedRectangle(cornerRadius: 22))
        .modifier(SelectedOutline(selected: selected))
        .contentShape(RoundedRectangle(cornerRadius: 22))
    }
    // A miniature of the theme's background with its accent and text colours.
    private func swatch(_ colors: ThemeColors, _ label: LocalizedStringResource) -> some View {
        HStack(spacing: 5) {
            Circle().fill(Color(hex: colors.accent)).frame(width: 7, height: 7)
            Text(label).font(.caption2.weight(.medium)).foregroundStyle(Color(hex: colors.text))
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(Color(hex: colors.background), in: Capsule())
        .overlay(Capsule().stroke(Color(hex: colors.border), lineWidth: 0.5))
        .accessibilityHidden(true)
    }
}
struct ThemeSettings: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Page {
            PageTitle("A look for your nights.")
            Text("Your app icon, widgets and the screen you see when an app is protected all follow your theme. REST Mode is always dark.").font(.footnote)
            ThemePicker(selection: Binding(get: { store.data.theme }, set: { store.data.theme = $0; store.save() }))
            Text("iOS confirms an app icon change with a short message. It appears once you leave this page.").font(.footnote)
        }.navigationTitle("Theme").navigationBarTitleDisplayMode(.inline)
            // Browse freely; the icon changes once, on the way out.
            .onDisappear { Task { await store.applyAppIcon() } }
    }
}
