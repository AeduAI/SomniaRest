import Foundation
import ManagedSettings

final class RestShieldAction: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed: completionHandler(.close)
        case .secondaryButtonPressed:
            Protection.defaults.set(true, forKey: "accessRequested")
            Protection.defaults.set(try? JSONEncoder().encode(application), forKey: "requestedToken")
            if #available(iOS 26.5, *) { completionHandler(.openParentalControlsApp) }
            else { completionHandler(.defer) }
        default: completionHandler(.close)
        }
    }
}
