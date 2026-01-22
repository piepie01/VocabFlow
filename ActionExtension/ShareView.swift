import SwiftUI

struct ShareView: View {
    @ObservedObject var viewModel: ShareViewModel

    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView("Generating...")
                        .padding()
                } else {
                    content
                }
            }
            .navigationTitle("VocabFlow")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.result != nil {
                        Button("Send to Anki") {
                            viewModel.sendToAnki()
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        Form {
            Section(header: Text("Captured Text")) {
                TextEditor(text: $viewModel.inputText)
                    .frame(minHeight: 90)
            }

            if let error = viewModel.errorMessage {
                Section {
                    Text(error)
                        .foregroundColor(.red)
                }
            }

            if viewModel.result == nil {
                Button("Generate Card") {
                    viewModel.generate()
                }
            } else {
                Section(header: Text("Card Preview")) {
                    TextField("Word", text: binding("word"))
                    TextField("Phonetic", text: binding("phonetic"))
                    TextEditor(text: binding("definition"))
                        .frame(minHeight: 80)
                    TextEditor(text: binding("exampleSentence"))
                        .frame(minHeight: 80)
                }
            }
        }
    }

    private func binding(_ key: String) -> Binding<String> {
        Binding(
            get: {
                switch key {
                case "word": return viewModel.result?.word ?? ""
                case "definition": return viewModel.result?.definition ?? ""
                case "exampleSentence": return viewModel.result?.exampleSentence ?? ""
                case "phonetic": return viewModel.result?.phonetic ?? ""
                default: return ""
                }
            },
            set: { newValue in
                guard var result = viewModel.result else { return }
                switch key {
                case "word": result = LLMResult(word: newValue, definition: result.definition, exampleSentence: result.exampleSentence, phonetic: result.phonetic)
                case "definition": result = LLMResult(word: result.word, definition: newValue, exampleSentence: result.exampleSentence, phonetic: result.phonetic)
                case "exampleSentence": result = LLMResult(word: result.word, definition: result.definition, exampleSentence: newValue, phonetic: result.phonetic)
                case "phonetic": result = LLMResult(word: result.word, definition: result.definition, exampleSentence: result.exampleSentence, phonetic: newValue)
                default: break
                }
                viewModel.result = result
            }
        )
    }
}
