import SwiftUI

@main
struct IrohakariApp: App {
    @State private var model: DashboardModel
    @State private var history: HistoryStore

    init() {
        #if DEBUG
            // Lets UI tests start from a true first launch.
            if ProcessInfo.processInfo.arguments.contains("--erase-saved-data"),
                let domain = Bundle.main.bundleIdentifier
            {
                UserDefaults.standard.removePersistentDomain(forName: domain)
                try? HistoryStore.standardFile.delete()
            }
            let usesSample = ProcessInfo.processInfo.arguments.contains("--sample-history")
            _history = State(initialValue: usesSample ? .sample() : HistoryStore())
        #else
            _history = State(initialValue: HistoryStore())
        #endif
        _model = State(initialValue: DashboardModel(settings: SettingsStore()))
    }

    var body: some Scene {
        WindowGroup {
            RootView(model: model, history: history)
        }
    }
}
