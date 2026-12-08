import Foundation
import Testing
@testable import FineTune

@Suite("Fork URL automation")
@MainActor
struct ForkURLSchemeTests {
    @Test func registeredForkSchemeDispatchesExistingVolumeCommand() {
        let engine = URLRecordingEngine()
        let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        let schemes = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        let scheme = schemes.first ?? "missing"
        #expect(scheme.hasPrefix("finetune-scroll"))
        URLHandler(audioEngine: engine).handleURL(URL(string: "\(scheme)://set-volumes?app=com.example.player&volume=42")!)
        #expect(engine.inactiveVolumes["com.example.player"] == 0.42,
                "The URL scheme registered by the fork must reach the existing automation commands")
    }
}

@MainActor
private final class URLRecordingEngine: URLHandlerEngine {
    let apps: [AudioApp] = []
    let settingsManager = SettingsManager(directory: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString))
    var inactiveVolumes: [String: Float] = [:]
    func setVolume(for app: AudioApp, to volume: Float) {}
    func getVolume(for app: AudioApp) -> Float { 1 }
    func setMute(for app: AudioApp, to muted: Bool) {}
    func getMute(for app: AudioApp) -> Bool { false }
    func setDevice(for app: AudioApp, deviceUID: String?) {}
    func setVolumeForInactive(identifier: String, to volume: Float) { inactiveVolumes[identifier] = volume }
    func setMuteForInactive(identifier: String, to muted: Bool) {}
    func getMuteForInactive(identifier: String) -> Bool { false }
}
