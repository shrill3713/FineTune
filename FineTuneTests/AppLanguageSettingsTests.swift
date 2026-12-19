import Foundation
import Testing
@testable import FineTune

@MainActor private final class LanguageStore: AppLanguagePreferenceStore {
    var value: [String]?
    var fail = false
    init(_ value: [String]? = nil) { self.value = value }
    func readOverride() -> [String]? { value }
    func writeOverride(_ languages: [String]?) throws {
        if fail { throw CocoaError(.fileWriteUnknown) }
        value = languages
    }
}

@Suite("App language preferences and safe restart") @MainActor
struct AppLanguageSettingsTests {
    @Test func changeDeferAndRestoreOriginal() throws {
        let store = LanguageStore(["ja-JP", "en-AU"])
        let state = AppLanguageSettings(store: store)
        #expect(state.selection == .language(.japanese))
        #expect(!state.isRestartRequired)
        try state.select(.language(.russian))
        #expect(store.value == ["ru"])
        #expect(state.isRestartRequired)
        try state.select(.language(.japanese))
        #expect(store.value == ["ja-JP", "en-AU"])
        #expect(!state.isRestartRequired)
    }

    @Test func systemDefaultAndNextLaunch() throws {
        let store = LanguageStore(["zh-Hant"])
        let state = AppLanguageSettings(store: store)
        try state.select(.system)
        #expect(store.value == nil)
        #expect(state.isRestartRequired)
        let relaunched = AppLanguageSettings(store: store)
        #expect(relaunched.selection == .system)
        #expect(!relaunched.isRestartRequired)
    }

    @Test func externalAndUnsupportedPreferences() throws {
        let store = LanguageStore(["fr-FR", "en"])
        let state = AppLanguageSettings(store: store)
        #expect(state.selection == .other("fr-FR"))
        #expect(store.value == ["fr-FR", "en"])
        store.value = ["ko-KR"]
        state.refresh()
        #expect(state.selection == .language(.korean))
        #expect(state.isRestartRequired)
        try state.select(.system)
        #expect(store.value == nil)
    }

    @Test func writeFailureLeavesSelectionUnchanged() {
        let store = LanguageStore()
        let state = AppLanguageSettings(store: store)
        store.fail = true
        #expect(throws: (any Error).self) { try state.select(.language(.english)) }
        #expect(state.selection == .system)
        #expect(!state.isRestartRequired)
    }

    @Test(arguments: [("en-AU", SupportedAppLanguage.english), ("zh_TW", .traditionalChinese),
                      ("zh-Hans-SG", .simplifiedChinese), ("zh-Hant-HK", .traditionalChinese),
                      ("ja-JP", .japanese), ("ko-KR", .korean), ("ru-RU", .russian)])
    func regionalPreferences(code: String, expected: SupportedAppLanguage) {
        #expect(SupportedAppLanguage.matching(code) == expected)
        #expect(SupportedAppLanguage.matching("fr") == nil)
    }

    @Test func persistentDomainIsSeparateFromAudioReset() throws {
        let domain = "LanguageTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: domain))
        defer { defaults.removePersistentDomain(forName: domain) }
        let store = MacOSAppLanguagePreferences(defaults: defaults, domain: domain)
        #expect(store.readOverride() == nil) // Global preferred languages must not leak in.
        try store.writeOverride(["zh-Hans"])
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(domain)
        defer { try? FileManager.default.removeItem(at: directory) }
        let audioSettings = SettingsManager(directory: directory)
        audioSettings.resetAllSettings()
        #expect(store.readOverride() == ["zh-Hans"])
        try store.writeOverride(nil)
        #expect(defaults.persistentDomain(forName: domain)?["AppleLanguages"] == nil)
    }

    @Test func legacyDomainImportsOnceAndKeepsExistingPreferences() throws {
        let domain = "LanguageMigrationTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: domain))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(domain)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer {
            defaults.removePersistentDomain(forName: domain)
            try? FileManager.default.removeItem(at: directory)
        }
        let legacy = [
            "AppleLanguages": ["ja-JP", "en-AU"],
            "FineTuneCrossfadeDuration": 2.5
        ] as [String: Any]
        let data = try PropertyListSerialization.data(fromPropertyList: legacy, format: .binary, options: 0)
        try data.write(to: directory.appendingPathComponent("io.github.shrill3713.FineTuneScroll.plist"))
        defaults.set(1.5, forKey: "FineTuneCrossfadeDuration")

        let store = MacOSAppLanguagePreferences(defaults: defaults, domain: domain)
        #expect(store.importLegacyPreferences(from: directory))
        #expect(store.readOverride() == ["ja-JP", "en-AU"])
        #expect(defaults.double(forKey: "FineTuneCrossfadeDuration") == 1.5)
        try store.writeOverride(nil)
        #expect(!store.importLegacyPreferences(from: directory))
        #expect(store.readOverride() == nil)
    }

    @Test func helperStartsBeforeTerminationAndFailureDoesNotQuit() throws {
        var events: [String] = []
        let relauncher = AppLanguageRelauncher(startHelper: { events.append("helper") },
                                              terminate: { events.append("terminate") })
        try relauncher.restart()
        #expect(events == ["helper", "terminate"])
        events = []
        let failing = AppLanguageRelauncher(startHelper: { throw CocoaError(.fileNoSuchFile) },
                                            terminate: { events.append("terminate") })
        #expect(throws: (any Error).self) { try failing.restart() }
        #expect(events.isEmpty)
    }
}
