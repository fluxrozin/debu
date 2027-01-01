import SwiftUI

struct GuideView: View {
    var body: some View {
        List {
            Section {
                Text("guide.bmi.body")
                Text("guide.bmi.limits")
            } header: {
                SectionHeader("guide.bmi.title")
            }
            Section {
                Text("guide.standards.body")
            } header: {
                SectionHeader("guide.standards.title")
            }
            Section {
                Text("guide.references.body")
                Text("guide.references.nonMedical")
                Text("guide.references.best")
            } header: {
                SectionHeader("guide.references.title")
            }
            Section {
                Text("guide.spec.body")
            } header: {
                SectionHeader("guide.spec.title")
            }
            Section {
                source("guide.sources.jasso", "https://www.jasso.or.jp/data/magazine/pdf/chart_A.pdf")
                source("guide.sources.who", "https://www.who.int/data/nutrition/nlis/info/malnutrition-in-women")
                source(
                    "guide.sources.whoTable",
                    "https://iris.who.int/server/api/core/bitstreams/6c8852f7-9e0c-4252-bb0c-c9724411f878/content"
                )
            } header: {
                SectionHeader("guide.sources.title")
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
            if let url = URL(string: "https://github.com/fluxrozin/debu/blob/main/docs/privacy-policy.md") {
                Link("privacy.policy", destination: url)
            }
        }
        .navigationTitle("privacy.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}
