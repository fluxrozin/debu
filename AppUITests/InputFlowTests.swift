import UIKit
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
        let spec = element("spec").label
        XCTAssertTrue(spec.contains("105") && spec.contains("非医学的指標"), spec)
        XCTAssertFalse(spec.contains("身長"), spec)

        app.segmentedControls.buttons["WHO"].tap()
        waitForGauge(containing: ["22.5", "普通体重", "WHO国際基準"])
        capture("03-result")

        app.swipeUp()
        capture("04-comparison")
        // VoiceOver reads the row in this order.
        let row = element("reference.normalUpperBoundary").label
        XCTAssertNotNil(row.range(of: "普通体重の上限境界.*医学的境界.*72\\.3 kg.*BMI 25\\.0", options: .regularExpression), row)
        XCTAssertFalse(row.contains("含まない"), row)
        let lower = element("reference.normalLowerBoundary").label
        XCTAssertTrue(lower.contains("医学的境界") && lower.contains("BMI 18.5"), lower)
        XCTAssertFalse(lower.contains("含む"), lower)
        app.swipeUp()
        capture("05-classification")

        app.terminate()
        app.launchArguments = japanese
        app.launch()
        waitForGauge(containing: ["22.5", "普通体重", "WHO国際基準"])
        XCTAssertFalse(app.alerts.firstMatch.exists)
    }

    func testSwitchingUnitsUpdatesBothFields() {
        launchWithSample(["--erase-saved-data"])
        changeUnits(to: "ft/in · lb")
        for (identifier, value) in [("input.feet", "5"), ("input.inches", "6.9"), ("input.weight", "143.3")] {
            let field = app.textFields[identifier]
            XCTAssertEqual(field.value as? String, value)
            XCTAssertGreaterThan(field.frame.width, CGFloat(value.count) * 10, identifier)
        }
        capture("10-imperial")

        changeUnits(to: "cm · kg")
        XCTAssertEqual(app.textFields["input.centimeters"].value as? String, "170.0")
        XCTAssertEqual(app.textFields["input.weight"].value as? String, "65.0")
    }

    private func changeUnits(to units: String) {
        app.buttons["設定"].tap()
        let settings = app.navigationBars["設定"]
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        choose(units, from: "身長と体重の単位")
        settings.buttons["完了"].tap()
        XCTAssertTrue(settings.waitForNonExistence(timeout: 10))
        waitForGauge(containing: ["22.5"])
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
        for _ in 1...6 where !row.isHittable { app.swipeUp(velocity: .slow) }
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
            row.label.range(of: "自分のベスト体重.*自分で決めた値.*60\\.7 kg.*BMI 21\\.0", options: .regularExpression),
            row.label
        )
        XCTAssertFalse(row.label.contains("普通体重"), row.label)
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

    func testBMR() {
        launchWithSample(["--erase-saved-data"])
        let card = app.buttons["bmr"]
        drag(from: 0.7, to: 0.4)
        app.segmentedControls.buttons["代謝"].tap()
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        XCTAssertFalse(element("reference.standard").exists)
        XCTAssertTrue(card.label.contains("生年月日と性別を設定"), card.label)
        capture("19-bmr-not-set")
        card.tap()
        let save = app.buttons["保存"]
        XCTAssertTrue(save.waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["代謝の計算だけに使い、この端末の中だけに保存します。"].exists)
        choose("男性", from: "性別")
        XCTAssertFalse(save.isEnabled, "The starting date must not be saved by accident")
        let wheels = app.datePickers.pickerWheels
        for (index, value) in ["1985年", "5月", "20日"].enumerated() {
            wheels.element(boundBy: index).adjust(toPickerWheelValue: value)
        }
        capture("19-profile")
        // From below the date wheels, which would turn instead of scrolling the form.
        drag(from: 0.9, to: 0.5)
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "普通")).firstMatch.exists)
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "高い")).firstMatch.tap()
        capture("19-activity")
        save.tap()
        XCTAssertTrue(save.waitForNonExistence(timeout: 10))
        XCTAssertNotNil(
            card.label.range(of: "1,4[0-9]{2}.*kcal/日.*歳・男性.*国立健康・栄養研究所の式", options: .regularExpression), card.label)
        let energy = element("energy")
        XCTAssertNotNil(energy.label.range(of: "2,[0-9]{2}0.*基礎代謝 × 2\\.00", options: .regularExpression), energy.label)
        XCTAssertEqual(app.buttons["activity"].label, "日常の活動レベル：高い")
        capture("19-metabolism")
        app.swipeDown()

        app.buttons["設定"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 10))
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "基礎代謝の式")).firstMatch.tap()
        XCTAssertTrue(app.navigationBars["基礎代謝の式"].waitForExistence(timeout: 10))
        app.buttons["Mifflin–St Jeor式"].tap()
        capture("19-equation")
        app.navigationBars["基礎代謝の式"].buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 10))
        app.navigationBars["設定"].buttons["完了"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForNonExistence(timeout: 10))
        XCTAssertTrue(card.label.contains("Mifflin–St Jeor式"), card.label)

        card.tap()
        XCTAssertTrue(save.waitForExistence(timeout: 10))
        let delete = app.buttons["生年月日と性別を削除"]
        for _ in 1...4 where !(delete.exists && delete.isHittable) { drag(from: 0.9, to: 0.5) }
        delete.tap()
        XCTAssertTrue(delete.waitForNonExistence(timeout: 10))
        XCTAssertTrue(card.label.contains("生年月日と性別を設定"), card.label)
    }

    /// Picks from a menu in a form, whose button is labeled with the title and the current value.
    private func choose(_ option: String, from title: String) {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch.tap()
        let item = app.buttons[option]
        XCTAssertTrue(item.waitForExistence(timeout: 10), option)
        item.tap()
        XCTAssertTrue(item.waitForNonExistence(timeout: 10), option)
    }

    func testHistory() {
        launchWithSample(["--erase-saved-data"])
        let button = app.buttons["record.save"]
        for _ in 1...3 where !button.isHittable { app.swipeUp(velocity: .slow) }
        capture("13-record")
        button.tap()
        app.tabBars.buttons["履歴"].tap()
        let rows = app.buttons.matching(identifier: "history.row")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 10))
        XCTAssertEqual(rows.count, 1)
        XCTAssertNotNil(
            rows.firstMatch.label.range(of: "普通体重.*65\\.0 kg.*BMI 22\\.5", options: .regularExpression),
            rows.firstMatch.label)

        rows.firstMatch.tap()
        let field = app.textFields["record.weight"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        // The text is right-aligned, so this puts the cursor after it.
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.5)).tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 4) + "64")
        capture("14-record-edit")
        app.buttons["保存"].tap()
        XCTAssertTrue(field.waitForNonExistence(timeout: 10))
        XCTAssertTrue(rows.firstMatch.label.contains("64.0 kg"), rows.firstMatch.label)

        // Records survive a relaunch.
        app.terminate()
        launchWithSample()
        app.tabBars.buttons["履歴"].tap()
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 10))
        XCTAssertTrue(rows.firstMatch.label.contains("64.0 kg"), rows.firstMatch.label)

        // Cancel asks first once something is typed, and both answers work.
        app.buttons["記録を追加"].tap()
        type("70", into: "record.weight")
        let cancel = app.navigationBars["記録を追加"].buttons["キャンセル"]
        let discard = app.alerts["変更を破棄しますか？"]
        cancel.tap()
        XCTAssertTrue(discard.waitForExistence(timeout: 10))
        capture("15-discard")
        discard.buttons["編集を続ける"].tap()
        XCTAssertTrue(discard.waitForNonExistence(timeout: 10))
        XCTAssertEqual(field.value as? String, "70")
        cancel.tap()
        XCTAssertTrue(discard.waitForExistence(timeout: 10))
        discard.buttons["破棄"].tap()
        XCTAssertTrue(field.waitForNonExistence(timeout: 10))
        XCTAssertEqual(rows.count, 1)

        // Without edits it closes at once.
        app.buttons["記録を追加"].tap()
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        cancel.tap()
        XCTAssertTrue(field.waitForNonExistence(timeout: 10))

        app.buttons["記録を追加"].tap()
        type("63.5", into: "record.weight")
        app.buttons["保存"].tap()
        XCTAssertTrue(field.waitForNonExistence(timeout: 10))
        XCTAssertEqual(rows.count, 2)
        capture("15-history")

        rows.firstMatch.tap()
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        app.swipeUp()
        app.buttons["この記録を削除"].tap()
        let delete = app.alerts.buttons["削除"]
        XCTAssertTrue(delete.waitForExistence(timeout: 10))
        delete.tap()
        XCTAssertTrue(field.waitForNonExistence(timeout: 10))
        XCTAssertEqual(rows.count, 1)

        // Reveal the swipe action and cancel without losing the record.
        let remaining = rows.firstMatch
        let label = remaining.label
        remaining.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5))
            .press(forDuration: 0.1, thenDragTo: remaining.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)))
        let swipeDelete = app.buttons["削除"]
        XCTAssertTrue(swipeDelete.waitForExistence(timeout: 10))
        swipeDelete.tap()
        let confirmation = app.alerts["この記録を削除しますか？"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 10))
        confirmation.buttons["キャンセル"].tap()
        XCTAssertTrue(confirmation.waitForNonExistence(timeout: 10))
        XCTAssertEqual(remaining.label, label)

        // A full swipe must ask again before removing the last record.
        remaining.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5))
            .press(forDuration: 0.1, thenDragTo: remaining.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.5)))
        XCTAssertTrue(confirmation.waitForExistence(timeout: 10))
        confirmation.buttons["削除"].tap()
        XCTAssertTrue(app.staticTexts["記録はまだありません"].waitForExistence(timeout: 10))
    }

    func testShareResult() throws {
        launchWithSample(["--erase-saved-data"])
        app.buttons["計算結果を共有"].tap()
        let bar = app.navigationBars["計算結果を共有"]
        XCTAssertTrue(bar.waitForExistence(timeout: 10))
        let toggle = app.switches["身長と体重を入れる"].firstMatch
        XCTAssertEqual(toggle.value as? String, "0")
        let preview = app.images["share.preview"]
        XCTAssertTrue(preview.waitForExistence(timeout: 10))
        // The accessibility frame includes the form row. It can stay the same
        // when the image gets narrower to fit the sheet's height limit.
        func previewPixels() throws -> Data {
            let frame = preview.frame
            XCTAssertGreaterThan(frame.height, app.frame.height * 0.25)
            XCTAssertLessThan(frame.maxY, toggle.frame.minY)
            XCTAssertTrue(toggle.isHittable)
            let image = try XCTUnwrap(preview.screenshot().image.cgImage)
            return try XCTUnwrap(image.dataProvider?.data) as Data
        }
        let withoutMeasurements = try previewPixels()
        capture("34-share-off")
        // The label also belongs to the switch, so tap the control itself.
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        XCTAssertEqual(toggle.value as? String, "1")
        capture("34-share-on")
        let withMeasurements = try previewPixels()
        XCTAssertNotEqual(withMeasurements, withoutMeasurements)
        let spec = app.switches["スペを入れる"].firstMatch
        XCTAssertEqual(spec.value as? String, "0")
        XCTAssertTrue(spec.isHittable)
        spec.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        XCTAssertEqual(spec.value as? String, "1")
        capture("34-share-spec")
        let withSpec = try previewPixels()
        XCTAssertNotEqual(withSpec, withMeasurements)
        XCTAssertNotEqual(withSpec, withoutMeasurements)
        XCTAssertTrue(spec.isHittable)
        bar.buttons["閉じる"].tap()
        XCTAssertTrue(bar.waitForNonExistence(timeout: 10))
        app.buttons["計算結果を共有"].tap()
        XCTAssertTrue(bar.waitForExistence(timeout: 10))
        bar.buttons["共有"].tap()
        let sheet = app.descendants(matching: .any).matching(identifier: "ActivityListView").firstMatch
        XCTAssertTrue(sheet.waitForExistence(timeout: 30))
        sleep(2)
        capture("34-share-sheet")
    }

    func testExportThenDeleteAllHistory() {
        launchWithSample(["--sample-history"])
        app.tabBars.buttons["履歴"].tap()
        let export = app.buttons["履歴を書き出す（CSV）"]
        XCTAssertTrue(export.waitForExistence(timeout: 10))
        export.tap()
        let sheet = app.descendants(matching: .any).matching(identifier: "ActivityListView").firstMatch
        XCTAssertTrue(sheet.waitForExistence(timeout: 30))
        capture("16-export")

        app.terminate()
        launchWithSample(["--sample-history"])
        app.buttons["設定"].tap()
        let deleteAll = app.buttons["履歴をすべて削除"]
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 10))
        for _ in 1...3 where !(deleteAll.exists && deleteAll.isHittable) { app.swipeUp(velocity: .slow) }
        deleteAll.tap()
        let delete = app.alerts.buttons["削除"]
        XCTAssertTrue(delete.waitForExistence(timeout: 10))
        capture("17-delete-history")
        delete.tap()
        XCTAssertTrue(deleteAll.waitForNonExistence(timeout: 10))
        app.navigationBars["設定"].buttons["完了"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForNonExistence(timeout: 10))
        app.tabBars.buttons["履歴"].tap()
        XCTAssertTrue(app.staticTexts["記録はまだありません"].waitForExistence(timeout: 10))
        capture("18-history-empty")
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
        XCTAssertFalse(app.buttons["計算結果を共有"].isEnabled)
    }

    private func launchWithSample(_ extra: [String] = []) {
        app.launchArguments = japanese + [
            "-hasSeenNotice", "YES", "-standard", "jasso", "-heightCm", "170", "-weightKg", "65",
        ] + extra
        app.launch()
        waitForGauge(containing: ["22.5"])
    }

    private func drag(from start: CGFloat, to end: CGFloat) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: start))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: end)))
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
