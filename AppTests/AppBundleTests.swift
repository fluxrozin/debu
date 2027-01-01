import BodyMetrics
import Foundation
import Testing

@testable import DEBU

@Suite struct AppBundleTests {
    @Test func displayName() {
        #expect(Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String == "DEBU")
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
