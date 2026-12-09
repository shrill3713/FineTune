import AppKit
import CoreGraphics

/// WindowServer metadata can be inspected without invoking an app's AX callbacks.
/// Scope subsequent AX queries to that process so moving windows cannot turn a
/// background query of another app into a reentrant query of our own SwiftUI UI.
nonisolated enum BarHitTesting {
    struct Window: Sendable {
        let processID: pid_t
        let bounds: CGRect
        let alpha: Double
        let isMenuBarBackground: Bool

        init(processID: pid_t, bounds: CGRect, alpha: Double = 1, isMenuBarBackground: Bool = false) {
            self.processID = processID
            self.bounds = bounds
            self.alpha = alpha
            self.isMenuBarBackground = isMenuBarBackground
        }

        init?(info: [String: Any]) {
            guard let processID = info[kCGWindowOwnerPID as String] as? pid_t,
                  let dictionary = info[kCGWindowBounds as String] as? [String: Any],
                  let bounds = CGRect(dictionaryRepresentation: dictionary as CFDictionary),
                  let alpha = info[kCGWindowAlpha as String] as? Double else { return nil }
            self.init(processID: processID, bounds: bounds, alpha: alpha,
                      isMenuBarBackground: (info[kCGWindowOwnerName as String] as? String) == "Window Server"
                        && (info[kCGWindowLayer as String] as? Int) == Int(CGWindowLevelForKey(.mainMenuWindow)))
        }
    }

    static func targetProcess(at point: CGPoint, windows: [Window], frontmostProcessID: pid_t?) -> pid_t? {
        // CGWindowListCopyWindowInfo returns windows front to back. The shared
        // menu-bar background is drawn by WindowServer, but its application
        // menus belong to the foreground app. AX still determines the surface;
        // these bounds never independently authorize a volume gesture.
        guard let window = windows.first(where: { $0.alpha > 0 && $0.bounds.contains(point) }) else { return nil }
        let target = window.isMenuBarBackground ? frontmostProcessID : window.processID
        guard let target, target > 0 else { return nil }
        return target
    }

    static func targetProcess(at point: CGPoint, frontmostProcessID: pid_t?) -> pid_t? {
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
                as? [[String: Any]] else { return nil }
        return targetProcess(at: point, windows: info.compactMap { Window(info: $0) },
                             frontmostProcessID: frontmostProcessID)
    }

    static func query<Result: Sendable>(processID: pid_t, ownProcessID: pid_t,
                                       work: @escaping @Sendable () -> Result,
                                       completion: @escaping @MainActor @Sendable (Result) -> Void) {
        if processID == ownProcessID {
            // Local AX can synchronously enter NSHostingView/SwiftUI rather than
            // hopping through the remote application's main run loop.
            Task { @MainActor in completion(work()) }
        } else {
            let result = work()
            Task { @MainActor in completion(result) }
        }
    }
}
