import XCTest

/// Apple's automated audit: contrast, clipped text, hit areas, Dynamic Type and descriptions.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    private let app = XCUIApplication()

    func testDashboard() throws {
        app.launch(language: "ja", locale: "ja_JP", extra: ["-standard", "jasso"])
        try audit("dashboard top")
        app.swipeUp()
        try audit("dashboard comparison")
        app.swipeUp()
        try audit("dashboard end")
    }

    func testDashboardInEnglish() throws {
        app.launch(language: "en", locale: "en_US", extra: [
            "-standard", "who", "-heightUnit", "feetInches", "-weightUnit", "pounds",
        ])
        try audit("english top")
        app.swipeUp()
        try audit("english comparison")
    }

    func testSettingsAndGuide() throws {
        app.launch(language: "ja", locale: "ja_JP")
        app.buttons["設定"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 10))
        try audit("settings")
        app.collectionViews.buttons["指標の説明"].tap()
        XCTAssertTrue(app.navigationBars["指標の説明"].waitForExistence(timeout: 10))
        try audit("guide")
    }

    private func audit(_ screen: String) throws {
        try app.performAccessibilityAudit { issue in
            let element = issue.element
            XCTFail(
                "AUDIT [\(screen)] \(issue.compactDescription) | \(element?.identifier ?? "-") | "
                    + "\(element?.label ?? "-") | \(element.map { "\($0.frame)" } ?? "-")"
            )
            return true
        }
    }
}
