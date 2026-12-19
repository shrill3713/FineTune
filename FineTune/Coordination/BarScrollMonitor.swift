import AppKit
import ApplicationServices
import CoreGraphics
import Observation

/// Wheel ticks are discrete. Precise devices report distance in points.
nonisolated enum BarScrollPolicy {
    static func detents(vertical: Int64, horizontal: Int64, continuous: Int64,
                        momentum: Int64, phase: Int64, inverted: Bool) -> Int? {
        guard continuous == 0, momentum == 0, phase == 0,
              horizontal == 0, vertical != 0 else { return nil }
        let bounded = vertical > 0 ? 1 : -1
        return inverted ? -bounded : bounded
    }

    static func trackpadDelta(vertical: CGFloat, inverted: Bool) -> Double {
        Double(ScrollWheelStep.signedDelta(vertical, inverted: inverted)) / ScrollWheelStep.pointsPerSliderRange
    }
}

enum ScrollBar: Sendable { case menuBar, dock }

nonisolated enum BarScrollGesture {
    case idle, passingThrough, adjusting(ScrollBar)

    /// A swipe that starts off the bar or leaves it keeps passing through until finger lift.
    mutating func allowsAdjustment(over bar: ScrollBar?, startsVertically: Bool) -> Bool {
        switch (self, bar) {
        case (.idle, .some(let bar)) where startsVertically:
            self = .adjusting(bar)
            return true
        case (.adjusting(let target), .some(let bar)) where target == bar:
            return true
        default:
            self = .passingThrough
            return false
        }
    }
}

/// AX handles identify an element; only the correctly routed query reads it.
private struct AXElementReference: @unchecked Sendable { let value: AXUIElement }
private struct BarHit: Sendable {
    let point: CGPoint
    let bar: ScrollBar?
    let time: TimeInterval
    var localRetry: AXElementReference? = nil
}

/// Position resolution and self-queries use the main actor; foreign ancestry
/// walks run on a worker.
/// No AX query runs inside the synchronous event-tap callback.
/// A stale/uncertain hit fails open. No guessed screen-edge rectangles are used.
@Observable @MainActor
final class BarScrollMonitor {
    private let settings: SettingsManager
    private let accessibility: AccessibilityPermissionService
    private let volume: MediaKeyMonitor
    private let hud: HUDWindowController
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var timer: Timer?
    private var observers: [NSObjectProtocol] = []
    private var lastHit: BarHit?
    private var gesture = BarScrollGesture.idle
    private var preciseVolume = PreciseVolumeRemainder()
    private var pendingHUD: (fraction: Double, mute: Bool, device: String)?
    private var queryInFlight = false
    private var hitGeneration = 0
    private var nextPositionQueryTime: TimeInterval = 0
    private let worker = DispatchQueue(label: "FineTuneScroll.bar-hit-test", qos: .userInteractive)
    private(set) var isOffline = false
    private var suspended = false

