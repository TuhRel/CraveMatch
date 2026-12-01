// Models.swift
// The data types used by the quiz, the meal list and the results.
// This file has no SwiftUI code, so it can be tested without a simulator.

import Foundation

// MARK: - Quiz answers

/// What a multiple-choice quiz answer needs so one view can show any question.
protocol QuizOption: CaseIterable, Hashable {
    var title: String { get }
    var icon: String { get }  // SF Symbol name
}

enum Flavor: String, QuizOption {
    case savory = "Savory"
    case spicy = "Spicy"
    case sweet = "Sweet"
    case tangy = "Tangy"

    var title: String { rawValue }

    var icon: String {
        switch self {
        case .savory: return "fork.knife"
        case .spicy: return "flame.fill"
        case .sweet: return "heart.fill"
        case .tangy: return "bolt.fill"
        }
    }
}

enum Texture: String, QuizOption {
    case crunchy = "Crunchy"
    case creamy = "Creamy"
    case chewy = "Chewy"
    case tender = "Tender"

    var title: String { rawValue }

    var icon: String {
        switch self {
        case .crunchy: return "square.grid.3x3.fill"
        case .creamy: return "drop.fill"
        case .chewy: return "circle.grid.cross.fill"
        case .tender: return "leaf.fill"
        }
    }
}

enum Temperature: String, QuizOption {
    case hot = "Hot"
    case cold = "Cold"

    var title: String { rawValue }

    var icon: String {
        switch self {
        case .hot: return "sun.max.fill"
        case .cold: return "snowflake"
        }
    }
}

/// The cases go from least to most filling. Each one has a number, so the
/// matcher can tell how far apart two levels are.
enum Heartiness: Int, QuizOption {
    case light = 0
    case medium = 1
    case hearty = 2

    var title: String {
        switch self {
        case .light: return "Light"
        case .medium: return "Medium"
        case .hearty: return "Hearty"
        }
    }

    var icon: String {
        switch self {
        case .light: return "1.circle.fill"
        case .medium: return "2.circle.fill"
        case .hearty: return "3.circle.fill"
        }
    }
}

/// The user's answers. Each choice is optional because it starts unanswered.
struct QuizAnswers {
    var flavor: Flavor?
    var texture: Texture?
    var temperature: Temperature?
    var heartiness: Heartiness?
    var ingredient = ""  // optional, so a blank answer is fine
}

// MARK: - Meals and results

struct Meal: Identifiable, Hashable {
    let name: String
    let icon: String  // SF Symbol name
    let summary: String
    let flavors: Set<Flavor>
    let textures: Set<Texture>
    let temperature: Temperature
    let heartiness: Heartiness
    let ingredients: [String]

    var id: String { name }
}

/// One meal's score for a set of quiz answers.
struct MealMatch: Identifiable {
    let meal: Meal
    let points: Int
    let possiblePoints: Int
    let reasons: [String]

    var id: String { meal.id }

    /// Rounded for display only. Ranking and the 70% cutoff don't use it.
    var percent: Int {
        Int((Double(points) / Double(possiblePoints) * 100).rounded())
    }
}

struct MatchResults {
    let matches: [MealMatch]
    /// What the user typed, if no meal contains that ingredient.
    let ingredientNotFound: String?
}
