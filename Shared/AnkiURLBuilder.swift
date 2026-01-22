import Foundation

struct AnkiURLBuilder {
    let deckName: String
    let noteType: String
    let fieldMapping: FieldMapping

    func buildURL(result: LLMResult, xSuccess: String?) -> URL? {
        let fieldPairs = [
            fieldMapping.word: result.word,
            fieldMapping.definition: result.definition,
            fieldMapping.exampleSentence: result.exampleSentence,
            fieldMapping.phonetic: result.phonetic
        ]

        let fieldsValue = fieldPairs
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")

        var components = URLComponents()
        components.scheme = "anki"
        components.host = "x-callback-url"
        components.path = "/addnote"

        var items: [URLQueryItem] = [
            URLQueryItem(name: "deck", value: deckName),
            URLQueryItem(name: "type", value: noteType),
            URLQueryItem(name: "flds", value: fieldsValue)
        ]

        if let xSuccess, !xSuccess.isEmpty {
            items.append(URLQueryItem(name: "x-success", value: xSuccess))
        }

        components.queryItems = items
        return components.url
    }
}
