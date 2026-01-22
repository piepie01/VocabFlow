import Foundation
import Combine

final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    @Published var settings: AppSettings {
        didSet { save(settings) }
    }

    private let defaults: UserDefaults
    private let settingsKey = "vocabflow.settings"
    private let apiKeyKey = "vocabflow.apiKey"

    init(defaults: UserDefaults = UserDefaults(suiteName: AppConfig.appGroupID) ?? .standard) {
        self.defaults = defaults
        self.settings = Self.load(from: defaults, key: settingsKey) ?? .default
    }

    func apiKey() -> String? {
        KeychainHelper.read(service: AppConfig.keychainService, account: apiKeyKey, accessGroup: AppConfig.keychainAccessGroup)
    }

    func setApiKey(_ value: String) {
        KeychainHelper.save(value, service: AppConfig.keychainService, account: apiKeyKey, accessGroup: AppConfig.keychainAccessGroup)
    }

    func clearApiKey() {
        KeychainHelper.delete(service: AppConfig.keychainService, account: apiKeyKey, accessGroup: AppConfig.keychainAccessGroup)
    }

    private func save(_ settings: AppSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            defaults.set(data, forKey: settingsKey)
        }
    }

    private static func load(from defaults: UserDefaults, key: String) -> AppSettings? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(AppSettings.self, from: data)
    }
}
