import XCTest

final class GratitudeLogUITests: XCTestCase {
    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["-AppleLanguages", "(en)", "-hasCompletedOnboarding", "YES"]
        app.launch()
    }

    func test_FullUserScenario() throws {
        // ═══════════════════════════════════════
        // Scenario: User writes a gratitude entry with 3 items,
        // selects mood, saves, verifies completed card and history.
        // ═══════════════════════════════════════

        sleep(3)
        screenshot("01-today-view")

        // ═══════════════════════════════════════
        // PHASE 1: VERIFY TODAY VIEW / HANDLE EXISTING ENTRY
        // ═══════════════════════════════════════
        let todayTab = app.tabBars.buttons["Today"]
        XCTAssertTrue(todayTab.waitForExistence(timeout: 5), "Today tab should exist")

        // If already has entry today, tap Edit to go back to form
        let editBtn = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Edit'"))
        if editBtn.firstMatch.waitForExistence(timeout: 3) {
            editBtn.firstMatch.tap()
            sleep(2)
            screenshot("01b-editing-existing")
        }

        // ═══════════════════════════════════════
        // PHASE 2: TYPE THREE GRATITUDE ITEMS
        // ═══════════════════════════════════════
        // Debug: print all text inputs
        print("=== TEXT FIELDS (\(app.textFields.count)) ===")
        for i in 0..<app.textFields.count {
            let f = app.textFields.element(boundBy: i)
            print("  TF[\(i)]: value='\(f.value ?? "nil")' placeholder='\(f.placeholderValue ?? "nil")' label='\(f.label)'")
        }
        print("=== TEXT VIEWS (\(app.textViews.count)) ===")
        for i in 0..<min(app.textViews.count, 10) {
            let v = app.textViews.element(boundBy: i)
            print("  TV[\(i)]: value='\(v.value ?? "nil")' placeholder='\(v.placeholderValue ?? "nil")' label='\(v.label)'")
        }

        // Try accessing text fields by index (the form has 3 gratitude text inputs)
        // SwiftUI TextFields with axis: .vertical render as textViews
        let textViews = app.textViews
        let textFields = app.textFields

        // Try textViews first (most likely for axis: .vertical)
        if textViews.count >= 3 {
            // Type into the 3 gratitude fields
            textViews.element(boundBy: 0).tap()
            sleep(1)
            textViews.element(boundBy: 0).typeText("My morning coffee and the quiet sunrise")
            sleep(1)
            screenshot("02-item1-typed")

            textViews.element(boundBy: 1).tap()
            sleep(1)
            textViews.element(boundBy: 1).typeText("My partner who always makes me laugh")
            sleep(1)
            screenshot("03-item2-typed")

            textViews.element(boundBy: 2).tap()
            sleep(1)
            textViews.element(boundBy: 2).typeText("Having a roof over my head")
            sleep(1)
            screenshot("04-all-items-typed")
        } else if textFields.count >= 3 {
            // Fallback: try textFields
            textFields.element(boundBy: 0).tap()
            sleep(1)
            textFields.element(boundBy: 0).typeText("My morning coffee and the quiet sunrise")
            sleep(1)

            textFields.element(boundBy: 1).tap()
            sleep(1)
            textFields.element(boundBy: 1).typeText("My partner who always makes me laugh")
            sleep(1)

            textFields.element(boundBy: 2).tap()
            sleep(1)
            textFields.element(boundBy: 2).typeText("Having a roof over my head")
            sleep(1)
            screenshot("04-all-items-typed")
        } else {
            XCTFail("Could not find 3 gratitude text input fields (found \(textViews.count) textViews, \(textFields.count) textFields)")
        }

        // Dismiss keyboard
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)).tap()
        sleep(1)

        // ═══════════════════════════════════════
        // PHASE 3: SELECT MOOD
        // ═══════════════════════════════════════
        app.swipeUp()
        sleep(1)

        let gratefulMood = app.staticTexts.matching(NSPredicate(format: "label == 'Grateful'"))
        if gratefulMood.firstMatch.waitForExistence(timeout: 3) {
            gratefulMood.firstMatch.tap()
            sleep(1)
        }
        screenshot("05-mood-selected")

        // ═══════════════════════════════════════
        // PHASE 4: SAVE/UPDATE ENTRY
        // ═══════════════════════════════════════
        let saveOrUpdate = app.buttons.matching(NSPredicate(
            format: "label CONTAINS[c] 'Save Entry' OR label CONTAINS[c] 'Update Entry'"
        ))
        if !saveOrUpdate.firstMatch.isHittable {
            app.swipeUp()
            sleep(1)
        }
        XCTAssertTrue(saveOrUpdate.firstMatch.waitForExistence(timeout: 5))
        saveOrUpdate.firstMatch.tap()
        sleep(2)
        screenshot("06-entry-saved")

        // ═══════════════════════════════════════
        // PHASE 5: VERIFY SAVED ENTRY
        // ═══════════════════════════════════════
        app.swipeDown()
        sleep(1)

        let item1Text = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'morning coffee'"))
        XCTAssertTrue(item1Text.firstMatch.waitForExistence(timeout: 5),
                      "First gratitude item should appear in completed card")

        let editBtnAfterSave = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Edit'"))
        XCTAssertTrue(editBtnAfterSave.firstMatch.exists, "Edit button should appear")

        screenshot("07-entry-verified")

        // ═══════════════════════════════════════
        // PHASE 6: CHECK HISTORY TAB
        // ═══════════════════════════════════════
        let historyTab = app.tabBars.buttons["History"]
        historyTab.tap()
        sleep(2)
        screenshot("08-history")

        let historyEntry = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'morning coffee'"))
        XCTAssertTrue(historyEntry.firstMatch.waitForExistence(timeout: 5),
                      "History should show today's gratitude entry")
        screenshot("09-history-verified")

        // ═══════════════════════════════════════
        // PHASE 7: CHECK GARDEN TAB
        // ═══════════════════════════════════════
        let gardenTab = app.tabBars.buttons["Garden"]
        gardenTab.tap()
        sleep(2)
        screenshot("10-garden")

        todayTab.tap()
        sleep(1)
        screenshot("11-test-complete")
    }

    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
