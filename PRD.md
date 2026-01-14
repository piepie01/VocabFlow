# Product Requirement Document: VocabFlow

**Project Name:** VocabFlow  
**Platform:** iOS (Swift/SwiftUI)  
**Primary Integration:** AnkiMobile via URL Scheme  
**AI Integration:** Custom LLM API (OpenAI, Gemini, etc.)

---

## 1. Executive Summary
VocabFlow is an iOS utility designed to eliminate the friction of manual vocabulary capture. It allows users to highlight a word in any app and, via the iOS Share Sheet, automatically generate an AI-powered definition and example sentence which is then pre-filled into the AnkiMobile app for rapid card creation.

---

## 2. User Experience (UX) Flow
1. **Selection:** User selects a difficult word/phrase in Safari, Kindle, or any text-based app.
2. **Share:** User taps the **Share** button from the iOS system menu.
3. **Trigger:** User selects **VocabFlow** from the Share Sheet.
4. **Processing (Overlay):** - A modal view appears over the current app.
   - The app sends the word + surrounding context to the LLM.
   - A loading indicator is shown.
5. **Review/Edit:** The generated card content (Front/Back) is displayed. The user can manually edit the text if needed.
6. **Handover:** User taps **"Send to Anki"**.
7. **Confirmation:** AnkiMobile opens with fields pre-filled. User taps "Add."
8. **Return:** User is automatically returned to the original app (via x-callback-url).

---

## 3. Functional Requirements

### 3.1 Main Container App (Configuration)
* **API Settings:** Secure storage for LLM API keys (OpenAI, Gemini, or Anthropic) using iOS Keychain.
* **Anki Mapping:** - Configuration for **Note Type** (e.g., "Basic").
    - Configuration for **Target Deck** (e.g., "English Vocabulary").
    - **Field Mapping:** Logic to map LLM output keys to specific Anki field names.
* **Prompt Engineering:** A text field to customize the "System Prompt" (e.g., "Translate to my native language and provide an IPA phonetic spelling").

### 3.2 Action Extension (The Capture Tool)
* **Text Input:** Capability to receive highlighted text from the `NSExtensionContext`.
* **API Client:** Lightweight networking layer to call the LLM API using `URLSession`.
* **UI View:** A SwiftUI-based overlay that is responsive and supports Dark Mode.

### 3.3 Anki Integration Logic
* **URL Constructor:** A utility to percent-encode text and build the `anki://x-callback-url/addnote` string.
* **Callback Support:** Implementation of `x-success` parameters to ensure a smooth transition back to the source app after card creation.

---

## 4. Technical Specifications

### 4.1 System Architecture
* **Frontend:** SwiftUI.
* **Data Storage:** `UserDefaults` with App Groups (to share settings between the main app and the extension).
* **Security:** `SwiftKeychainWrapper` or native `Security` framework for API key encryption.

### 4.2 LLM JSON Schema Requirement
The app will prompt the LLM to return a strict JSON format to ensure reliable parsing:
```json
{
  "word": "string",
  "definition": "string",
  "example_sentence": "string",
  "phonetic": "string"
}

## 5. Success Metrics
* Speed: From Share Sheet tap to Anki handover in under 3 seconds (network dependent).
* Reliability: 95%+ success rate in LLM JSON parsing.
* Friction Reduction: Reduce the number of taps to create a card from ~15 (manual) to 4 (VocabFlow).

## 6. Future Roadmap (v2.0)
* Image Capture: Use OCR to extract words from physical books via the camera.
* Contextual Learning: Automatically grab the entire paragraph surrounding the word to improve LLM definition accuracy.
* Audio: Generate and attach TTS (Text-to-Speech) audio files to the Anki card.
