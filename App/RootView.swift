import SwiftUI

struct RootView: View {
    let model: DashboardModel
    let history: HistoryStore

    var body: some View {
        TabView {
            Tab("tab.calculator", systemImage: "gauge.with.needle") {
                DashboardView(model: model, history: history)
            }
            Tab("tab.history", systemImage: "chart.xyaxis.line") {
                HistoryView(model: model, history: history)
            }
        }
        .preferredColorScheme(model.settings.appearance.colorScheme)
    }
}
