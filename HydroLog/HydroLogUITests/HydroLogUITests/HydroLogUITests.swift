import XCTest

final class HydroLogUITests: XCTestCase {
    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["-AppleLanguages", "(en)"]
        app.launch()
    }

    func test_FullUserScenario() throws {
        // ═══════════════════════════════════════
        // Scenario: User opens HydroLog, completes onboarding
        // (sets goal, taps first glass), then logs water via
        // Quick Add buttons, verifies Today's Log shows entries,
        // and checks History tab.
        // ═══════════════════════════════════════

        sleep(2)
        screenshot("01-launch")

        // ═══════════════════════════════════════
        // PHASE 1: ONBOARDING
        // ═══════════════════════════════════════
        // Page 0: Welcome — "Get Started"
        let getStarted = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Get Started'"))
        if getStarted.firstMatch.waitForExistence(timeout: 5) {
            if !getStarted.firstMatch.isHittable { app.swipeUp(); sleep(1) }
            getStarted.firstMatch.tap()
            sleep(2)
            screenshot("02-goal-page")

            // Page 1: Goal Setup — "Set My Goal"
            let setGoal = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Set My Goal'"))
            if setGoal.firstMatch.waitForExistence(timeout: 5) {
                if !setGoal.firstMatch.isHittable { app.swipeUp(); sleep(1) }
                setGoal.firstMatch.tap()
                sleep(2)
                screenshot("03-first-glass-page")

                // Page 2: First Glass — tap the water drop, then "Start Tracking"
                // The water drop is a button; tap center area
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)).tap()
                sleep(2)
                screenshot("04-first-glass-tapped")

                let startTracking = app.buttons.matching(NSPredicate(
                    format: "label CONTAINS[c] 'Start Tracking' OR label CONTAINS[c] 'Skip'"
                ))
                if startTracking.firstMatch.waitForExistence(timeout: 5) {
                    if !startTracking.firstMatch.isHittable { app.swipeUp(); sleep(1) }
                    startTracking.firstMatch.tap()
                    sleep(2)
                }
            }

            // Handle notification permission
            dismissSystemAlert()
            sleep(1)
        }

        screenshot("05-home-screen")

        // ═══════════════════════════════════════
        // PHASE 2: VERIFY HOME SCREEN
        // ═══════════════════════════════════════
        let hydroLogTitle = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'HydroLog'"))
        XCTAssertTrue(hydroLogTitle.firstMatch.waitForExistence(timeout: 5),
                      "HydroLog title should be visible on home screen")

        // Quick Add section should exist
        let quickAdd = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'QUICK ADD'"))
        XCTAssertTrue(quickAdd.firstMatch.waitForExistence(timeout: 3),
                      "QUICK ADD section should be visible")

        // ═══════════════════════════════════════
        // PHASE 3: TAP 8oz GLASS QUICK ADD
        // ═══════════════════════════════════════
        // Quick add buttons have labels like "Glass" or "8oz"
        let glassBtn = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] '8oz'"))
        if glassBtn.firstMatch.waitForExistence(timeout: 3) && glassBtn.firstMatch.isHittable {
            glassBtn.firstMatch.tap()
            sleep(2)
        } else {
            let glassLabel = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Glass'"))
            if glassLabel.firstMatch.waitForExistence(timeout: 3) {
                glassLabel.firstMatch.tap()
                sleep(2)
            }
        }
        screenshot("06-added-8oz")

        // ═══════════════════════════════════════
        // PHASE 4: TAP 16oz BOTTLE QUICK ADD
        // ═══════════════════════════════════════
        let bottleBtn = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] '16oz'"))
        if bottleBtn.firstMatch.waitForExistence(timeout: 3) && bottleBtn.firstMatch.isHittable {
            bottleBtn.firstMatch.tap()
            sleep(2)
        } else {
            let bottleLabel = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Bottle'"))
            if bottleLabel.firstMatch.waitForExistence(timeout: 3) {
                bottleLabel.firstMatch.tap()
                sleep(2)
            }
        }
        screenshot("07-added-16oz")

        // ═══════════════════════════════════════
        // PHASE 5: VERIFY TODAY'S LOG
        // ═══════════════════════════════════════
        app.swipeUp()
        sleep(1)

        // Today's Log section should show entries
        let todaysLog = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'TODAY'"))
        XCTAssertTrue(todaysLog.firstMatch.exists, "TODAY'S LOG section should be visible")

        // "Tap a quick-add button" empty prompt should be gone
        let emptyPrompt = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Tap a quick-add'"))
        XCTAssertFalse(emptyPrompt.firstMatch.exists,
                       "Empty state prompt should be gone after adding water")

        // Look for "oz total" in the log section
        let ozTotal = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'oz total'"))
        XCTAssertTrue(ozTotal.firstMatch.exists, "oz total should show in Today's Log")

        screenshot("08-todays-log-verified")

        // ═══════════════════════════════════════
        // PHASE 6: CHECK HISTORY TAB
        // ═══════════════════════════════════════
        let historyTab = app.tabBars.buttons["History"]
        XCTAssertTrue(historyTab.waitForExistence(timeout: 5), "History tab should exist")
        historyTab.tap()
        sleep(2)
        screenshot("09-history")

        // History should have data for today
        let todayInHistory = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Today'"))
        XCTAssertTrue(todayInHistory.firstMatch.waitForExistence(timeout: 5),
                      "History should show today's data")

        screenshot("10-history-verified")

        // Return to Home
        let homeTab = app.tabBars.buttons["Home"]
        homeTab.tap()
        sleep(1)
        screenshot("11-test-complete")
    }

    // MARK: - Helpers

    private func dismissSystemAlert() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Allow", "OK", "Don't Allow"] {
            let btn = springboard.buttons[label]
            if btn.waitForExistence(timeout: 3) { btn.tap(); sleep(1); return }
        }
    }

    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
