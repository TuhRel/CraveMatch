// main.swift
// Tests for the quiz matching code. They don't need SwiftUI or a simulator.
// The README shows how to run them. Exits with code 1 if any test fails.

import Foundation

func runLogicTests() -> Int {
    var passed = 0
    var failed = 0

    func check<Value: Equatable>(_ name: String, _ actual: Value, _ expected: Value) {
        if actual == expected {
            passed += 1
        } else {
            failed += 1
            print("FAIL: \(name)\n  expected: \(expected)\n  actual:   \(actual)")
        }
    }

    func answers(_ flavor: Flavor, _ texture: Texture, _ temperature: Temperature,
                 _ heartiness: Heartiness, _ ingredient: String = "") -> QuizAnswers {
        QuizAnswers(flavor: flavor, texture: texture, temperature: temperature,
                    heartiness: heartiness, ingredient: ingredient)
    }

    /// Turns results into text like "Tacos 89%", so order and scores are checked together.
    func shown(_ answers: QuizAnswers) -> [String] {
        MealMatcher.findMatches(for: answers).matches.map { "\($0.meal.name) \($0.percent)%" }
    }

    /// Scores one made-up meal, so each rule can be tested separately.
    func scoreTestMeal(_ answers: QuizAnswers) -> MealMatch? {
        let meal = Meal(name: "Test Meal", icon: "fork.knife", summary: "",
                        flavors: [.spicy, .sweet], textures: [.crunchy, .chewy],
                        temperature: .hot, heartiness: .hearty,
                        ingredients: ["BLUEBERRIES"])
        return MealMatcher.findMatches(for: answers, in: [meal]).matches.first
    }

    // MARK: Expected results from the approved plan

    check("Spicy, crunchy, hot, hearty",
          shown(answers(.spicy, .crunchy, .hot, .hearty)),
          ["Fried Chicken Sandwich 100%", "Crunchy Beef Tacos 89%", "Spicy Ramen 78%"])
    check("Padded, capitalized ingredient; tie; exact 70% cutoff",
          shown(answers(.spicy, .crunchy, .hot, .hearty, " Cheese ")),
          ["Crunchy Beef Tacos 90%", "Fried Chicken Sandwich 90%", "Spicy Ramen 70%"])
    check("Unknown ingredient doesn't change the ranking",
          shown(answers(.spicy, .crunchy, .hot, .hearty, "dragonfruit")),
          ["Fried Chicken Sandwich 100%", "Crunchy Beef Tacos 89%", "Spicy Ramen 78%"])
    check("A weak third match is hidden",
          shown(answers(.sweet, .creamy, .cold, .light)),
          ["Berry Yogurt Parfait 100%", "Acai Bowl 89%"])
    check("A tie for second place is alphabetical",
          shown(answers(.savory, .creamy, .hot, .hearty)),
          ["Mac and Cheese 100%", "Fried Chicken Sandwich 78%", "Tomato Soup 78%"])
    check("The second match is shown even below 70%",
          shown(answers(.sweet, .chewy, .cold, .hearty)),
          ["Blueberry Pancakes 78%", "Acai Bowl 67%"])

    // MARK: Each scoring rule

    check("All four choices match", scoreTestMeal(answers(.spicy, .crunchy, .hot, .hearty))?.points, 90)
    check("A meal's other flavor and texture also match",
          scoreTestMeal(answers(.sweet, .chewy, .hot, .hearty))?.points, 90)
    check("Wrong flavor loses 30", scoreTestMeal(answers(.savory, .crunchy, .hot, .hearty))?.points, 60)
    check("Wrong texture loses 20", scoreTestMeal(answers(.spicy, .creamy, .hot, .hearty))?.points, 70)
    check("Wrong temperature loses 20", scoreTestMeal(answers(.spicy, .crunchy, .cold, .hearty))?.points, 70)
    check("One filling level away earns 10", scoreTestMeal(answers(.spicy, .crunchy, .hot, .medium))?.points, 80)
    check("Two filling levels away earns 0", scoreTestMeal(answers(.spicy, .crunchy, .hot, .light))?.points, 70)

    // MARK: Ingredient

    let partial = scoreTestMeal(answers(.spicy, .crunchy, .hot, .hearty, "BERRIES"))
    check("Part of an ingredient earns 10", partial?.points, 100)
    check("A found ingredient makes 100 points possible", partial?.possiblePoints, 100)
    let blank = scoreTestMeal(answers(.spicy, .crunchy, .hot, .hearty, " \n "))
    check("Spaces only count as blank", blank?.points, 90)
    check("A blank ingredient leaves 90 points possible", blank?.possiblePoints, 90)
    check("A blank ingredient shows no message",
          MealMatcher.findMatches(for: answers(.spicy, .crunchy, .hot, .hearty, " \n ")).ingredientNotFound, nil)
    check("A found ingredient shows no message",
          MealMatcher.findMatches(for: answers(.spicy, .crunchy, .hot, .hearty, "cheese")).ingredientNotFound, nil)
    check("The not-found message uses the trimmed text",
          MealMatcher.findMatches(for: answers(.spicy, .crunchy, .hot, .hearty, " Dragonfruit ")).ingredientNotFound,
          "Dragonfruit")
    check("An unknown ingredient leaves 90 points possible",
          scoreTestMeal(answers(.spicy, .crunchy, .hot, .hearty, "dragonfruit"))?.possiblePoints, 90)

    // MARK: Reasons

    check("Every matching answer is listed as a reason",
          scoreTestMeal(answers(.spicy, .crunchy, .hot, .hearty, " berries "))?.reasons,
          ["Spicy", "Crunchy", "Hot", "Hearty", "Contains blueberries"])
    let appleMatches = MealMatcher.findMatches(for: answers(.sweet, .crunchy, .hot, .hearty, "apple")).matches
    check("\"apple\" matches pineapple, and the reason says pineapple",
          appleMatches.first?.reasons.last, "Contains pineapple")
    check("A near match for filling says so",
          scoreTestMeal(answers(.spicy, .creamy, .hot, .medium))?.reasons,
          ["Spicy", "Hot", "Close to Medium"])
    check("Answers that don't match aren't listed",
          scoreTestMeal(answers(.savory, .creamy, .cold, .light))?.reasons, [])

    // MARK: Unfinished quiz

    let complete = answers(.spicy, .crunchy, .hot, .hearty)
    check("A finished quiz is complete", complete.isComplete, true)
    var missing = complete
    missing.flavor = nil
    check("Missing flavor: not complete", missing.isComplete, false)
    check("Missing flavor: no results", shown(missing), [])
    missing = complete
    missing.texture = nil
    check("Missing texture: not complete", missing.isComplete, false)
    check("Missing texture: no results", shown(missing), [])
    missing = complete
    missing.temperature = nil
    check("Missing temperature: not complete", missing.isComplete, false)
    check("Missing temperature: no results", shown(missing), [])
    missing = complete
    missing.heartiness = nil
    check("Missing filling level: not complete", missing.isComplete, false)
    check("Missing filling level: no results", shown(missing), [])

    // MARK: Every possible set of answers

    var answerSets = 0
    var perfectMatches = 0
    var threeMealSets = 0
    var twoMealSets = 0
    var lowestFirst = 100
    var lowestSecond = 100
    var firstPlaceMeals = Set<String>()

    for flavor in Flavor.allCases {
        for texture in Texture.allCases {
            for temperature in Temperature.allCases {
                for heartiness in Heartiness.allCases {
                    let matches = MealMatcher.findMatches(
                        for: answers(flavor, texture, temperature, heartiness)).matches
                    answerSets += 1
                    if matches.count == 3 { threeMealSets += 1 }
                    if matches.count == 2 { twoMealSets += 1 }
                    if matches.count >= 2 {
                        lowestFirst = min(lowestFirst, matches[0].percent)
                        lowestSecond = min(lowestSecond, matches[1].percent)
                        firstPlaceMeals.insert(matches[0].meal.name)
                        if matches[0].percent == 100 { perfectMatches += 1 }
                    }
                }
            }
        }
    }

    check("There are 18 meals with different names", Set(MealData.meals.map(\.name)).count, 18)
    check("All 96 answer sets were tested", answerSets, 96)
    check("Sets with a 100% match", perfectMatches, 37)
    check("Sets that show three meals", threeMealSets, 45)
    check("Sets that show two meals", twoMealSets, 51)
    check("Lowest first-place score", lowestFirst, 78)
    check("Lowest second-place score", lowestSecond, 67)
    check("Every meal comes first at least once", firstPlaceMeals.count, 18)

    print("\(passed) passed, \(failed) failed")
    return failed
}

exit(runLogicTests() == 0 ? 0 : 1)
