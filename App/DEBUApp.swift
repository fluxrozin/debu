import SwiftUI

@main
struct DEBUApp: App {
    @State private var model: DashboardModel

    init() {
        #if DEBUG
            // Lets UI tests start from a true first launch.
            if ProcessInfo.processInfo.arguments.contains("--erase-saved-data"),
                let domain = Bundle.main.bundleIdentifier
            {
                UserDefaults.standard.removePersistentDomain(forName: domain)
            }
        #endif
        _model = State(initialValue: DashboardModel(settings: SettingsStore()))
    }

    var body: some Scene {
        WindowGroup {
            DashboardView(model: model)
        }
    }
}
