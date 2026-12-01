# CraveMatch

CraveMatch is a SwiftUI app for iPhone that helps you decide what to eat. You take a short quiz about what you're craving, and it suggests two or three meals, with the closest match first. Each result shows a match percentage and the reasons it matched.

## Features

- Five-step quiz: flavor, texture, temperature, how filling the meal should be, and an optional ingredient
- Ranked results, with a bonus for meals that contain your ingredient
- Meal details, with a button to save or remove the meal
- Saved meals on the Home screen (cleared when the app closes)
- Retake Quiz, which clears your answers and starts over

The ingredient question **doesn't filter out allergens**. Don't use this app to make allergy decisions.

## Run the app

1. Open `CraveMatch.xcodeproj` in Xcode. The minimum version is iOS 17. The simulator tests use the newest iOS version on GitHub's cloud Mac, so iOS 17 itself hasn't been tested.
2. Choose the **CraveMatch** scheme and an iPhone simulator.
3. Press **Run** (Command-R).

To run the simulator tests, press Command-U.

## How matching works

| Answer | Points |
|---|---|
| Flavor matches | 30 |
| Texture matches | 20 |
| Temperature matches | 20 |
| Filling level | 20 for an exact match, 10 if one level away |
| Contains the ingredient | 10 |

The percentage is the points earned divided by the points possible. The ingredient only counts if at least one meal contains it. Partial words also match, so "apple" finds "pineapple". The reason shows the meal's actual ingredient. The top two meals are always shown, and a third is added if it scores at least 70%. Ties are in alphabetical order.

## How the screens share data

| Data | Owner (`@State`) | Shared with (`@Binding`) |
|---|---|---|
| `savedMeals` | `HomeView` | `QuizView`, `ResultsView`, `MealDetailView` |
| `answers` | `QuizView` | `ResultsView` gets all the answers; each question view gets one |
| `currentStep` | `QuizView` | `ResultsView` |
| `results` | `ResultsView` | Not shared. Calculated when the screen appears. |

Outside of previews, `HomeView` has the only `NavigationStack`. Each `NavigationLink` opens the next screen: Home → Quiz → Results → Meal Details.

## Test the matching code

These tests don't need Xcode. With Swift installed, run this from the repo's main folder:

```
swiftc CraveMatch/Models.swift CraveMatch/MealData.swift CraveMatch/MealMatcher.swift LogicTests/main.swift -o LogicTests.exe
./LogicTests.exe
```

They cover the scoring rules and all 96 combinations of the four multiple-choice answers.