    init(settings: SettingsManager, accessibility: AccessibilityPermissionService,
         volume: MediaKeyMonitor, hud: HUDWindowController) {
        self.settings = settings
        self.accessibility = accessibility
        self.volume = volume
        self.hud = hud
        let nc = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.willSleepNotification, NSWorkspace.sessionDidResignActiveNotification] {
            observers.append(nc.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.suspended = true; self?.stop() }
            })
        }
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
            observers.append(nc.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.suspended = false; self?.reconcile() }
            })
        }
        observeSettings()
    }

    isolated deinit {
        timer?.invalidate()
        if let tap { CGEvent.tapEnable(tap: tap, enable: false) }
        EventTapResources.invalidate(tap: tap, source: source)
        for observer in observers { NSWorkspace.shared.notificationCenter.removeObserver(observer) }
    }

    private func observeSettings() {
        withObservationTracking {
            _ = settings.appSettings.menuBarScrollEnabled
            _ = settings.appSettings.dockScrollEnabled
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.reconcile()
                self?.observeSettings()
            }
        }
    }

    var isEnabled: Bool { settings.appSettings.menuBarScrollEnabled || settings.appSettings.dockScrollEnabled }

    func reconcile() {
        guard isEnabled, accessibility.isTrusted, !suspended else {
            stop()
            isOffline = false
            return
        }
        guard tap == nil else { return }
        let mask = [CGEventType.scrollWheel, .leftMouseDown, .rightMouseDown, .otherMouseDown]
            .reduce(CGEventMask(0)) { $0 | CGEventMask(1 << $1.rawValue) }
        guard let newTap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                             options: .defaultTap, eventsOfInterest: mask,
                                             callback: barScrollCallback,
                                             userInfo: Unmanaged.passUnretained(self).toOpaque()) else {
            isOffline = true
            return
        }
        let newSource = CFMachPortCreateRunLoopSource(nil, newTap, 0)
        tap = newTap
        source = newSource
        CFRunLoopAddSource(CFRunLoopGetMain(), newSource, .commonModes)
        CGEvent.tapEnable(tap: newTap, enable: true)
        isOffline = false
        timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.sampleBar() }
        }
        if let timer { RunLoop.main.add(timer, forMode: .common) }
        sampleBar()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        invalidateHit()
        nextPositionQueryTime = 0
        if let tap { CGEvent.tapEnable(tap: tap, enable: false) }
        EventTapResources.invalidate(tap: tap, source: source)
        tap = nil
        source = nil
    }

    private func sampleBar() {
        guard accessibility.isTrusted else { accessibility.refresh(); reconcile(); return }
        let startedAt = ProcessInfo.processInfo.systemUptime
        guard !queryInFlight, startedAt >= nextPositionQueryTime,
              let point = CGEvent(source: nil)?.location else { return }
        queryInFlight = true
        let generation = hitGeneration
        // A scoped application hit test can return its menu bar even over other
        // screen content, and can miss the Dock. Use the actual system hit test.
        // Run only this initial lookup on main: it can synchronously enter our UI.
        let element = BarHitTesting.resolvePosition { () -> AXElementReference? in
            let system = AXUIElementCreateSystemWide()
            AXUIElementSetMessagingTimeout(system, 0.01)
            var value: AXUIElement?
            guard AXUIElementCopyElementAtPosition(system, Float(point.x), Float(point.y), &value) == .success,
                  let value else { return nil }
            return AXElementReference(value: value)
        }
        var processID: pid_t = 0
        guard let element, AXUIElementGetPid(element.value, &processID) == .success else {
            lastHit = nil
            queryInFlight = false
            // Do not repeatedly spend main-thread time querying an unresponsive app.
            nextPositionQueryTime = startedAt + 0.25
            return
        }
        let targetProcessID = processID
        let ownProcessID = ProcessInfo.processInfo.processIdentifier
        worker.async { [weak self] in
            BarHitTesting.query(processID: targetProcessID, ownProcessID: ownProcessID,
                                work: { Self.classify(point, element: element, startedAt: startedAt) },
                                completion: { [weak self] hit in
                guard let self else { return }
                self.queryInFlight = false
                guard self.hitGeneration == generation else { return }
                // Brokered ancestry can cross back into this process. Resume
                // from that exact element, on main, without another position test.
                self.lastHit = hit.localRetry.map { Self.classify(point, element: $0, startedAt: startedAt) } ?? hit
            })
        }
    }

    fileprivate func process(_ event: CGEvent) -> Bool {
        guard isEnabled, !suspended, accessibility.isTrusted else { return false }
        let appKitEvent = NSEvent(cgEvent: event)
        let bar = enabledBar(at: event.location)
        if event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0 {
            guard let appKitEvent else { return false }
            return processPreciseScroll(appKitEvent, over: bar)
        }
        guard bar != nil,
              let detents = BarScrollPolicy.detents(
                vertical: event.getIntegerValueField(.scrollWheelEventDeltaAxis1),
                horizontal: event.getIntegerValueField(.scrollWheelEventDeltaAxis2),
                continuous: 0,
                momentum: event.getIntegerValueField(.scrollWheelEventMomentumPhase),
                phase: event.getIntegerValueField(.scrollWheelEventScrollPhase),
                inverted: appKitEvent?.isDirectionInvertedFromDevice ?? false) else { return false }
        pendingHUD = nil
        return volume.stepOutputVolume(detents: detents) { [weak hud] fraction, mute, name in
            hud?.showGestureVolume(sliderFraction: fraction, mute: mute, deviceName: name)
        }
    }

    private func enabledBar(at point: CGPoint) -> ScrollBar? {
        guard let hit = lastHit, ProcessInfo.processInfo.systemUptime - hit.time < 0.18,
              hypot(hit.point.x - point.x, hit.point.y - point.y) < 2,
              let bar = hit.bar else { return nil }
        switch bar {
        case .menuBar: return settings.appSettings.menuBarScrollEnabled ? bar : nil
        case .dock: return settings.appSettings.dockScrollEnabled ? bar : nil
        }
    }

    private func processPreciseScroll(_ event: NSEvent, over bar: ScrollBar?) -> Bool {
        guard event.momentumPhase.isEmpty else { return false }
        let phase = event.phase
        if phase.contains(.ended) || phase.contains(.cancelled) {
            defer { resetGesture() }
            if case .adjusting(let target) = gesture { return target == bar }
            return false
        }
        if phase.contains(.mayBegin) || phase.contains(.began) || phase.isEmpty {
            resetGesture()
        }
        // Begin and change are the active portions of a trackpad scroll.
        guard phase.isEmpty || phase.contains(.began) || phase.contains(.changed) else { return false }
        let vertical = event.scrollingDeltaY
        let horizontal = event.scrollingDeltaX
        if bar != nil, vertical == 0, horizontal == 0 { return false }

        // Choose the axis once. Like the popup slider, use the vertical component
        // of subsequent samples, even if a sample has more sideways movement.
        guard gesture.allowsAdjustment(over: bar, startsVertically: abs(vertical) > abs(horizontal)) else {
            return false
        }
        guard vertical != 0 else { return false }
        let delta = BarScrollPolicy.trackpadDelta(vertical: vertical, inverted: event.isDirectionInvertedFromDevice)
        let consumed = volume.adjustOutputVolume(by: delta, remainder: &preciseVolume, present: scheduleHUD)
        if !consumed { gesture = .passingThrough }
        return consumed
    }

    private func scheduleHUD(_ fraction: Double, _ mute: Bool, _ name: String) {
        let alreadyScheduled = pendingHUD != nil
        pendingHUD = (fraction, mute, name)
        guard !alreadyScheduled else { return }
        // Refresh the HUD independently of the event tap. Every delta still goes
        // to the output, but SwiftUI only needs the latest value for the next frame.
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(16)) { [weak self] in
            guard let self, let update = self.pendingHUD else { return }
            self.pendingHUD = nil
            self.hud.showGestureVolume(sliderFraction: update.fraction, mute: update.mute, deviceName: update.device)
        }
    }

    private func resetGesture() {
        gesture = .idle
        preciseVolume = PreciseVolumeRemainder()
    }

    fileprivate func invalidateHit() {
        hitGeneration += 1
        lastHit = nil
        pendingHUD = nil
        resetGesture()
    }

    fileprivate func tapDisabled() {
        // Recreate through the explicit retry action; never repeatedly stall input.
        stop()
        accessibility.refresh()
        isOffline = isEnabled && accessibility.isTrusted
    }

    nonisolated private static func classify(_ point: CGPoint, element: AXElementReference,
                                              startedAt: TimeInterval) -> BarHit {
        func result(_ bar: ScrollBar?) -> BarHit { BarHit(point: point, bar: bar, time: startedAt) }
        var current = element.value
        var candidate: ScrollBar?
        for _ in 0..<14 {
            var owner: pid_t = 0
            guard AXUIElementGetPid(current, &owner) == .success else { return result(nil) }
            if owner == ProcessInfo.processInfo.processIdentifier && !Thread.isMainThread {
                return BarHit(point: point, bar: nil, time: startedAt, localRetry: AXElementReference(value: current))
            }
            AXUIElementSetMessagingTimeout(current, 0.04)
            var roleValue: CFTypeRef?
            guard AXUIElementCopyAttributeValue(current, "AXRole" as CFString, &roleValue) == .success,
                  let role = roleValue as? String else { return result(nil) }
            // Menus, stacks, previews, and windows are distinct surfaces, not bar targets.
            if ["AXMenu", "AXMenuItem", "AXWindow", "AXScrollArea"].contains(role) { return result(nil) }
            var menu: CFTypeRef?
            if AXUIElementCopyAttributeValue(current, "AXShownMenuUIElement" as CFString, &menu) == .success,
               menu != nil { return result(nil) }
            if role == "AXMenuBarItem" {
                var selected: CFTypeRef?
                if AXUIElementCopyAttributeValue(current, "AXSelected" as CFString, &selected) == .success,
                   (selected as? Bool) == true { return result(nil) }
            }
            if role == "AXMenuBar" {
                guard BarHitTesting.surfaceContainsPointer(point, bounds: frame(of: current)) else { return result(nil) }
                var selected: CFTypeRef?
                if AXUIElementCopyAttributeValue(current, "AXSelectedChildren" as CFString, &selected) == .success,
                   let children = selected as? [AXUIElement], !children.isEmpty { return result(nil) }
                return result(.menuBar)
            }
            if role == "AXList" || role == "AXDockItem" {
                var pid: pid_t = 0
                if AXUIElementGetPid(current, &pid) == .success,
                   NSRunningApplication(processIdentifier: pid)?.bundleIdentifier == "com.apple.dock",
                   BarHitTesting.surfaceContainsPointer(point, bounds: frame(of: current)) {
                    candidate = .dock
                }
            }
            if role == "AXApplication" { return result(candidate) }
            var parent: CFTypeRef?
            guard AXUIElementCopyAttributeValue(current, "AXParent" as CFString, &parent) == .success,
                  let parent, CFGetTypeID(parent) == AXUIElementGetTypeID() else { return result(nil) }
            current = unsafeBitCast(parent, to: AXUIElement.self)
        }
        return result(nil)
    }

    nonisolated private static func frame(of element: AXUIElement) -> CGRect? {
        var positionValue: CFTypeRef?
        var sizeValue: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXPositionAttribute as CFString, &positionValue) == .success,
              AXUIElementCopyAttributeValue(element, kAXSizeAttribute as CFString, &sizeValue) == .success,
              let positionValue, let sizeValue,
              CFGetTypeID(positionValue) == AXValueGetTypeID(), CFGetTypeID(sizeValue) == AXValueGetTypeID() else { return nil }
        let positionAX = unsafeBitCast(positionValue, to: AXValue.self)
        let sizeAX = unsafeBitCast(sizeValue, to: AXValue.self)
        guard AXValueGetType(positionAX) == .cgPoint, AXValueGetType(sizeAX) == .cgSize else { return nil }
        var position = CGPoint.zero
        var size = CGSize.zero
        guard AXValueGetValue(positionAX, .cgPoint, &position), AXValueGetValue(sizeAX, .cgSize, &size) else { return nil }
        return CGRect(origin: position, size: size)
    }

}

private let barScrollCallback: CGEventTapCallBack = { _, type, event, userInfo in
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let monitor = Unmanaged<BarScrollMonitor>.fromOpaque(userInfo).takeUnretainedValue()
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        MainActor.assumeIsolated { monitor.tapDisabled() }
        return Unmanaged.passUnretained(event)
    }
    guard type == .scrollWheel else {
        MainActor.assumeIsolated { monitor.invalidateHit() }
        return Unmanaged.passUnretained(event)
    }
    struct Box: @unchecked Sendable { let event: CGEvent }
    let box = Box(event: event)
    let consumed = MainActor.assumeIsolated { monitor.process(box.event) }
    return consumed ? nil : Unmanaged.passUnretained(event)
}
