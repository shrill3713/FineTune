import AppKit
import Testing
@testable import FineTune

@Suite("Accessibility permission refresh")
@MainActor
struct AccessibilityPermissionRefreshTests {
    @Test func returningFromSystemSettingsRefreshesTrustWithoutDistributedNotification() async throws {
        var trusted = false
        let service = AccessibilityPermissionService(trustProvider: { trusted })
        var changes: [Bool] = []
        service.onTrustChanged = { changes.append($0) }
        service.start()
        defer { service.stop() }
        #expect(!service.isTrustedCached)
        trusted = true
        NotificationCenter.default.post(name: NSApplication.didBecomeActiveNotification, object: NSApplication.shared)
        try await Task.sleep(for: .milliseconds(100))
        #expect(service.isTrustedCached, "Returning from System Settings must refresh the cache even when the distributed AX notification is absent")
        #expect(changes == [true], "Trust changes must reconcile the media-key and scroll monitors")
    }
    @Test func idleMenuBarAppRefreshesTrustWithoutActivation() async throws {
        var trusted = false
        let service = AccessibilityPermissionService(trustProvider: { trusted })
        service.start()
        defer { service.stop() }
        trusted = true
        try await Task.sleep(for: .milliseconds(1200))
        #expect(service.isTrustedCached, "A menu-bar app must observe permission grants without becoming active")
    }

}
