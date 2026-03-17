import XCTest

final class HabitStackUITests: XCTestCase {
    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = true
        app.launch()
        sleep(2)
    }

    func test_FullUserScenario() throws {
        screenshot("01-launch")
        for _ in 0..<5 {
            let cont = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Continue' OR label CONTAINS[c] 'Get Started' OR label CONTAINS[c] 'Next'"))
            if cont.firstMatch.waitForExistence(timeout: 2) && cont.firstMatch.isHittable {
                cont.firstMatch.tap(); sleep(1)
            } else { break }
        }
        dismissSystemAlert(); sleep(1)
        screenshot("02-home")

        // ═══════════════════════════════════════
        // PHASE 2: CREATE A NEW HABIT
        // ═══════════════════════════════════════
        let addHabitBtn = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'Add Habit' OR label == '+'")
        )
        if addHabitBtn.firstMatch.waitForExistence(timeout: 3) && addHabitBtn.firstMatch.isHittable {
            addHabitBtn.firstMatch.tap()
            sleep(2)
            screenshot("03-create-habit-form")

            // Type habit name
            let nameTF = app.textFields["Habit name"]
            if nameTF.waitForExistence(timeout: 2) {
                nameTF.tap()
                nameTF.typeText("Morning Meditation")
                sleep(1)
            } else {
                let tf = app.textFields.firstMatch
                if tf.exists { tf.tap(); tf.typeText("Morning Meditation"); sleep(1) }
            }
            screenshot("04-habit-name-typed")

            // Select a color (tap first color circle)
            let colorCells = app.otherElements.matching(NSPredicate(format: "elementType == 23")).allElementsBoundByIndex // circles
            if colorCells.count > 2 {
                colorCells[2].tap(); sleep(1)
            }

            // Set frequency to Daily (should be default)
            let dailyBtn = app.buttons["Daily"]
            if dailyBtn.waitForExistence(timeout: 1) && dailyBtn.isHittable {
                dailyBtn.tap(); sleep(1)
            }

            // Enable reminder toggle
            let reminderToggle = app.switches.matching(
                NSPredicate(format: "label CONTAINS[c] 'Reminder'")
            )
            if reminderToggle.firstMatch.exists && reminderToggle.firstMatch.isHittable {
                reminderToggle.firstMatch.tap(); sleep(1)
            }

            screenshot("05-habit-form-filled")

            // Save
            let addBtn = app.buttons["Add"]
            if addBtn.waitForExistence(timeout: 2) && addBtn.isHittable {
                addBtn.tap()
                sleep(2)
                screenshot("06-habit-created")
            } else {
                let saveBtn = app.buttons.matching(NSPredicate(format: "label == 'Save'"))
                if saveBtn.firstMatch.exists { saveBtn.firstMatch.tap(); sleep(2) }
            }
        }

        // ═══════════════════════════════════════
        // PHASE 3: CREATE SECOND HABIT
        // ═══════════════════════════════════════
        let add2 = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Add Habit' OR label == '+'"))
        if add2.firstMatch.waitForExistence(timeout: 2) && add2.firstMatch.isHittable {
            add2.firstMatch.tap()
            sleep(2)
            let tf = app.textFields.firstMatch
            if tf.exists { tf.tap(); tf.typeText("Evening Walk"); sleep(1) }
            app.tap()
            let saveBtn = app.buttons.matching(NSPredicate(format: "label == 'Add' OR label == 'Save'"))
            if saveBtn.firstMatch.waitForExistence(timeout: 2) { saveBtn.firstMatch.tap(); sleep(2) }
        }
        screenshot("07-two-habits")

        // ═══════════════════════════════════════
        // PHASE 4: COMPLETE A HABIT TODAY
        // ═══════════════════════════════════════
        // Tap check on "Morning Meditation"
        let meditationCell = app.cells.matching(
            NSPredicate(format: "label CONTAINS[c] 'Meditation' OR label CONTAINS[c] 'Morning'")
        )
        if meditationCell.firstMatch.waitForExistence(timeout: 2) {
            meditationCell.firstMatch.tap()
            sleep(1)
            screenshot("08-habit-completed")
        } else {
            // Try tapping first cell's check button
            if app.cells.count > 0 {
                app.cells.firstMatch.tap()
                sleep(1)
            }
        }

        // ═══════════════════════════════════════
        // PHASE 5: NAVIGATE TABS
        // ═══════════════════════════════════════
        let tabCount = app.tabBars.buttons.count
        for i in 0..<min(tabCount, 4) {
            let tab = app.tabBars.buttons.element(boundBy: i)
            if tab.isHittable { tab.tap(); sleep(1); app.swipeUp(); sleep(1); screenshot("09-tab-\(i)") }
        }

        screenshot("10-test-complete")
    }

    private func dismissSystemAlert() {
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Allow", "OK", "Don't Allow"] {
            let btn = sb.buttons[label]
            if btn.waitForExistence(timeout: 2) { btn.tap(); sleep(1); return }
        }
    }
    private func screenshot(_ name: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
    }
}
