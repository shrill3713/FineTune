// FineTuneTests/MenuBarPopupControllerTests.swift
import Testing
import AppKit
@testable import FineTune

@Suite("MenuBarPopupController", .serialized)
@MainActor
struct MenuBarPopupControllerTests {
    @Test("Dock presentation reuses and reopens the existing panel")
    func dockReopensSamePanel() {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 400),
                            styleMask: [.titled, .nonactivatingPanel], backing: .buffered, defer: false)
        defer { panel.orderOut(nil) }
        let controller = MenuBarPopupController(popupWindow: { panel })
        controller.showFromDock()
        #expect(panel.isVisible)
        controller.showFromDock()
        #expect(panel.isVisible)
        panel.orderOut(nil)
        controller.showFromDock()
        #expect(panel.isVisible)
    }

    @Test("Dock placement fits primary and offset displays", arguments: [
        NSRect(x: 0, y: 40, width: 1440, height: 830),
        NSRect(x: -1920, y: -200, width: 1920, height: 1050),
        NSRect(x: 1440, y: 900, width: 1280, height: 700)
    ])
    func dockPlacementOnDisplays(visible: NSRect) {
        let frame = MenuBarPopupController.dockFrame(for: NSSize(width: 470, height: 380), in: visible)
        #expect(frame.maxX == visible.maxX - 8)
        #expect(frame.maxY == visible.maxY - 8)
        #expect(visible.contains(frame))
        let oversized = MenuBarPopupController.dockFrame(for: NSSize(width: 4000, height: 3000), in: visible)
        #expect(oversized == visible.insetBy(dx: 8, dy: 8))
    }

    @Test("Dock reopen refreshes the target display frame even while visible")
    func dockRepositionsEveryTime() {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 400),
                            styleMask: [.titled, .nonactivatingPanel], backing: .buffered, defer: false)
        defer { panel.orderOut(nil) }
        // Real NSWindows are constrained by the attached hardware. Exercise
        // negative and stacked display coordinates in the pure geometry test.
        var visible = NSScreen.main!.visibleFrame
        let controller = MenuBarPopupController(popupWindow: { panel }, dockVisibleFrameProvider: { visible })
        controller.showFromDock()
        #expect(panel.frame == MenuBarPopupController.dockFrame(for: panel.frame.size, in: visible))
        visible = visible.insetBy(dx: 60, dy: 40)
        controller.showFromDock()
        #expect(panel.frame == MenuBarPopupController.dockFrame(for: panel.frame.size, in: visible))
    }

    @Test("Content resizing preserves the Dock anchor and menu-bar presentation releases it")
    func resizeAndSwitchPlacement() async {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 400),
                            styleMask: [.titled, .nonactivatingPanel], backing: .buffered, defer: false)
        defer { panel.orderOut(nil) }
        // AppKit constrains real titled windows to the attached screen, even
        // when an injected display frame says otherwise. Keep integration-test
        // frames inside the actual usable area (including smaller CI displays).
        // Synthetic/offset displays are covered by dockPlacementOnDisplays.
        let visible = NSScreen.main!.visibleFrame
        let resizedSize = NSSize(width: min(500, (visible.width / 2).rounded(.down)),
                                 height: min(600, (visible.height / 2).rounded(.down)))
        let controller = MenuBarPopupController(popupWindow: { panel }, dockVisibleFrameProvider: { visible })
        controller.showFromDock()
        // Simulate FluidMenuBarExtra's size update also moving the panel to its status item.
        panel.setFrame(NSRect(origin: NSPoint(x: visible.minX + 20, y: visible.minY + 20),
                              size: resizedSize), display: true)
        await flushPlacement()
        #expect(panel.frame == MenuBarPopupController.dockFrame(for: panel.frame.size, in: visible))
        // The real status-button event monitor clears the Dock mode before the
        // library positions the panel. A pending Dock correction must also stop.
        panel.setFrameOrigin(NSPoint(x: visible.minX + 40, y: visible.minY + 20))
        controller.useMenuBarPlacement()
        let menuBarFrame = NSRect(x: (visible.midX - resizedSize.width / 2).rounded(.down),
                                  y: (visible.midY - resizedSize.height / 2).rounded(.down),
                                  width: resizedSize.width, height: resizedSize.height)
        panel.setFrame(menuBarFrame, display: true)
        await flushPlacement()
        #expect(panel.frame == menuBarFrame)
        controller.showFromDock()
        #expect(panel.frame == MenuBarPopupController.dockFrame(for: panel.frame.size, in: visible))
    }

    private func flushPlacement() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }

    @Test("toggle is a no-op when no matching status item exists")
    func noMatchingItem() {
        // Use a deliberately unique accessibility title so no real status item
        // (e.g. one materialized by another concurrently-running test) can match.
        let controller = MenuBarPopupController(accessibilityTitle: "FineTuneTest-NoSuchItem-\(UUID().uuidString)")
        controller.toggle()  // must not crash; logs a debug message and returns
    }

    @Test("findStatusItem returns nil when no matching status item exists")
    func findReturnsNilWhenNoMatch() {
        let controller = MenuBarPopupController(accessibilityTitle: "FineTuneTest-NoSuchItem-\(UUID().uuidString)")
        #expect(controller.findStatusItem() == nil)
    }

    @Test("findStatusItem locates the matching status item by accessibility title")
    func findLocatesMatching() {
        let title = "FineTuneTest-Match-\(UUID().uuidString)"
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.setAccessibilityTitle(title)
        defer { NSStatusBar.system.removeStatusItem(statusItem) }

        // Materialize the button window so KVC has a fully-formed window to walk.
        _ = statusItem.button?.window?.windowNumber

        let controller = MenuBarPopupController(accessibilityTitle: title)
        let found = controller.findStatusItem()

        #expect(found === statusItem)
    }

    @Test("findStatusItem ignores items with non-matching accessibility titles")
    func findIgnoresNonMatching() {
        let otherTitle = "FineTuneTest-Other-\(UUID().uuidString)"
        let other = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        other.button?.setAccessibilityTitle(otherTitle)
        defer { NSStatusBar.system.removeStatusItem(other) }
        _ = other.button?.window?.windowNumber

        let controller = MenuBarPopupController(accessibilityTitle: "FineTuneTest-Searching-\(UUID().uuidString)")
        #expect(controller.findStatusItem() == nil)
    }

    @Test("toggle on a discovered status item runs to completion without crashing")
    func toggleEndToEndSmoke() {
        // We don't assert event delivery here — `NSApp.postEvent` -> `LocalEventMonitor`
        // round-trips inside a unit-test process are flaky because the test runner's
        // event-pump differs from a normal app's. Production validation lives in the
        // manual smoke check in /ft-verify and Phase 8 of the plan. This test
        // exercises the full discovery + event-construction path so a regression
        // (nil event, missing window, KVC failure) surfaces as a crash or early return.
        let title = "FineTuneTest-Smoke-\(UUID().uuidString)"
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.setAccessibilityTitle(title)
        defer { NSStatusBar.system.removeStatusItem(statusItem) }
        _ = statusItem.button?.window?.windowNumber

        let controller = MenuBarPopupController(accessibilityTitle: title)
        controller.toggle()  // must not crash
    }
}
