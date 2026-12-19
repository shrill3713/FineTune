import CryptoKit
import Foundation
import Observation

enum SupportedAppLanguage: String, CaseIterable, Identifiable {
    case english = "en", simplifiedChinese = "zh-Hans", traditionalChinese = "zh-Hant"
    case japanese = "ja", korean = "ko", russian = "ru"

    var id: String { rawValue }
    var nativeName: String {
        switch self {
        case .english: "English"
        case .simplifiedChinese: "简体中文"
        case .traditionalChinese: "繁體中文"
        case .japanese: "日本語"
        case .korean: "한국어"
        case .russian: "Русский"
        }
    }

    static func matching(_ identifier: String) -> Self? {
        let code = identifier.replacingOccurrences(of: "_", with: "-").lowercased()
        if code == "zh" || code.hasPrefix("zh-") {
            let parts = code.split(separator: "-")
            if parts.contains("hant") { return .traditionalChinese }
            if parts.contains("hans") { return .simplifiedChinese }
            return parts.contains(where: { ["tw", "hk", "mo"].contains($0) })
                ? .traditionalChinese : .simplifiedChinese
        }
        return allCases.first { code == $0.rawValue || code.hasPrefix($0.rawValue + "-") }
    }
}

enum AppLanguageChoice: Hashable {
    case system
    case language(SupportedAppLanguage)
    /// Preserve an external macOS preference until the user explicitly changes it.
    case other(String)

    static func from(_ languages: [String]?) -> Self {
        guard let first = languages?.first else { return .system }
        return SupportedAppLanguage.matching(first).map(Self.language) ?? .other(first)
    }
}

@MainActor
protocol AppLanguagePreferenceStore {
    func readOverride() -> [String]?
    func writeOverride(_ languages: [String]?) throws
}

/// Read the application's persistent domain, never the inherited global AppleLanguages.
@MainActor
struct MacOSAppLanguagePreferences: AppLanguagePreferenceStore {
    let defaults: UserDefaults
    let domain: String

    init(defaults: UserDefaults = .standard, domain: String = Bundle.main.bundleIdentifier!) {
        self.defaults = defaults
        self.domain = domain
    }

    /// Import the prior app's preferences once, while keeping any preferences already set here.
    @discardableResult
    func importLegacyPreferences(from directory: URL) -> Bool {
        let migrationKey = "DidImportFineTuneScrollPreferences"
        var current = defaults.persistentDomain(forName: domain) ?? [:]
        guard current[migrationKey] == nil,
              let filenames = try? FileManager.default.contentsOfDirectory(atPath: directory.path)
        else { return false }

        // Match the exact old preference domain without putting its personal namespace in the app.
        let legacyFingerprint = domain.hasSuffix(".Development")
            ? "caf929eb688353289cbea4cc9966327b57bcd8e4ab09029b9d474fae92a85bb9"
            : "5b6ceb7c63c4c99e48f76aa3307929a27f9f742c1bf1eb38c75397ccc1c7351d"
        let legacyDomain = filenames.lazy
            .filter { $0.hasSuffix(".plist") }
            .map { String($0.dropLast(".plist".count)) }
            .first { name in
                SHA256.hash(data: Data(name.utf8)).map { String(format: "%02x", $0) }.joined() == legacyFingerprint
            }
        if let legacyDomain {
            let file = directory.appendingPathComponent(legacyDomain).appendingPathExtension("plist")
            guard let data = try? Data(contentsOf: file),
                  let legacy = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any]
            else { return false }
            current.merge(legacy) { existing, _ in existing }
        }
        current[migrationKey] = true
        defaults.setPersistentDomain(current, forName: domain)
        return defaults.synchronize()
    }

    func readOverride() -> [String]? {
        defaults.synchronize()
        return defaults.persistentDomain(forName: domain)?["AppleLanguages"] as? [String]
    }

    func writeOverride(_ languages: [String]?) throws {
        if let languages, !languages.isEmpty {
            defaults.set(languages, forKey: "AppleLanguages")
        } else {
            defaults.removeObject(forKey: "AppleLanguages")
        }
        guard defaults.synchronize() else { throw CocoaError(.fileWriteUnknown) }
    }
}

/// Only transient launch/pending state lives here. macOS owns the persisted preference.
@Observable @MainActor
final class AppLanguageSettings {
    private(set) var selection: AppLanguageChoice
    private(set) var isRestartRequired = false
    @ObservationIgnored private let store: any AppLanguagePreferenceStore
    @ObservationIgnored private let launchOverride: [String]?

    init(store: any AppLanguagePreferenceStore = MacOSAppLanguagePreferences()) {
        self.store = store
        launchOverride = store.readOverride()
        selection = .from(launchOverride)
    }

    func refresh() {
        let current = store.readOverride()
        selection = .from(current)
        isRestartRequired = current != launchOverride
    }

    func select(_ choice: AppLanguageChoice) throws {
        let languages: [String]?
        if choice == .from(launchOverride) {
            // Restore the original regional identifier and preference ordering exactly.
            languages = launchOverride
        } else {
            switch choice {
            case .system: languages = nil
            case .language(let language): languages = [language.rawValue]
            case .other: return
            }
        }
        do {
            try store.writeOverride(languages)
            refresh()
        } catch {
            refresh()
            throw error
        }
    }
}
