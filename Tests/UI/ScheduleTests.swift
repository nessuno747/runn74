import XCTest

#if targetEnvironment(simulator)
final class ScheduleTests: XCTestCase {
    @MainActor
    func testSchedulePersistsAfterRelaunch() throws {
        let app = XCUIApplication()
        app.launchEnvironment["RUN74_UI_ARCHIVE"] = UUID().uuidString
        app.launch()
        let submit = app.buttons["Salva e invia al Watch"]
        let scheduled = app.staticTexts["Corsa · 10 min"]
        XCTAssertTrue(submit.waitForExistence(timeout: 10))
        submit.tap()
        XCTAssertTrue(scheduled.waitForExistence(timeout: 10))
        app.terminate()
        app.launch()
        XCTAssertTrue(scheduled.waitForExistence(timeout: 10))
        XCTAssertFalse(submit.exists)
    }
}
#endif
