import XCTest

@MainActor
final class InputFlowTests: XCTestCase {
    private let app = XCUIApplication()
    private let japanese = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]

    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// First launch to relaunch, the way a new user goes through the app.
    func testInputFlow() {
        app.launchArguments = ["--erase-saved-data"] + japanese
        app.launch()

        let accept = app.alerts.buttons["確認しました"]
        XCTAssertTrue(accept.waitForExistence(timeout: 30))
        capture("01-notice")
        accept.tap()

        XCTAssertEqual(element("input.centimeters").label, "身長、cm")
        type("170", into: "input.centimeters")
        type("65", into: "input.weight")
        capture("02-typing")
        app.toolbars.buttons["完了"].firstMatch.tap()
        waitForGauge(containing: ["22.5", "普通体重", "日本肥満学会基準"])
        XCTAssertTrue(element("spec").label.contains("105"))

        app.segmentedControls.buttons["WHO"].tap()
        waitForGauge(containing: ["22.5", "普通体重", "WHO国際基準"])
        capture("03-result")

        app.swipeUp()
        capture("04-comparison")
        // VoiceOver reads the row in this order.
        let row = element("reference.normalUpperBoundary").label
        XCTAssertNotNil(row.range(of: "普通体重の上限境界.*医学的境界.*72\\.3 kg.*BMI 25\\.0", options: .regularExpression), row)
        app.swipeUp()
        capture("05-classification")

        app.terminate()
        app.launchArguments = japanese
        app.launch()
        waitForGauge(containing: ["22.5", "普通体重", "WHO国際基準"])
        XCTAssertFalse(app.alerts.firstMatch.exists)
    }

    func testImperialFieldsAreVisible() {
        launchWithSample(["-heightUnit", "feetInches", "-weightUnit", "pounds"])
        for (identifier, value) in [("input.feet", "5"), ("input.inches", "6.9"), ("input.weight", "143.3")] {
            let field = app.textFields[identifier]
            XCTAssertEqual(field.value as? String, value)
            XCTAssertGreaterThan(field.frame.width, CGFloat(value.count) * 10, identifier)
        }
        capture("10-imperial")
    }

    func testSettingsAndGuideThenReset() {
        // Repeated because resetting after closing Settings once failed on a slow CI machine.
        for _ in 1...2 {
            launchWithSample()
            visitSettingsAndGuide()
            reset()
        }
    }

    func testReset() {
        launchWithSample()
        reset()
    }

    func testBestWeight() {
        launchWithSample(["--erase-saved-data"])
        let row = app.buttons["reference.best"]
        for _ in 1...3 where !row.isHittable { app.swipeUp(velocity: .slow) }
        XCTAssertEqual(row.label, "自分のベスト体重を設定")
        row.tap()
        let save = app.buttons["保存"]
        XCTAssertTrue(save.waitForExistence(timeout: 10))
        XCTAssertFalse(save.isEnabled)
        type("21", into: "bestWeight.bmi")
        XCTAssertEqual(app.textFields["bestWeight.weight"].value as? String, "60.7")
        capture("11-best-weight")
        save.tap()
        XCTAssertTrue(save.waitForNonExistence(timeout: 10))
        XCTAssertNotNil(
            row.label.range(of: "自分のベスト体重.*自分で決めた値・普通体重.*60\\.7 kg.*BMI 21\\.0", options: .regularExpression),
            row.label
        )
        capture("12-best-weight-row")
        let rows = ["normalUpperBoundary", "current", "standard", "best", "beauty"].map { element("reference.\($0)").frame.minY }
        XCTAssertEqual(rows, rows.sorted())

        row.tap()
        let delete = app.buttons["自分のベスト体重を削除"]
        XCTAssertTrue(delete.waitForExistence(timeout: 10))
        delete.tap()
        XCTAssertTrue(delete.waitForNonExistence(timeout: 10))
        XCTAssertEqual(row.label, "自分のベスト体重を設定")
    }

    private func visitSettingsAndGuide() {
        app.buttons["設定"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 10))
        capture("06-settings")
        // The dashboard behind the sheet has a button with the same name.
        app.collectionViews.buttons["指標の説明"].tap()
        XCTAssertTrue(app.navigationBars["指標の説明"].waitForExistence(timeout: 10))
        capture("07-guide")
        app.navigationBars["指標の説明"].buttons.firstMatch.tap()
        app.navigationBars["設定"].buttons["完了"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForNonExistence(timeout: 10))
    }

    private func reset() {
        app.buttons["入力値をリセット"].tap()
        let clear = app.alerts.buttons["消去"]
        XCTAssertTrue(clear.waitForExistence(timeout: 10))
        capture("08-reset")
        clear.tap()
        XCTAssertTrue(clear.waitForNonExistence(timeout: 30))
        capture("09-cleared")
        waitForGauge(containing: ["BMI未計算"])
    }

    private func launchWithSample(_ extra: [String] = []) {
        app.launchArguments = japanese + [
            "-hasSeenNotice", "YES", "-standard", "jasso", "-heightCm", "170", "-weightKg", "65",
        ] + extra
        app.launch()
        waitForGauge(containing: ["22.5"])
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func type(_ text: String, into identifier: String) {
        let field = app.textFields[identifier]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText(text)
    }

    private func waitForGauge(containing parts: [String]) {
        let predicate = NSCompoundPredicate(
            andPredicateWithSubpredicates: [NSPredicate(format: "identifier == 'gauge'")]
                + parts.map { NSPredicate(format: "label CONTAINS %@", $0) }
        )
        let gauge = app.descendants(matching: .any).matching(predicate).firstMatch
        XCTAssertTrue(gauge.waitForExistence(timeout: 60), element("gauge").label)
    }

    private func capture(_ name: String) {
        capture(name, app)
    }
}
