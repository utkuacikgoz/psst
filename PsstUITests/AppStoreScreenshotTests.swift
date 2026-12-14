import XCTest

/// App Store screenshots: full-resolution captures of the live screens against
/// the Debug-only scripted backend (`-PsstUITestLive store`). Run on the largest
/// iPhone (6.9", 1320×2868) with a clean status bar; see the `appstore` option
/// of .github/workflows/ios.yml. The people are test fixtures.
final class AppStoreScreenshotTests: XCTestCase {
    override func record(_ issue: XCTIssue) {
        var issue = issue
        attachFailureScreen(to: &issue)
        super.record(issue)
    }

    override func setUp() {
        continueAfterFailure = false
    }

    // Elements are found by accessibility identifier, not by their (translated)
    // labels, so this runs in every app language. Names and "Psst+" aren't translated.

    func testAppStoreScreens() {
        let app = XCUIApplication()
        app.launchArguments += ["-PsstUITestLive", "store", "-PsstUITestHoldMoments", "-PsstUITestPlusPrice"]
        app.launch()

        // Mia's Psst is waiting, so the app opens on her full-screen moment.
        // Wait for the moment itself: it only lasts about two seconds.
        // Moments are held for 8 s in this run (-PsstUITestHoldMoments).
        XCTAssertTrue(app.buttons["arrival.Mia"].waitForExistence(timeout: 15))
        wait(0.4)
        shot("01-arrival")

        let arrival = app.buttons["arrival.Mia"]
        XCTAssertTrue(arrival.waitForNonExistence(timeout: 12))
        wait(0.6)
        shot("02-home")

        // Answering right away is a same moment.
        app.buttons["Mia"].tap()
        wait(0.8)
        shot("03-same-moment")
        XCTAssertTrue(app.buttons["home.invite"].firstMatch.waitForExistence(timeout: 12))
        wait(8.5)

        app.buttons["home.invite"].firstMatch.tap()
        XCTAssertTrue(app.buttons["invite.share"].waitForExistence(timeout: 5))
        wait(0.5)
        shot("04-invite")

        app.buttons["invite.haveCode"].tap()
        let code = app.textFields["invite.code"]
        XCTAssertTrue(code.waitForExistence(timeout: 5))
        code.tap()
        code.typeText("K7QX4MPA\n")
        XCTAssertTrue(app.buttons["invite.connect"].waitForExistence(timeout: 5))
        app.buttons["invite.connect"].tap()
        wait(1.1)
        shot("05-welcome")

        // Psst+ before buying: also the purchase's App Review screenshot.
        XCTAssertTrue(app.buttons["arrival.Lily"].waitForNonExistence(timeout: 12))
        app.buttons["Psst+"].tap()
        XCTAssertTrue(reveal(app.buttons["plus.unlock"], in: app))
        wait(0.6)
        shot("06-psst-plus")
    }

    /// Just the Psst+ purchase screen (also the purchase's App Review screenshot).
    func testPsstPlusScreen() {
        let app = XCUIApplication()
        app.launchArguments += ["-PsstUITestLive", "empty", "-PsstUITestPlusPrice"]
        app.launch()
        XCTAssertTrue(app.buttons["Psst+"].waitForExistence(timeout: 10))
        app.buttons["Psst+"].tap()
        XCTAssertTrue(reveal(app.buttons["plus.unlock"], in: app))
        wait(0.6)
        shot("psst-plus")
    }

    /// Psst+ after buying: icon and sound choices, and a person's colour.
    func testPsstPlusUnlocked() {
        let app = XCUIApplication()
        app.launchArguments += ["-PsstUITestLive", "store", "-PsstUITestPlusUnlocked"]
        app.launch()

        // Let Mia's arrival play out before opening anything. The bands behind it
        // are hidden from accessibility until it closes, so Mia's band appearing
        // is the sign it has closed.
        // Without -PsstUITestHoldMoments the moment lasts about two seconds and can be
        // gone before the first query, so wait only for the band behind it.
        XCTAssertTrue(app.buttons["Mia"].waitForExistence(timeout: 20))
        // The moment fades out over the bands; a tap before it's gone lands on it and
        // pssts Mia back (seen in the en run: "Sent just now", Psst+ never opened).
        _ = app.buttons["arrival.Mia"].waitForNonExistence(timeout: 10)
        wait(0.8)
        app.buttons["Psst+"].tap()
        XCTAssertTrue(reveal(app.buttons["sound.play.psst.wav"], in: app))
        wait(0.6)
        shot("07-psst-plus-unlocked")
        app.buttons["plus.done"].tap()
        wait(0.8)

        app.buttons["Zoe"].press(forDuration: 1.0)
        XCTAssertTrue(app.buttons["band.colour"].waitForExistence(timeout: 5))
        app.buttons["band.colour"].tap()
        XCTAssertTrue(app.staticTexts["colour.note"].waitForExistence(timeout: 5))
        wait(0.6)
        shot("08-colour")
    }

    /// Psst+ is a list: rows below the fold (Unlock since the stamps line, 1.0.11)
    /// exist only once scrolled to, so swipe up until the element appears.
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        if element.waitForExistence(timeout: 5) { return true }
        for _ in 0..<5 {
            app.swipeUp()
            if element.waitForExistence(timeout: 1) { return true }
        }
        return false
    }

    private func wait(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }

    private func shot(_ step: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "appstore · 6.9 · \(step)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
