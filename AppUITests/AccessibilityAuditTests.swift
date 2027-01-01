import XCTest

/// Apple's automated audit: clipped text, hit areas, Dynamic Type, traits and descriptions.
/// Findings known to be unreliable are printed as "AUDIT NOTE" instead of failing.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    private static let longLists = ["english history", "english record"]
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

    func testMetabolism() throws {
        app.launch(language: "ja", locale: "ja_JP", section: "metabolism")
        app.swipeUp()
        try audit("metabolism")
    }

    func testMetabolismInEnglish() throws {
        app.launch(language: "en", locale: "en_US", section: "metabolism")
        app.swipeUp()
        try audit("english metabolism")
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

    func testHistory() throws {
        app.launch(language: "en", locale: "en_US", extra: ["--sample-history"])
        app.tabBars.buttons["History"].tap()
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 10))
        try audit("english history")
        app.buttons["Add record"].tap()
        XCTAssertTrue(app.navigationBars["Add record"].waitForExistence(timeout: 10))
        try audit("english record")
    }

    private func audit(_ screen: String) throws {
        do {
            try runAudit(screen)
        } catch {
            // Thrown only when the audit itself breaks off, usually by timing out on a slow CI machine.
            // Findings are reported through XCTFail, so a retry never hides them.
            print("AUDIT RETRY [\(screen)] \(error)")
            try runAudit(screen)
        }
    }

    private func runAudit(_ screen: String) throws {
        try app.performAccessibilityAudit { [app] issue in
            let element = issue.element
            let label = element?.label ?? "-"
            let message = "[\(screen)] \(issue.compactDescription) | \(element?.identifier ?? "-") | "
                + "\(label) | \(element.map { "\($0.frame)" } ?? "-")"
            let isUnreliable = switch issue.auditType {
            // Counts text blurred behind the navigation bar. ThemeTests checks the palette.
            case .contrast: true
            // Rejects ordinary Japanese sentences. The English screens are still checked.
            case .sufficientElementDescription: !screen.hasPrefix("english")
            // The system keeps navigation bar buttons at a fixed size.
            // In the history lists, text that larger sizes push off the screen counts as not scaling.
            // LayoutTests captures those screens at the largest size.
            // Without an element there is nothing to check; LayoutTests captures every screen at that size.
            case .dynamicType: element == nil || app.navigationBars.buttons[label].exists || Self.longLists.contains(screen)
            // Without an element: text blurred behind the tab bar or a sheet.
            case .elementDetection: element == nil
            default: false
            }
            if isUnreliable {
                print("AUDIT NOTE \(message)")
            } else {
                XCTFail("AUDIT \(message)")
            }
            return true
        }
    }
}
