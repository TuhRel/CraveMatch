// ChoiceQuestionView.swift
// Shows one multiple-choice question. "Option" stands for the type of answer
// (Flavor, Texture, Temperature or Heartiness), so all four questions can use this view.

import SwiftUI

struct ChoiceQuestionView<Option: QuizOption>: View {
    let question: String

    // @Binding: QuizView owns the answer. Changing it here changes it there.
    @Binding var selection: Option?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question)
                .font(.title2)
                .fontWeight(.bold)
                .accessibilityIdentifier("question")

            ForEach(Array(Option.allCases), id: \.self) { option in
                let isSelected = selection == option

                Button {
                    selection = option
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: option.icon)
                            .frame(width: 28)
                            .accessibilityHidden(true)
                        Text(option.title)
                            .fontWeight(.medium)
                        Spacer()
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .accessibilityHidden(true)
                        }
                    }
                    .padding()
                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                    .background(isSelected ? Color.craveButton : Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("option-\(option.title)")
            }
        }
    }
}

#Preview {
    ChoiceQuestionView(question: "What flavor are you craving?",
                       selection: .constant(Flavor.spicy))
        .padding()
}
