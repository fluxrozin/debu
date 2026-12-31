import SwiftUI

struct GuideView: View {
    var body: some View {
        List {
            Section("guide.bmi.title") {
                Text("guide.bmi.body")
                Text("guide.bmi.limits")
            }
            Section("guide.standards.title") {
                Text("guide.standards.body")
            }
            Section("guide.references.title") {
                Text("guide.references.body")
                Text("guide.references.nonMedical")
            }
            Section("guide.spec.title") {
                Text("guide.spec.body")
            }
            Section("guide.sources.title") {
                source("guide.sources.jasso", "https://www.jasso.or.jp/data/magazine/pdf/chart_A.pdf")
                source("guide.sources.who", "https://www.who.int/data/nutrition/nlis/info/malnutrition-in-women")
            }
        }
        .navigationTitle("guide.title")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func source(_ title: LocalizedStringKey, _ address: String) -> some View {
        if let url = URL(string: address) {
            Link(title, destination: url)
        }
    }
}

struct PrivacyView: View {
    var body: some View {
        List {
            Text("privacy.processing")
            Text("privacy.storage")
            Text("privacy.backup")
        }
        .navigationTitle("privacy.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}
