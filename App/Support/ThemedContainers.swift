import SwiftUI

/// A `Form` on the same page and card colors as the dashboard.
struct ThemedForm<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        Form {
            Group { content }
                .listRowBackground(Theme.card)
        }
        .pageBackground()
    }
}

/// A `List` on the same page and card colors as the dashboard.
struct ThemedList<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        List {
            Group { content }
                .listRowBackground(Theme.card)
        }
        .pageBackground()
    }
}

extension View {
    fileprivate func pageBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Theme.background)
    }
}
