import AppKit
import CoreGraphics

/// Preserve true system-wide position lookup, but never enter local AppKit AX
/// from a worker. Surface bounds are an additional fail-open containment check.
nonisolated enum BarHitTesting {
    @MainActor
    static func resolvePosition<Result: Sendable>(_ work: @MainActor () -> Result) -> Result { work() }

    static func surfaceContainsPointer(_ point: CGPoint, bounds: CGRect?) -> Bool {
        guard point.x.isFinite, point.y.isFinite, let bounds,
              bounds.origin.x.isFinite, bounds.origin.y.isFinite,
              bounds.width.isFinite, bounds.height.isFinite,
              bounds.maxX.isFinite, bounds.maxY.isFinite,
              bounds.width > 0, bounds.height > 0 else { return false }
        return bounds.contains(point)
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
