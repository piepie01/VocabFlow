import Foundation
import Combine
import UIKit

@MainActor
final class ShareViewModel: ObservableObject {
    @Published var inputText: String
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var result: LLMResult?

    private let store: SettingsStore
    private weak var extensionContext: NSExtensionContext?

    init(inputText: String, store: SettingsStore = .shared, extensionContext: NSExtensionContext?) {
        self.inputText = inputText
        self.store = store
        self.extensionContext = extensionContext
    }

    func generate() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "No text found."
            return
        }

        guard let apiKey = store.apiKey() else {
            errorMessage = "Missing API key. Configure it in the main app."
            return
        }

        isLoading = true
        errorMessage = nil

        let client = LLMClient(settings: store.settings, apiKey: apiKey)
        let context = inputText
        let word = inputText

        Task {
            do {
                let result = try await client.generateCard(word: word, context: context)
                self.result = result
                self.isLoading = false
            } catch {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func sendToAnki() {
        guard let result else { return }
        let builder = AnkiURLBuilder(
            deckName: store.settings.deckName,
            noteType: store.settings.noteType,
            fieldMapping: store.settings.fieldMapping
        )

        let sourceApp = sourceApplication()
        let url = builder.buildURL(result: result, xSuccess: sourceApp)

        guard let url else {
            errorMessage = "Failed to build Anki URL."
            return
        }

        extensionContext?.open(url, completionHandler: { _ in
            self.extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
        })
    }

    private func sourceApplication() -> String? {
        guard let items = extensionContext?.inputItems as? [NSExtensionItem] else { return nil }
        for item in items {
            if let source = item.userInfo?[NSExtensionItemSourceApplicationKey] as? String {
                return "\(source)://"
            }
        }
        return nil
    }
}
