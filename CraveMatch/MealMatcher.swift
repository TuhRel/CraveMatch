// MealMatcher.swift
// Scores every meal against the quiz answers and returns the best matches.
//
// Flavor 30 + texture 20 + temperature 20 + filling level 20 = 90 points.
// An ingredient adds 10 more points, but only if at least one meal has it.

import Foundation

extension QuizAnswers {
    /// True when all four multiple-choice questions are answered.
    var isComplete: Bool {
        flavor != nil && texture != nil && temperature != nil && heartiness != nil
    }
}

enum MealMatcher {
    static let flavorPoints = 30
    static let texturePoints = 20
    static let temperaturePoints = 20
    static let heartinessPoints = 20
    static let closeHeartinessPoints = 10
    static let ingredientPoints = 10

    /// A third meal is shown only if it scores at least this percentage.
    static let thirdMealMinimumPercent = 70

    /// Returns the best two or three meals, closest match first.
    /// Returns no meals if the quiz isn't finished.
    static func findMatches(for answers: QuizAnswers,
                            in meals: [Meal] = MealData.meals) -> MatchResults {
        guard answers.isComplete else {
            return MatchResults(matches: [], ingredientNotFound: nil)
        }

        let ingredient = answers.ingredient.trimmingCharacters(in: .whitespacesAndNewlines)
        let ingredientFound = meals.contains { matchingIngredient(for: ingredient, in: $0) != nil }

        let ranked = meals
            .map { score($0, for: answers, ingredient: ingredient, countIngredient: ingredientFound) }
            .sorted { first, second in
                // Ties are alphabetical, so the same answers always give the same order.
                if first.points == second.points {
                    return first.meal.name < second.meal.name
                }
                return first.points > second.points
            }

        var matches = Array(ranked.prefix(2))
        if ranked.count > 2 {
            let third = ranked[2]
            // Compare the exact score, not the rounded percentage.
            if third.points * 100 >= third.possiblePoints * thirdMealMinimumPercent {
                matches.append(third)
            }
        }

        let notFound = !ingredient.isEmpty && !ingredientFound
        return MatchResults(matches: matches, ingredientNotFound: notFound ? ingredient : nil)
    }

    /// Adds up one meal's points and records why it earned them.
    private static func score(_ meal: Meal, for answers: QuizAnswers,
                              ingredient: String, countIngredient: Bool) -> MealMatch {
        var points = 0
        var reasons: [String] = []

        if let flavor = answers.flavor, meal.flavors.contains(flavor) {
            points += flavorPoints
            reasons.append(flavor.title)
        }

        if let texture = answers.texture, meal.textures.contains(texture) {
            points += texturePoints
            reasons.append(texture.title)
        }

        if let temperature = answers.temperature, meal.temperature == temperature {
            points += temperaturePoints
            reasons.append(temperature.title)
        }

        if let heartiness = answers.heartiness {
            let levelsApart = abs(meal.heartiness.rawValue - heartiness.rawValue)
            if levelsApart == 0 {
                points += heartinessPoints
                reasons.append(heartiness.title)
            } else if levelsApart == 1 {
                points += closeHeartinessPoints
                reasons.append("Close to \(heartiness.title)")
            }
        }

        var possiblePoints = flavorPoints + texturePoints + temperaturePoints + heartinessPoints
        if countIngredient {
            possiblePoints += ingredientPoints
            if let match = matchingIngredient(for: ingredient, in: meal) {
                points += ingredientPoints
                // Show the meal's ingredient, not the typed text. "apple" also
                // matches "pineapple", so the reason needs to say "pineapple".
                reasons.append("Contains \(match.lowercased())")
            }
        }

        return MealMatch(meal: meal, points: points,
                         possiblePoints: possiblePoints, reasons: reasons)
    }

    /// Returns the meal's first ingredient that matches the typed text, or nil if none do.
    /// Ignores upper/lower case and allows partial matches ("berries" finds "blueberries").
    /// Blank text never matches.
    private static func matchingIngredient(for ingredient: String, in meal: Meal) -> String? {
        let searchText = ingredient.lowercased()
        guard !searchText.isEmpty else { return nil }
        return meal.ingredients.first { $0.lowercased().contains(searchText) }
    }
}
