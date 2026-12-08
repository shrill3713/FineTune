import AppKit
import Combine

/// Fork previews use GitHub Releases; never start upstream's Sparkle updater.
@MainActor
final class UpdateManager: NSObject, ObservableObject {
    static let releasesURL = URL(string: "https://github.com/shrill3713/FineTune/releases")!
    @Published var canCheckForUpdates = true
    func checkForUpdates() { NSWorkspace.shared.open(Self.releasesURL) }
    var automaticallyChecksForUpdates: Bool { get { false } set {} }
    var automaticallyDownloadsUpdates: Bool { get { false } set {} }
    var lastUpdateCheckDate: Date? { nil }
}
