import BodyMetrics
import Foundation
import Testing

@testable import Irohakari

@Suite struct AppBundleTests {
    /// The name on the Home Screen and the one inside the app.
    @Test(arguments: [("en", "Irohakari"), ("ja", "いろはかり")])
    func nameIsLocalized(language: String, name: String) throws {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))
        #expect(bundle.localizedString(forKey: "CFBundleDisplayName", value: nil, table: "InfoPlist") == name)
        #expect(bundle.localizedString(forKey: "app.name", value: nil, table: nil) == name)
    }

    @Test(arguments: ["en", "ja"])
    func stringsAreLocalized(language: String) throws {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))
        let key = "disclaimer.bmiOnly"
        #expect(bundle.localizedString(forKey: key, value: nil, table: nil) != key)
    }

    /// Without it, choosing Save Image in the share sheet closes the app.
    @Test(arguments: ["en", "ja"])
    func photoPermissionIsExplained(language: String) throws {
        let key = "NSPhotoLibraryAddUsageDescription"
        #expect(Bundle.main.object(forInfoDictionaryKey: key) != nil)
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))
        #expect(bundle.localizedString(forKey: key, value: nil, table: "InfoPlist") != key)
    }

    @Test func privacyManifestIsBundled() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

    @Test func calculationPackageIsLinked() throws {
        let measurement = try #require(BodyMeasurement(heightCm: 170, weightKg: 65))
        #expect(BMIEngine.band(for: measurement) == .from18_5)
    }
}
