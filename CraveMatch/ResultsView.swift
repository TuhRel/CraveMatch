// ResultsView.swift
// Lists the best two or three meals, closest match first.

import SwiftUI

struct ResultsView: View {
    // @Binding: QuizView owns the answers and step, so Retake Quiz can reset them.
    @Binding var answers: QuizAnswers
    @Binding var currentStep: Int

    // @Binding: HomeView owns this list. It's passed on to MealDetailView.
    @Binding var savedMeals: [Meal]

    @Environment(\.dismiss) private var dismiss

    // @State: ResultsView owns the results it shows. They're calculated when
    // the screen appears. Retake Quiz clears the answers, but these results
    // stay on screen until it closes.
    @State private var results = MatchResults(matches: [], ingredientNotFound: nil)

    var body: some View {
        List {
            if let ingredient = results.ingredientNotFound {
                Section {
                    Label("No meals have \"\(ingredient)\", so we used your other answers.",
                          systemImage: "info.circle")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("ingredientNotFound")
                }
            }

            Section("Closest match first") {
                ForEach(Array(results.matches.enumerated()), id: \.element.id) { index, match in
                    NavigationLink {
                        MealDetailView(match: match, savedMeals: $savedMeals)
                    } label: {
                        MatchRow(rank: index + 1, match: match)
                    }
                    .accessibilityIdentifier("result-\(index + 1)")
                }
            }

            Section {
                Button("Retake Quiz", systemImage: "arrow.counterclockwise") {
                    answers = QuizAnswers()
                    currentStep = 1
                    dismiss()  // goes back to the quiz
                }
                .accessibilityIdentifier("retakeQuiz")
            }
        }
        .navigationTitle("Your Matches")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            results = MealMatcher.findMatches(for: answers)
        }
    }
}

/// One row in the results: rank, icon, name, reasons and percentage.
struct MatchRow: View {
    let rank: Int
    let match: MealMatch

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.craveButton)
                .clipShape(Circle())

            Image(systemName: match.meal.icon)
                .foregroundStyle(Color.accentColor)
                .frame(width: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(match.meal.name)
                    .font(.headline)
                Text(match.reasons.joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(match.percent)%")
                .font(.headline)
                .foregroundStyle(Color.accentColor)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        ResultsView(answers: .constant(QuizAnswers(flavor: .spicy, texture: .crunchy,
                                                   temperature: .hot, heartiness: .hearty)),
                    currentStep: .constant(5),
                    savedMeals: .constant([]))
    }
}
