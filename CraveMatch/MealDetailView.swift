// MealDetailView.swift
// Shows one meal and why it matched, with a button to save or remove it.

import SwiftUI

struct MealDetailView: View {
    let match: MealMatch

    // @Binding: this is HomeView's list, passed through QuizView and ResultsView.
    // Adding or removing a meal here also updates Home.
    @Binding var savedMeals: [Meal]

    private var isSaved: Bool {
        savedMeals.contains(match.meal)
    }

    var body: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: match.meal.icon)
                            .font(.system(size: 56))
                            .foregroundStyle(Color.accentColor)
                            .accessibilityHidden(true)
                        Text(match.meal.name)
                            .font(.title)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .accessibilityIdentifier("mealName")
                        Text("\(match.percent)% match")
                            .font(.headline)
                            .foregroundStyle(Color.accentColor)
                        Text(match.meal.summary)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                }

                Section("Why it matched") {
                    ForEach(match.reasons, id: \.self) { reason in
                        Label(reason, systemImage: "checkmark.circle.fill")
                    }
                }

                Section("Main ingredients") {
                    Text(match.meal.ingredients.joined(separator: ", ").capitalized)
                }
            }

            Button(isSaved ? "Remove from Saved" : "Save Meal") {
                if isSaved {
                    savedMeals.removeAll { $0.id == match.meal.id }
                } else {
                    savedMeals.append(match.meal)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding()
            .accessibilityIdentifier("saveButton")
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Meal Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MealDetailView(match: MealMatch(meal: MealData.meals[0], points: 90,
                                        possiblePoints: 90,
                                        reasons: ["Savory", "Creamy", "Hot", "Hearty"]),
                       savedMeals: .constant([]))
    }
}
