import SwiftUI

@main
struct VocabFlowApp: App {
    @StateObject private var store = SettingsStore.shared

    var body: some Scene {
        WindowGroup {
            SettingsView(store: store)
        }
    }
}
