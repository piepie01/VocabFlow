import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: SettingsStore
    @State private var apiKeyInput = ""
    @State private var hasStoredKey = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Provider")) {
                    Picker("Provider", selection: $store.settings.provider) {
                        ForEach(LLMProvider.allCases) { provider in
                            Text(provider.rawValue).tag(provider)
                        }
                    }

                    TextField("API Base URL", text: $store.settings.apiBaseURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("Model", text: $store.settings.model)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section(header: Text("API Key"), footer: Text(hasStoredKey ? "Key stored in Keychain." : "No key stored.")) {
                    SecureField("Enter API Key", text: $apiKeyInput)
                    HStack {
                        Button("Save Key") {
                            guard !apiKeyInput.isEmpty else { return }
                            store.setApiKey(apiKeyInput)
                            apiKeyInput = ""
                            refreshKeyState()
                        }
                        Spacer()
                        Button("Clear") {
                            store.clearApiKey()
                            refreshKeyState()
                        }
                        .foregroundColor(.red)
                    }
                }

                Section(header: Text("Prompt")) {
                    TextEditor(text: $store.settings.systemPrompt)
                        .frame(minHeight: 120)
                }

                Section(header: Text("Anki")) {
                    TextField("Note Type", text: $store.settings.noteType)
                    TextField("Deck", text: $store.settings.deckName)
                }

                Section(header: Text("Field Mapping")) {
                    TextField("Word", text: $store.settings.fieldMapping.word)
                    TextField("Definition", text: $store.settings.fieldMapping.definition)
                    TextField("Example", text: $store.settings.fieldMapping.exampleSentence)
                    TextField("Phonetic", text: $store.settings.fieldMapping.phonetic)
                }
            }
            .navigationTitle("VocabFlow")
            .onAppear {
                refreshKeyState()
            }
        }
    }

    private func refreshKeyState() {
        hasStoredKey = store.apiKey() != nil
    }
}
