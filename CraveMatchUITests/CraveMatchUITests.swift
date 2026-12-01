// CraveMatchUITests.swift
// Taps through the app in an iPhone simulator, checks each screen and takes screenshots.

import XCTest

final class CraveMatchUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    // MARK: Tests

    /// Runs the main demo: quiz, results, save, retake and Home.
    @MainActor
    func testQuizSaveAndRetake() {
        XCTAssertTrue(element("noSavedMeals").waitForExistence(timeout: 10))
        takeScreenshot("01-home")

        app.buttons["startQuiz"].tap()
        waitForStep(1)
        XCTAssertFalse(app.buttons["nextQuestion"].isEnabled)
        XCTAssertFalse(app.buttons["previousQuestion"].isEnabled)

        choose("Spicy")
        XCTAssertTrue(app.buttons["option-Spicy"].isSelected)
        takeScreenshot("02-quiz")
        tapNext(toStep: 2)

        // Going back keeps the answer.
        app.buttons["previousQuestion"].tap()
        waitForStep(1)
        XCTAssertTrue(app.buttons["option-Spicy"].isSelected)
        tapNext(toStep: 2)

        XCTAssertFalse(app.buttons["nextQuestion"].isEnabled)
        choose("Crunchy")
        tapNext(toStep: 3)
        XCTAssertFalse(app.buttons["nextQuestion"].isEnabled)
        choose("Hot")
        tapNext(toStep: 4)
        XCTAssertFalse(app.buttons["nextQuestion"].isEnabled)
        choose("Hearty")
        tapNext(toStep: 5)
        takeScreenshot("03-ingredient")

        app.buttons["seeMatches"].tap()
        checkResults([("Fried Chicken Sandwich", "100%"),
                      ("Crunchy Beef Tacos", "89%"),
                      ("Spicy Ramen", "78%")])
        XCTAssertFalse(element("ingredientNotFound").exists)
        takeScreenshot("04-results")

        element("result-1").tap()
        XCTAssertTrue(element("mealName").waitForExistence(timeout: 5))
        XCTAssertEqual(element("mealName").label, "Fried Chicken Sandwich")
        let saveButton = app.buttons["saveButton"]
        XCTAssertEqual(saveButton.label, "Save Meal")
        takeScreenshot("05-meal-detail")
        saveButton.tap()
        waitForLabel("Remove from Saved", on: saveButton)

        // Retake Quiz returns to question 1 and clears the answers.
        goBack()
        XCTAssertTrue(element("result-1").waitForExistence(timeout: 5))
        app.buttons["retakeQuiz"].tap()
        waitForStep(1)
        XCTAssertFalse(app.buttons["option-Spicy"].isSelected)
        XCTAssertFalse(app.buttons["nextQuestion"].isEnabled)

        // The saved meal is still listed on Home.
        goBack()
        XCTAssertTrue(element("saved-Fried Chicken Sandwich").waitForExistence(timeout: 5))
        XCTAssertFalse(element("noSavedMeals").exists)
        takeScreenshot("06-home-saved")
    }

    @MainActor
    func testRetakeClearsEveryAnswer() {
        completeQuiz("Spicy", "Crunchy", "Hot", "Hearty", ingredient: "cheese")
        XCTAssertTrue(element("result-1").waitForExistence(timeout: 5))
        app.buttons["retakeQuiz"].tap()

        // With no ingredient left over, the sandwich scores 100% again.
        answerQuestions("Spicy", "Crunchy", "Hot", "Hearty")
        app.buttons["seeMatches"].tap()
        checkResults([("Fried Chicken Sandwich", "100%"),
                      ("Crunchy Beef Tacos", "89%"),
                      ("Spicy Ramen", "78%")])
    }

    @MainActor
    func testIngredientChangesTheOrder() {
        completeQuiz("Spicy", "Crunchy", "Hot", "Hearty", ingredient: "cheese")
        checkResults([("Crunchy Beef Tacos", "90%"),
                      ("Fried Chicken Sandwich", "90%"),
                      ("Spicy Ramen", "70%")])
        XCTAssertTrue(element("result-1").label.contains("Contains cheese"))
        takeScreenshot("07-results-cheese")
    }

    @MainActor
    func testUnknownIngredientShowsMessage() {
        completeQuiz("Spicy", "Crunchy", "Hot", "Hearty", ingredient: "dragonfruit")
        checkResults([("Fried Chicken Sandwich", "100%"),
                      ("Crunchy Beef Tacos", "89%"),
                      ("Spicy Ramen", "78%")])
        XCTAssertTrue(element("ingredientNotFound").label.contains("dragonfruit"))
        takeScreenshot("08-ingredient-not-found")
    }

    @MainActor
    func testTwoMealsWhenThirdIsWeak() {
        completeQuiz("Sweet", "Creamy", "Cold", "Light")
        checkResults([("Berry Yogurt Parfait", "100%"), ("Acai Bowl", "89%")])
        takeScreenshot("09-two-results")
    }

    /// Saves two meals and removes one. Only the other meal should be left.
    @MainActor
    func testRemovingOneOfTwoSavedMeals() {
        completeQuiz("Sweet", "Creamy", "Cold", "Light")
        let saveButton = app.buttons["saveButton"]

        XCTAssertTrue(element("result-2").waitForExistence(timeout: 5))
        element("result-2").tap()
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()
        waitForLabel("Remove from Saved", on: saveButton)
        goBack()  // results

        XCTAssertTrue(element("result-1").waitForExistence(timeout: 5))
        element("result-1").tap()
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()
        waitForLabel("Remove from Saved", on: saveButton)
        saveButton.tap()
        waitForLabel("Save Meal", on: saveButton)

        goBack()  // results
        XCTAssertTrue(element("result-1").waitForExistence(timeout: 5))
        goBack()  // quiz
        waitForStep(5)
        goBack()  // Home
        XCTAssertTrue(element("saved-Acai Bowl").waitForExistence(timeout: 5))
        XCTAssertFalse(element("saved-Berry Yogurt Parfait").exists)
    }

    /// Opens Home at the largest text size. Saved meals must still be reachable.
    @MainActor
    func testHomeAtLargestTextSize() {
        app.terminate()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName",
                                "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        XCTAssertTrue(element("homeTitle").waitForExistence(timeout: 10))
        takeScreenshot("10-home-largest-text")

        for _ in 0..<4 where !(element("noSavedMeals").exists && element("noSavedMeals").isHittable) {
            app.swipeUp()
        }
        takeScreenshot("11-home-largest-text-scrolled")
        XCTAssertTrue(element("noSavedMeals").exists && element("noSavedMeals").isHittable)
    }

    // MARK: Helpers

    /// Finds an element by its accessibility identifier, whatever type it is.
    @MainActor
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    @MainActor
    private func waitForLabel(_ label: String, on item: XCUIElement,
                              file: StaticString = #filePath, line: UInt = #line) {
        let predicate = NSPredicate(format: "label == %@", label)
        let labelChanged = XCTNSPredicateExpectation(predicate: predicate, object: item)
        XCTAssertEqual(XCTWaiter().wait(for: [labelChanged], timeout: 5), .completed,
                       "Expected the label \"\(label)\"", file: file, line: line)
    }

    @MainActor
    private func waitForStep(_ step: Int, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element("stepLabel").waitForExistence(timeout: 5), file: file, line: line)
        waitForLabel("Question \(step) of 5", on: element("stepLabel"), file: file, line: line)
    }

    @MainActor
    private func choose(_ option: String) {
        let button = app.buttons["option-\(option)"]
        XCTAssertTrue(button.waitForExistence(timeout: 5), "Missing option: \(option)")
        button.tap()
    }

    @MainActor
    private func tapNext(toStep step: Int) {
        XCTAssertTrue(app.buttons["nextQuestion"].isEnabled)
        app.buttons["nextQuestion"].tap()
        waitForStep(step)
    }

    @MainActor
    private func answerQuestions(_ flavor: String, _ texture: String,
                                 _ temperature: String, _ heartiness: String) {
        // Next must be off before each choice. After Retake, this shows
        // that all four answers were cleared.
        for (index, choice) in [flavor, texture, temperature, heartiness].enumerated() {
            let step = index + 1
            waitForStep(step)
            XCTAssertFalse(app.buttons["nextQuestion"].isEnabled,
                           "Question \(step) already had an answer")
            choose(choice)
            tapNext(toStep: step + 1)
        }
    }

    @MainActor
    private func completeQuiz(_ flavor: String, _ texture: String, _ temperature: String,
                              _ heartiness: String, ingredient: String? = nil) {
        XCTAssertTrue(app.buttons["startQuiz"].waitForExistence(timeout: 10))
        app.buttons["startQuiz"].tap()
        answerQuestions(flavor, texture, temperature, heartiness)

        if let ingredient {
            let field = app.textFields["ingredientField"]
            XCTAssertTrue(field.waitForExistence(timeout: 5))
            field.tap()
            field.typeText(ingredient + "\n")  // Return closes the keyboard.
        }
        app.buttons["seeMatches"].tap()
    }

    /// Checks the names, percentages, order and number of results.
    @MainActor
    private func checkResults(_ expected: [(name: String, percent: String)],
                              file: StaticString = #filePath, line: UInt = #line) {
        for (index, meal) in expected.enumerated() {
            let row = element("result-\(index + 1)")
            XCTAssertTrue(row.waitForExistence(timeout: 5), file: file, line: line)
            XCTAssertTrue(row.label.contains(meal.name),
                          "Row \(index + 1) was: \(row.label)", file: file, line: line)
            XCTAssertTrue(row.label.contains(meal.percent),
                          "Row \(index + 1) was: \(row.label)", file: file, line: line)
        }
        XCTAssertFalse(element("result-\(expected.count + 1)").exists,
                       "Too many results", file: file, line: line)
    }

    /// Taps the navigation bar's back button.
    @MainActor
    private func goBack() {
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }

    @MainActor
    private func takeScreenshot(_ name: String) {
        // Let screen transitions finish first.
        Thread.sleep(forTimeInterval: 1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
