import Foundation

enum LLMProvider: String, CaseIterable, Codable, Identifiable {
    case openAI = "OpenAI"
    case anthropic = "Anthropic"
    case gemini = "Gemini"
    case openAICompatible = "OpenAI Compatible"

    var id: String { rawValue }
}

struct LLMResult: Codable, Equatable {
    let word: String
    let definition: String
    let exampleSentence: String
    let phonetic: String

    enum CodingKeys: String, CodingKey {
        case word
        case definition
        case exampleSentence = "example_sentence"
        case phonetic
    }
}

struct FieldMapping: Codable, Equatable {
    var word: String
    var definition: String
    var exampleSentence: String
    var phonetic: String
}

struct AppSettings: Codable, Equatable {
    var provider: LLMProvider
    var apiBaseURL: String
    var model: String
    var systemPrompt: String
    var noteType: String
    var deckName: String
    var fieldMapping: FieldMapping

    static let `default` = AppSettings(
        provider: .openAI,
        apiBaseURL: "https://api.openai.com/v1",
        model: "gpt-4o-mini",
        systemPrompt: "Return a strict JSON object for a vocabulary card with word, definition, example_sentence, phonetic.",
        noteType: "Basic",
        deckName: "English Vocabulary",
        fieldMapping: FieldMapping(
            word: "Front",
            definition: "Back",
            exampleSentence: "Example",
            phonetic: "Phonetic"
        )
    )
}
