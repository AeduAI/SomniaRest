import ManagedSettings
import ManagedSettingsUI
import UIKit

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
    }
}
// DESIGN.md §8: the Shield should read as the user's own decision
// ("You set 11:50 pm for yourself tonight."), not as a block notice. It is a
// night screen, so it always uses the chosen theme's night colours.
final class RestShield: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        let tone = FeedbackTone(rawValue: Protection.defaults.string(forKey: "tone") ?? "") ?? .supportive
        let colors = (AppTheme(rawValue: Protection.defaults.string(forKey: "theme") ?? "") ?? .dusk).night
        let accent = UIColor(hex: colors.accent), secondary = UIColor(hex: colors.secondary)
        let title = Protection.deadline.map { String(localized: "You set \(Copy.time($0)) for yourself tonight.") } ?? String(localized: "You made room for rest.")
        return ShieldConfiguration(
            backgroundBlurStyle: .none,
            backgroundColor: UIColor(hex: colors.background),
            // The solid crescent of the design's Shield artwork (prototype frame 09).
            // Tinted explicitly: a template symbol is not guaranteed to pick up a colour on this background.
            icon: UIImage(systemName: "moon.fill")?.withTintColor(accent, renderingMode: .alwaysOriginal),
            title: .init(text: title, color: UIColor(hex: colors.text)),
            subtitle: .init(text: String(localized: "\(String(localized: tone.message)) Open Somnia if you need temporary access."), color: secondary),
            primaryButtonLabel: .init(text: String(localized: "Close app"), color: UIColor(hex: colors.onAccent)),
            primaryButtonBackgroundColor: accent,
            secondaryButtonLabel: .init(text: String(localized: "I need this right now"), color: secondary))
    }
}
