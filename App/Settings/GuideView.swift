import SwiftUI

struct GuideView: View {
    var body: some View {
        ThemedList {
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
                Text("guide.references.boundary")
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
                Text("guide.bmr.body")
                Text("guide.bmr.equations")
                Text("guide.bmr.limits")
            } header: {
                SectionHeader("bmr.title")
            }
            Section {
                Text("guide.energy.body")
                Text("guide.energy.levels")
                Text("guide.energy.limits")
            } header: {
                SectionHeader("energy.title")
            }
            Section {
                source("guide.sources.jasso", "https://www.jasso.or.jp/data/magazine/pdf/chart_A.pdf")
                source("guide.sources.who", "https://www.who.int/data/nutrition/nlis/info/malnutrition-in-women")
                source(
                    "guide.sources.whoTable",
                    "https://iris.who.int/server/api/core/bitstreams/6c8852f7-9e0c-4252-bb0c-c9724411f878/content"
                )
                source("guide.sources.ganpule", "https://www.jstage.jst.go.jp/article/jnsv/57/3/57_3_224/_article")
                source("guide.sources.energy", "https://www.mhlw.go.jp/content/10904750/001316461.pdf")
                source("guide.sources.mifflin", "https://pubmed.ncbi.nlm.nih.gov/2305711/")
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
        ThemedList {
            Section {
                Text("privacy.processing")
                Text("privacy.storage")
                Text("privacy.preferences")
                Text("privacy.backup")
            } header: {
                SectionHeader("privacy.storage.title")
            }
            Section {
                Text("privacy.sharing")
                Text("privacy.image")
                Text("privacy.csv")
            } header: {
                SectionHeader("privacy.sharing.title")
            }
            Section {
                Text("privacy.reset")
                Text("privacy.history")
                Text("privacy.profile")
            } header: {
                SectionHeader("privacy.deletion.title")
            }
            if let url = URL(string: "https://github.com/fluxrozin/irohakari/blob/main/docs/privacy-policy.md") {
                Link("privacy.policy", destination: url)
            }
        }
        .navigationTitle("privacy.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}
