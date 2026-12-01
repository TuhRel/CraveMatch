// IngredientQuestionView.swift
// The last quiz question. It's optional and gives a bonus to meals with that ingredient.
// It doesn't filter out allergens.

import SwiftUI

struct IngredientQuestionView: View {
    // @Binding: typing here updates the answers in QuizView.
    @Binding var ingredient: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Craving a certain ingredient?")
                .font(.title2)
                .fontWeight(.bold)
                .accessibilityIdentifier("question")

            Text("This is optional. Meals with this ingredient get a bonus.")
                .foregroundStyle(.secondary)

            TextField("For example, cheese", text: $ingredient)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .accessibilityIdentifier("ingredientField")
        }
    }
}

#Preview {
    IngredientQuestionView(ingredient: .constant("cheese"))
        .padding()
}
