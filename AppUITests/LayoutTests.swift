import XCTest

/// Captures every page for visual review. CI runs it on the smallest and largest iPhone.
@MainActor
final class LayoutTests: XCTestCase {
    private let app = XCUIApplication()
    private let largestText = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
    private let imperial = ["-standard", "who", "-heightUnit", "feetInches", "-weightUnit", "pounds"]

    func testJapanese() { captureDashboard("20-ja", "ja", "ja_JP", ["-standard", "jasso"]) }
    func testEnglish() { captureDashboard("21-en", "en", "en_US", imperial) }
    func testJapaneseLargestText() {
        captureDashboard("22-ja-xxxl", "ja", "ja_JP", ["-standard", "jasso"] + largestText)
    }
    func testEnglishLargestText() { captureDashboard("23-en-xxxl", "en", "en_US", imperial + largestText) }

    private func captureDashboard(_ name: String, _ language: String, _ locale: String, _ extra: [String]) {
        app.launch(language: language, locale: locale, extra: extra)
        let end = app.staticTexts["dashboard.end"]
        for page in 1...15 {
            capture("\(name)-\(String(format: "%02d", page))", app)
            if end.exists && end.isHittable { return }
            app.swipeUp(velocity: .slow)
        }
        XCTFail("The end of the dashboard was not reached")
    }
}
