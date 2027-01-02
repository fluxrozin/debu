import XCTest

/// The manual Screenshots workflow uses its own simulator and made-up records.
@MainActor
final class ScreenshotTests: XCTestCase {
    func testMainScreens() {
        continueAfterFailure = false
        let app = XCUIApplication()
        let options = ["--sample-history", "-standard", "jasso", "-appearance", "system"]
        app.launch(language: "ja", locale: "ja_JP", extra: options)
        capture("01-calculator", app)

        app.buttons["計算結果を共有"].tap()
        XCTAssertTrue(app.images["share.preview"].waitForExistence(timeout: 20))
        capture("02-share", app)
        let share = app.navigationBars["計算結果を共有"]
        share.buttons["閉じる"].tap()
        XCTAssertTrue(share.waitForNonExistence(timeout: 20))

        app.buttons["設定"].tap()
        let settings = app.navigationBars["設定"]
        XCTAssertTrue(settings.waitForExistence(timeout: 20))
        capture("03-settings", app)
        settings.buttons["完了"].tap()
        XCTAssertTrue(settings.waitForNonExistence(timeout: 20))

        app.tabBars.buttons["履歴"].tap()
        XCTAssertTrue(app.navigationBars["履歴"].waitForExistence(timeout: 20))
        capture("04-history", app)

        app.terminate()
        app.launch(language: "ja", locale: "ja_JP", section: "metabolism", extra: options)
        let card = app.buttons["bmr"]
        for _ in 1...15 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
        XCTAssertTrue(card.isHittable)
        capture("05-metabolism", app)
    }
}
