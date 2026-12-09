import AppKit
import Testing
@testable import FineTune

@Suite("Dock menu — direct Settings access", .serialized)
@MainActor
struct DockSettingsMenuTests {
    @Test("Dock Settings invokes the Settings scene without opening the volume popup")
    func settingsUsesItsOwnAction() throws {
        let delegate = AppDelegate()
        var settingsOpened = 0
        var popoversOpened = 0
        delegate.showDockPopover = { popoversOpened += 1 }
        delegate.registerSettingsOpener { settingsOpened += 1 }
        let menu = try #require(delegate.applicationDockMenu(NSApplication.shared))
        menu.performActionForItem(at: 0)
        #expect(settingsOpened == 1)
        #expect(popoversOpened == 0)
        _ = delegate.applicationShouldHandleReopen(NSApplication.shared, hasVisibleWindows: true)
        #expect(popoversOpened == 1)
        #expect(settingsOpened == 1)
    }

    @Test("A cold Dock Settings request completes when the SwiftUI action becomes ready")
    func coldSettingsRequestIsRetained() async throws {
        let delegate = AppDelegate()
        var settingsOpened = 0
        var popoversOpened = 0
        delegate.showDockPopover = { popoversOpened += 1 }
        let menu = try #require(delegate.applicationDockMenu(NSApplication.shared))
        menu.performActionForItem(at: 0)
        #expect(settingsOpened == 0)
        #expect(popoversOpened == 1)
        delegate.registerSettingsOpener { settingsOpened += 1 }
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
        #expect(settingsOpened == 1)
        delegate.registerSettingsOpener { settingsOpened += 1 }
        #expect(settingsOpened == 1)
    }
}
