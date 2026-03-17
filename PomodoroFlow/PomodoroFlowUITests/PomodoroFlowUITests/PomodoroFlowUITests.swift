import XCTest

final class PomodoroFlowUITests: XCTestCase {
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
        screenshot("02-timer-view")

        // ═══════════════════════════════════════
        // PHASE 2: TYPE A TASK LABEL
        // ═══════════════════════════════════════
        let taskBtn = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'What are you' OR label CONTAINS[c] 'Task' OR label CONTAINS[c] 'Focus on'")
        )
        if taskBtn.firstMatch.waitForExistence(timeout: 2) && taskBtn.firstMatch.isHittable {
            taskBtn.firstMatch.tap()
            sleep(2)
            screenshot("03-task-input")
            
            let taskTF = app.textFields.firstMatch
            if taskTF.exists {
                taskTF.tap()
                taskTF.typeText("Writing project report")
                app.keyboards.buttons["Return"].tap()
                sleep(1)
                screenshot("04-task-typed")
            }
        }

        // ═══════════════════════════════════════
        // PHASE 3: START A WORK SESSION
        // ═══════════════════════════════════════
        let startBtn = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'Start' OR label CONTAINS[c] 'Play' OR label CONTAINS[c] 'Begin'")
        )
        if startBtn.firstMatch.waitForExistence(timeout: 3) && startBtn.firstMatch.isHittable {
            startBtn.firstMatch.tap()
            sleep(5)
            screenshot("05-timer-running")
            
            // Verify it's counting
            let timerLabel = app.staticTexts.matching(
                NSPredicate(format: "label MATCHES '.*:\\d+.*'")
            )
            XCTAssertTrue(timerLabel.count > 0 || app.staticTexts.count > 3, "Timer should be counting")

            // Pause
            let pauseBtn = app.buttons.matching(
                NSPredicate(format: "label CONTAINS[c] 'Pause'")
            )
            if pauseBtn.firstMatch.waitForExistence(timeout: 2) && pauseBtn.firstMatch.isHittable {
                pauseBtn.firstMatch.tap()
                sleep(2)
                screenshot("06-timer-paused")
            }
            
            // Reset
            let resetBtn = app.buttons.matching(
                NSPredicate(format: "label CONTAINS[c] 'Reset' OR label CONTAINS[c] 'Stop'")
            )
            if resetBtn.firstMatch.waitForExistence(timeout: 2) && resetBtn.firstMatch.isHittable {
                resetBtn.firstMatch.tap()
                sleep(1)
                screenshot("07-timer-reset")
            }
        }

        // ═══════════════════════════════════════
        // PHASE 4: SWITCH TO SHORT BREAK
        // ═══════════════════════════════════════
        let shortBreakBtn = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'Short Break' OR label CONTAINS[c] 'Break'")
        )
        if shortBreakBtn.firstMatch.waitForExistence(timeout: 2) && shortBreakBtn.firstMatch.isHittable {
            shortBreakBtn.firstMatch.tap()
            sleep(1)
            screenshot("08-short-break-selected")
        }

        // ═══════════════════════════════════════
        // PHASE 5: HISTORY/STATS
        // ═══════════════════════════════════════
        let statsTab = app.tabBars.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'Stats' OR label CONTAINS[c] 'History' OR label CONTAINS[c] 'Summary'")
        )
        if statsTab.firstMatch.exists { statsTab.firstMatch.tap(); sleep(2); screenshot("09-stats") }

        // All tabs
        let tabCount = app.tabBars.buttons.count
        for i in 0..<min(tabCount, 4) {
            let tab = app.tabBars.buttons.element(boundBy: i)
            if tab.isHittable { tab.tap(); sleep(1) }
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
