# VocabFlow

VocabFlow is an iOS share-sheet utility that turns highlighted text into pre-filled Anki cards using an LLM.

## Project Structure
- `Shared/`: Models, settings, keychain helper, LLM client, Anki URL builder.
- `VocabFlowApp/`: SwiftUI settings UI for API/Anki configuration.
- `ActionExtension/`: Share extension SwiftUI UI and controller.

## Setup Checklist (Xcode)
1. Create a new iOS app target named **VocabFlowApp** and a Share Extension target named **VocabFlowAction**.
2. Add all files in `Shared/` to both targets.
3. Add files in `VocabFlowApp/` to the app target.
4. Add files in `ActionExtension/` to the extension target.
5. Enable **App Groups** capability in both targets and set the group ID to match `AppConfig.appGroupID`.
6. If you want keychain sharing across targets, enable **Keychain Sharing** in both targets and set the access group to match `AppConfig.keychainAccessGroup`.
7. Update `AppConfig.swift` with your bundle identifiers and group IDs.
8. Confirm the extension's `NSExtensionActivationRule` includes plain text.

## Usage
1. Launch the main app and configure your provider, model, prompt, Anki deck/type, and field mapping.
2. Save your API key (stored in Keychain).
3. Highlight text in any app, open the Share Sheet, and tap **VocabFlow**.
4. Review/edit the generated card and tap **Send to Anki**.

## Notes
- The Anki URL format uses `flds` with `Field=Value` pairs. Adjust `AnkiURLBuilder` if your AnkiMobile setup expects a different format.
- `x-success` is populated with the host app's bundle ID when available; adjust `ShareViewModel.sourceApplication()` if you need custom behavior.
