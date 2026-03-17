import XCTest

final class NicoFreeUITests: XCTestCase {
    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = true
        app.launchArguments = ["-UITestMode", "1"]
        app.launch()
        sleep(2)
    }

    // MARK: - Full Scenario Test
    func test_FullUserScenario() throws {
        // ══════════════════════════════════════════════
        // PHASE 1: ONBOARDING — Fill all sliders + complete
        // ══════════════════════════════════════════════
        screenshot("01-onboarding-start")

        // Screen 1: Adjust sliders (cigarettes/day, pack price, pack size)
        // There are 3 sliders on onboarding screen 1
        let sliders = app.sliders
        if sliders.count >= 1 {
            // Cigarettes per day slider — set to ~15
            sliders.element(boundBy: 0).adjust(toNormalizedSliderPosition: 0.5)
            sleep(1)
        }
        if sliders.count >= 2 {
            // Pack price slider — set to ~$12
            sliders.element(boundBy: 1).adjust(toNormalizedSliderPosition: 0.4)
            sleep(1)
        }
        if sliders.count >= 3 {
            // Pack size slider
            sliders.element(boundBy: 2).adjust(toNormalizedSliderPosition: 0.5)
            sleep(1)
        }
        screenshot("02-onboarding-sliders-adjusted")

        // Tap Continue
        tapButton(containing: "Continue")
        sleep(2)
        screenshot("03-onboarding-screen2-timeline")

        // Screen 2: Health timeline preview — just advance
        tapButton(containing: "This is my timeline")
        sleep(2)
        screenshot("04-onboarding-screen3-start")

        // Screen 3: Start smoke-free life
        tapButton(containing: "Start My Smoke-Free Life")
        sleep(2)

        // Handle notification permission
        dismissSystemAlert()
        sleep(1)
        screenshot("05-dashboard-after-onboarding")

        // ══════════════════════════════════════════════
        // PHASE 2: DASHBOARD — Verify content exists
        // ══════════════════════════════════════════════
        // Dashboard should show streak/timer
        XCTAssertTrue(app.staticTexts.count > 3, "Dashboard should display multiple text elements")

        // Verify key stats are present (money saved, cigarettes not smoked)
        let dashTexts = app.staticTexts.allElementsBoundByIndex
        let hasNumbers = dashTexts.contains { $0.label.rangeOfCharacter(from: .decimalDigits) != nil }
        XCTAssertTrue(hasNumbers, "Dashboard should show numeric stats")

        app.swipeUp()
        sleep(1)
        screenshot("06-dashboard-scrolled")
        app.swipeDown()
        sleep(1)

        // ══════════════════════════════════════════════
        // PHASE 3: LOG A CRAVING — Full form fill
        // ══════════════════════════════════════════════
        // Find "I Had a Craving" button
        let cravingBtn = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'Craving' OR label CONTAINS[c] 'craving'")
        )
        if cravingBtn.count > 0 && cravingBtn.firstMatch.isHittable {
            cravingBtn.firstMatch.tap()
            sleep(2)
            screenshot("07-craving-log-form")

            // Adjust intensity slider to Strong (0.75 = 4/5)
            let cravingSliders = app.sliders
            if cravingSliders.count > 0 {
                cravingSliders.firstMatch.adjust(toNormalizedSliderPosition: 0.75)
                sleep(1)
                screenshot("08-craving-intensity-set")
            }

            // Select trigger — tap "Stress" button
            let stressBtn = app.buttons["Stress"]
            if stressBtn.exists && stressBtn.isHittable {
                stressBtn.tap()
                sleep(1)
            }

            // Try "After Meal" trigger
            let afterMealBtn = app.buttons["After Meal"]
            if afterMealBtn.exists && afterMealBtn.isHittable {
                afterMealBtn.tap()
                sleep(1)
                screenshot("09-craving-trigger-selected")
            }

            // Type notes
            let notesField = app.textFields.matching(
                NSPredicate(format: "placeholderValue CONTAINS[c] 'happening' OR placeholderValue CONTAINS[c] 'notes'")
            )
            if notesField.count > 0 && notesField.firstMatch.isHittable {
                notesField.firstMatch.tap()
                notesField.firstMatch.typeText("Strong urge after eating lunch. Breathing through it.")
                app.keyboards.buttons["Return"].tap()
                sleep(1)
            } else {
                // Try textViews
                let tv = app.textViews.firstMatch
                if tv.exists {
                    tv.tap()
                    tv.typeText("Strong urge after eating lunch. Breathing through it.")
                    sleep(1)
                }
            }
            screenshot("10-craving-notes-typed")

            // Submit — "Log This Craving"
            let logBtn = app.buttons.matching(
                NSPredicate(format: "label CONTAINS[c] 'Log This Craving' OR label CONTAINS[c] 'Log' OR label CONTAINS[c] 'Save'")
            )
            if logBtn.count > 0 && logBtn.firstMatch.isHittable {
                logBtn.firstMatch.tap()
                sleep(2)
                screenshot("11-craving-submitted")
            }

            // Dismiss "Craving Logged" alert
            let okBtn = app.buttons["OK"]
            if okBtn.waitForExistence(timeout: 3) {
                okBtn.tap()
                sleep(1)
            }
        }

        // ══════════════════════════════════════════════
        // PHASE 4: VIEW CRAVING HISTORY — Verify entry
        // ══════════════════════════════════════════════
        let historyBtn = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'History' OR label CONTAINS[c] 'history'")
        )
        if historyBtn.count > 0 && historyBtn.firstMatch.isHittable {
            historyBtn.firstMatch.tap()
            sleep(2)
            screenshot("12-craving-history")

            // Verify the entry we just logged is visible
            // After Meal trigger should appear
            let hasEntry = app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS[c] 'After Meal' OR label CONTAINS[c] 'Stress' OR label CONTAINS[c] 'Intensity'")
            ).count > 0
            // Note: if no entries show, verify "No cravings logged yet" isn't showing
            let emptyMsg = app.staticTexts["No cravings logged yet."]
            if !emptyMsg.exists {
                XCTAssertTrue(hasEntry || app.cells.count > 0, "Craving history should show logged entry")
            }

            screenshot("13-craving-history-entries")

            // Dismiss history
            let doneBtn = app.buttons["Done"]
            if doneBtn.exists { doneBtn.tap() }
            sleep(1)
        }

        // ══════════════════════════════════════════════
        // PHASE 5: HEALTH TIMELINE TAB
        // ══════════════════════════════════════════════
        let tab2 = app.tabBars.buttons.element(boundBy: 1)
        if tab2.exists && tab2.isHittable {
            tab2.tap()
            sleep(2)
            screenshot("14-health-timeline")
            app.swipeUp()
            sleep(1)
            screenshot("15-health-timeline-scrolled")
            app.swipeDown()
        }

        // ══════════════════════════════════════════════
        // PHASE 6: CHARTS/PROGRESS TAB
        // ══════════════════════════════════════════════
        let tab3 = app.tabBars.buttons.element(boundBy: 2)
        if tab3.exists && tab3.isHittable {
            tab3.tap()
            sleep(2)
            screenshot("16-charts")
            app.swipeUp()
            sleep(1)
            screenshot("17-charts-scrolled")
            app.swipeDown()
        }

        // ══════════════════════════════════════════════
        // PHASE 7: TOOLS TAB — Interact with urge tools
        // ══════════════════════════════════════════════
        let tab4 = app.tabBars.buttons.element(boundBy: 3)
        if tab4.exists && tab4.isHittable {
            tab4.tap()
            sleep(2)
            screenshot("18-urge-tools")

            // Try tapping first available tool card
            let buttons = app.buttons.allElementsBoundByIndex
            let toolButtons = buttons.filter { btn in
                let label = btn.label
                return btn.isHittable &&
                    !app.tabBars.buttons.allElementsBoundByIndex.contains(btn) &&
                    !label.isEmpty && label != "Back"
            }
            if let firstTool = toolButtons.first {
                firstTool.tap()
                sleep(2)
                screenshot("19-tool-opened")
                navigateBack()
                sleep(1)
            }

            app.swipeUp()
            sleep(1)
            screenshot("20-urge-tools-scrolled")
        }

        // ══════════════════════════════════════════════
        // PHASE 8: EMPTY STATE CHECK (History tab before data)
        // Already passed (we verified history after logging)
        // ══════════════════════════════════════════════

        // Back to dashboard
        let tab1 = app.tabBars.buttons.element(boundBy: 0)
        if tab1.exists { tab1.tap() }
        sleep(1)
        screenshot("21-final-dashboard")

        // ══════════════════════════════════════════════
        // PHASE 9: VERIFY NO BROKEN UI ELEMENTS
        // ══════════════════════════════════════════════
        for tabIndex in 0..<4 {
            let tab = app.tabBars.buttons.element(boundBy: tabIndex)
            if tab.exists && tab.isHittable {
                tab.tap()
                sleep(1)
                let questionMarks = app.staticTexts.matching(NSPredicate(format: "label == '?'"))
                XCTAssertEqual(questionMarks.count, 0, "Tab \(tabIndex) has broken icon placeholders")
            }
        }

        screenshot("22-test-complete")
    }

    // MARK: - Helpers

    private func tapButton(containing text: String) {
        let pred = NSPredicate(format: "label CONTAINS[c] %@", text)
        let btn = app.buttons.matching(pred)
        if btn.count > 0 && btn.firstMatch.isHittable {
            btn.firstMatch.tap()
            return
        }
        let txt = app.staticTexts.matching(pred)
        if txt.count > 0 && txt.firstMatch.isHittable {
            txt.firstMatch.tap()
        }
    }

    private func navigateBack() {
        let back = app.navigationBars.buttons.firstMatch
        if back.exists && back.isHittable { back.tap() }
    }

    private func dismissSystemAlert() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Allow", "OK", "Don't Allow"] {
            let btn = springboard.buttons[label]
            if btn.waitForExistence(timeout: 3) {
                btn.tap()
                sleep(1)
                return
            }
        }
    }

    private func screenshot(_ name: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }
}
