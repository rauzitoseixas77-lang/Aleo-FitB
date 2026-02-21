import XCTest

final class Aleo_FitBUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOnboardingHappyPath() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()

        // Step 1: Welcome screen
        let getStartedButton = app.buttons["Get Started"]
        if getStartedButton.waitForExistence(timeout: 5) {
            getStartedButton.tap()

            // Step 2: Experience level
            let intermediateButton = app.buttons["Intermediate"]
            if intermediateButton.waitForExistence(timeout: 3) {
                intermediateButton.tap()
            }
            let nextButton = app.buttons["Next"]
            if nextButton.waitForExistence(timeout: 3) {
                nextButton.tap()
            }

            // Step 3: Training goal
            let hypertrophyButton = app.buttons["Hypertrophy"]
            if hypertrophyButton.waitForExistence(timeout: 3) {
                hypertrophyButton.tap()
            }
            if nextButton.waitForExistence(timeout: 3) {
                nextButton.tap()
            }

            // Continue through remaining steps
            // Step 4: Schedule - tap next with defaults
            if nextButton.waitForExistence(timeout: 3) {
                nextButton.tap()
            }

            // Step 5: Duration - tap next with defaults
            if nextButton.waitForExistence(timeout: 3) {
                nextButton.tap()
            }

            // Step 6: Equipment - tap next with defaults
            if nextButton.waitForExistence(timeout: 3) {
                nextButton.tap()
            }

            // Step 7: Ready screen
            let startTrainingButton = app.buttons["Start Training"]
            if startTrainingButton.waitForExistence(timeout: 3) {
                startTrainingButton.tap()
            }
        }

        // Verify we land on the Workout tab
        let workoutTab = app.tabBars.buttons["Workout"]
        XCTAssertTrue(workoutTab.waitForExistence(timeout: 5), "Should land on Workout tab after onboarding")
    }

    @MainActor
    func testTabNavigation() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--skip-onboarding"]
        app.launch()

        let tabBar = app.tabBars.firstMatch
        guard tabBar.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar should exist")
            return
        }

        // Test all tabs exist and are tappable
        for tabName in ["Workout", "Body", "Targets", "Log"] {
            let tab = tabBar.buttons[tabName]
            XCTAssertTrue(tab.exists, "\(tabName) tab should exist")
            tab.tap()
        }
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
