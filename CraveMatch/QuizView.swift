// QuizView.swift
// Shows the quiz one question at a time.

import SwiftUI

struct QuizView: View {
    // @Binding: HomeView owns this list. QuizView passes it on to the results.
    @Binding var savedMeals: [Meal]

    // @State: QuizView owns the answers and the current step.
    @State private var answers = QuizAnswers()
    @State private var currentStep = 1

    private let totalSteps = 5

    /// Next stays off until the current question is answered.
    private var canContinue: Bool {
        switch currentStep {
        case 1: return answers.flavor != nil
        case 2: return answers.texture != nil
        case 3: return answers.temperature != nil
        case 4: return answers.heartiness != nil
        default: return true  // the ingredient is optional
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            ProgressView(value: Double(currentStep), total: Double(totalSteps))

            Text("Question \(currentStep) of \(totalSteps)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("stepLabel")

            ScrollView {
                currentQuestion
            }

            HStack(spacing: 12) {
                Button("Back") {
                    currentStep -= 1
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(currentStep == 1)
                .accessibilityHint("Goes to the previous question")
                .accessibilityIdentifier("previousQuestion")

                if currentStep < totalSteps {
                    Button("Next") {
                        currentStep += 1
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!canContinue)
                    .accessibilityIdentifier("nextQuestion")
                } else {
                    NavigationLink("See My Matches") {
                        ResultsView(answers: $answers,
                                    currentStep: $currentStep,
                                    savedMeals: $savedMeals)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!answers.isComplete)
                    .accessibilityIdentifier("seeMatches")
                }
            }
        }
        .padding()
        .navigationTitle("Craving Quiz")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Each question gets a binding ($) to the one answer it can change.
    @ViewBuilder
    private var currentQuestion: some View {
        switch currentStep {
        case 1:
            ChoiceQuestionView(question: "What flavor are you craving?",
                               selection: $answers.flavor)
        case 2:
            ChoiceQuestionView(question: "What texture sounds best?",
                               selection: $answers.texture)
        case 3:
            ChoiceQuestionView(question: "Hot or cold?",
                               selection: $answers.temperature)
        case 4:
            ChoiceQuestionView(question: "How filling should it be?",
                               selection: $answers.heartiness)
        default:
            IngredientQuestionView(ingredient: $answers.ingredient)
        }
    }
}

#Preview {
    NavigationStack {
        QuizView(savedMeals: .constant([]))
    }
}
