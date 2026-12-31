import SwiftUI

@main
struct DEBUApp: App {
    @State private var model = DashboardModel(settings: SettingsStore())

    var body: some Scene {
        WindowGroup {
            DashboardView(model: model)
        }
    }
}
