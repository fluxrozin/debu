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

    func testMetabolism() {
        captureDashboard("31-ja-metabolism", "ja", "ja_JP", ["-standard", "jasso"], section: "metabolism")
    }
    func testMetabolismLargestText() {
        captureDashboard(
            "32-ja-xxxl-metabolism", "ja", "ja_JP", ["-standard", "jasso"] + largestText, section: "metabolism")
    }
    func testEnglishMetabolismLargestText() {
        captureDashboard("33-en-xxxl-metabolism", "en", "en_US", imperial + largestText, section: "metabolism")
    }

    func testEnglishSettingsLargestText() {
        app.launch(language: "en", locale: "en_US", extra: largestText)
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
        let guide = app.collectionViews.buttons["About these numbers"]
        for page in 1...8 {
            capture("24-en-xxxl-settings-\(page)", app)
            if guide.exists && guide.isHittable { break }
            app.swipeUp(velocity: .slow)
        }
        guide.tap()
        XCTAssertTrue(app.navigationBars["About these numbers"].waitForExistence(timeout: 10))
        for page in 10...39 {
            capture("25-en-xxxl-guide-\(page)", app)
            app.swipeUp(velocity: .slow)
        }
    }

    func testHistory() { captureHistory("26-ja-history", "ja", "ja_JP", "履歴", "記録を追加") }
    func testEnglishHistoryDark() {
        captureHistory("27-en-history", "en", "en_US", "History", "Add record", imperial + ["-appearance", "dark"])
    }
    func testEnglishHistoryLargestText() {
        captureHistory("28-en-xxxl-history", "en", "en_US", "History", "Add record", imperial + largestText)
    }

    /// The largest size the chart uses, in the language with the longest dates.
    func testHistoryPeriods() {
        let size = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXXL"]
        app.launch(language: "ja", locale: "ja_JP", extra: ["--sample-history"] + size)
        app.tabBars.buttons["履歴"].tap()
        for (index, period) in ["週", "月", "年", "全期間"].enumerated() {
            let button = app.buttons[period]
            XCTAssertTrue(button.waitForExistence(timeout: 10))
            button.tap()
            capture("38-ja-xxl-period-\(index + 1)", app)
        }
    }

    func testEnglishBestWeightLargestText() {
        app.launch(language: "en", locale: "en_US", extra: largestText)
        let row = app.buttons["reference.best"]
        for _ in 1...30 where !(row.exists && row.isHittable) { app.swipeUp(velocity: .slow) }
        row.tap()
        XCTAssertTrue(app.textFields["bestWeight.weight"].waitForExistence(timeout: 10))
        captureEditor("29-en-xxxl-best-weight")
    }

    func testEnglishShareLargestText() {
        app.launch(language: "en", locale: "en_US", extra: largestText + ["-sharesMeasurements", "YES"])
        app.buttons["Share result"].tap()
        XCTAssertTrue(app.navigationBars["Share result"].waitForExistence(timeout: 10))
        captureEditor("37-en-xxxl-share")
    }

    func testProfile() {
        app.launch(language: "ja", locale: "ja_JP", section: "metabolism")
        let card = app.buttons["bmr"]
        for _ in 1...5 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
        card.tap()
        XCTAssertTrue(app.datePickers.firstMatch.waitForExistence(timeout: 10))
        capture("30-ja-profile", app)
    }

    func testEnglishProfileLargestText() {
        app.launch(language: "en", locale: "en_US", section: "metabolism", extra: largestText)
        let card = app.buttons["bmr"]
        for _ in 1...15 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
        card.tap()
        XCTAssertTrue(app.datePickers.firstMatch.waitForExistence(timeout: 10))
        // From below the date wheels, which would turn instead of scrolling the form.
        captureEditor("30-en-xxxl-profile", from: 0.9)
    }

    private func captureHistory(
        _ name: String, _ language: String, _ locale: String, _ tab: String, _ add: String, _ extra: [String] = []
    ) {
        app.launch(language: language, locale: locale, extra: ["--sample-history"] + extra)
        app.tabBars.buttons[tab].tap()
        XCTAssertTrue(app.navigationBars[tab].waitForExistence(timeout: 10))
        for page in 1...3 {
            capture("\(name)-\(page)", app)
            app.swipeUp(velocity: .slow)
        }
        // A tap while the list was still coasting was once lost on CI.
        sleep(2)
        app.buttons[add].tap()
        XCTAssertTrue(app.navigationBars[add].waitForExistence(timeout: 10))
        captureEditor("\(name)-editor")
    }

    /// Drags above the keyboard, where a normal swipe would start on the keys.
    private func captureEditor(_ name: String, from start: CGFloat = 0.55) {
        for page in 1...5 {
            capture("\(name)-\(page)", app)
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: start))
                .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: start - 0.3)))
        }
    }

    private func captureDashboard(
        _ name: String, _ language: String, _ locale: String, _ extra: [String], section: String = "weight"
    ) {
        app.launch(language: language, locale: locale, section: section, extra: extra)
        let end = app.staticTexts["dashboard.end"]
        for page in 1...35 {
            capture("\(name)-\(String(format: "%02d", page))", app)
            if end.exists && end.isHittable { return }
            app.swipeUp(velocity: .slow)
        }
        XCTFail("The end of the dashboard was not reached")
    }
}
