import XCTest

extension XCUIApplication {
    @MainActor
    func launch(language: String, locale: String, section: String = "weight", extra: [String] = []) {
        launchArguments = [
            "-AppleLanguages", "(\(language))", "-AppleLocale", locale, "-hasSeenNotice", "YES",
            "-heightCm", "170", "-weightKg", "65", "-bestWeightKg", "60",
            "-birthDate", "1990-05-20", "-sex", "female",
            "-dashboardSection", section,
        ] + extra
        launch()
        XCTAssertTrue(
            descendants(matching: .any).matching(identifier: "gauge").firstMatch.waitForExistence(timeout: 60)
        )
    }
}

extension XCTestCase {
    @MainActor
    func capture(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
