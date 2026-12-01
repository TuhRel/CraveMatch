// HomeView.swift
// The first screen. It starts the quiz and lists the saved meals.

import SwiftUI

struct HomeView: View {
    // @State: HomeView owns the saved meals. The other screens get a @Binding
    // to this same list, so saving a meal in MealDetailView updates Home.
    // The list is only kept while the app is running.
    @State private var savedMeals: [Meal] = []

    var body: some View {
        // This is the app's only NavigationStack. Every NavigationLink uses it.
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.craveGlow, Color(.systemBackground)],
                               startPoint: .top,
                               endPoint: .center)
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)

                    Text("CraveMatch")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .accessibilityIdentifier("homeTitle")

                    Text("Tell us what you're craving and we'll find your closest meal matches.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    NavigationLink("Start Quiz") {
                        // $savedMeals passes a binding, not a copy.
                        QuizView(savedMeals: $savedMeals)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("startQuiz")

                    savedMealsList
                }
                .padding()
            }
        }
    }

    private var savedMealsList: some View {
        List {
            Section("Saved Meals") {
                if savedMeals.isEmpty {
                    Text("No saved meals yet. Take the quiz to find one!")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("noSavedMeals")
                } else {
                    ForEach(savedMeals) { meal in
                        Label(meal.name, systemImage: meal.icon)
                            .accessibilityElement(children: .combine)
                            .accessibilityIdentifier("saved-\(meal.name)")
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
    }
}

#Preview {
    HomeView()
}
