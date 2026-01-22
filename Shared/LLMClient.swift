import Foundation

struct LLMClient {
    struct LLMError: Error, LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    let settings: AppSettings
    let apiKey: String

    func generateCard(word: String, context: String) async throws -> LLMResult {
        let prompt = """
Word or phrase: \(word)
Context: \(context)
"""

        let (request, responseParser) = try makeRequest(prompt: prompt)
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            throw LLMError(message: "LLM request failed.")
        }

        let content = try responseParser(data)
        return try decodeLLMResult(from: content)
    }

    private func makeRequest(prompt: String) throws -> (URLRequest, (Data) throws -> String) {
        guard let baseURL = URL(string: settings.apiBaseURL) else {
            throw LLMError(message: "Invalid API base URL.")
        }

        switch settings.provider {
        case .openAI, .openAICompatible:
            let url = baseURL.appendingPathComponent("chat/completions")
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body: [String: Any] = [
                "model": settings.model,
                "response_format": ["type": "json_object"],
                "messages": [
                    ["role": "system", "content": settings.systemPrompt],
                    ["role": "user", "content": prompt]
                ]
            ]

            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let parser: (Data) throws -> String = { data in
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                let choices = json?["choices"] as? [[String: Any]]
                let message = choices?.first?["message"] as? [String: Any]
                guard let content = message?["content"] as? String else {
                    throw LLMError(message: "Unexpected OpenAI response.")
                }
                return content
            }
            return (request, parser)

        case .anthropic:
            let url = baseURL.appendingPathComponent("messages")
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body: [String: Any] = [
                "model": settings.model,
                "max_tokens": 512,
                "system": settings.systemPrompt,
                "messages": [
                    ["role": "user", "content": prompt]
                ]
            ]

            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let parser: (Data) throws -> String = { data in
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                let content = json?["content"] as? [[String: Any]]
                guard let text = content?.first?["text"] as? String else {
                    throw LLMError(message: "Unexpected Anthropic response.")
                }
                return text
            }
            return (request, parser)

        case .gemini:
            let url = baseURL
                .appendingPathComponent("models")
                .appendingPathComponent(settings.model)
                .appendingPathComponent("generateContent")

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")

            let body: [String: Any] = [
                "contents": [
                    ["role": "user", "parts": [["text": "\(settings.systemPrompt)\n\n\(prompt)"]]]
                ]
            ]

            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let parser: (Data) throws -> String = { data in
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                let candidates = json?["candidates"] as? [[String: Any]]
                let content = candidates?.first?["content"] as? [String: Any]
                let parts = content?["parts"] as? [[String: Any]]
                guard let text = parts?.first?["text"] as? String else {
                    throw LLMError(message: "Unexpected Gemini response.")
                }
                return text
            }
            return (request, parser)
        }
    }

    private func decodeLLMResult(from text: String) throws -> LLMResult {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let jsonData = extractJSON(from: trimmed).data(using: .utf8) else {
            throw LLMError(message: "LLM output did not contain JSON.")
        }

        do {
            return try JSONDecoder().decode(LLMResult.self, from: jsonData)
        } catch {
            throw LLMError(message: "Failed to parse JSON: \(error.localizedDescription)")
        }
    }

    private func extractJSON(from text: String) -> String {
        if text.first == "{" && text.last == "}" {
            return text
        }

        guard let start = text.firstIndex(of: "{"), let end = text.lastIndex(of: "}") else {
            return text
        }
        return String(text[start...end])
    }
}
