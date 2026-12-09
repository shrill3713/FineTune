import AppKit
import Testing
@testable import FineTune

@Suite("Bar hit testing — self-query isolation")
struct BarHitTestingTests {
    @Test("Topmost visible window determines the scoped process, including our HUD")
    func topmostWindowOwnsQuery() {
        let point = CGPoint(x: 100, y: 100)
        let bounds = CGRect(x: 0, y: 0, width: 500, height: 500)
        let windows = [BarHitTesting.Window(processID: 42, bounds: bounds),
                       BarHitTesting.Window(processID: 99, bounds: bounds)]
        #expect(BarHitTesting.targetProcess(at: point, windows: windows, frontmostProcessID: 99) == 42)
        #expect(BarHitTesting.targetProcess(at: point, windows: windows.reversed(), frontmostProcessID: 42) == 99)
    }

    @Test("Transparent, unrelated, and unavailable windows fail open")
    func unknownTargetFailsOpen() {
        let windows = [BarHitTesting.Window(processID: 42, bounds: CGRect(x: 0, y: 0, width: 500, height: 500), alpha: 0),
                       BarHitTesting.Window(processID: 99, bounds: CGRect(x: -1000, y: -500, width: 300, height: 400))]
        #expect(BarHitTesting.targetProcess(at: CGPoint(x: 100, y: 100), windows: windows, frontmostProcessID: 42) == nil)
        #expect(BarHitTesting.targetProcess(at: CGPoint(x: -900, y: -400), windows: windows, frontmostProcessID: 42) == 99)
        #expect(BarHitTesting.targetProcess(at: .zero, windows: [], frontmostProcessID: 42) == nil)
    }

    @Test("WindowServer menu backgrounds route to the foreground app, including this app")
    func menuBarBelongsToForegroundApp() {
        let windows = [BarHitTesting.Window(processID: 1, bounds: CGRect(x: -1920, y: 0, width: 1920, height: 30),
                                           isMenuBarBackground: true)]
        let point = CGPoint(x: -1500, y: 12)
        #expect(BarHitTesting.targetProcess(at: point, windows: windows, frontmostProcessID: 42) == 42)
        #expect(BarHitTesting.targetProcess(at: point, windows: windows, frontmostProcessID: 99) == 99)
        #expect(BarHitTesting.targetProcess(at: point, windows: windows, frontmostProcessID: nil) == nil)
    }

    @Test("A worker's query of this app runs on the main thread")
    func selfQueriesUseMainThread() async {
        let onMain = await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                BarHitTesting.query(processID: 42, ownProcessID: 42,
                                    work: { Thread.isMainThread },
                                    completion: { continuation.resume(returning: $0) })
            }
        }
        #expect(onMain)
    }

    @Test("Queries of other apps stay on the worker")
    func foreignQueriesStayOnWorker() async {
        let onMain = await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                BarHitTesting.query(processID: 99, ownProcessID: 42,
                                    work: { Thread.isMainThread },
                                    completion: { continuation.resume(returning: $0) })
            }
        }
        #expect(!onMain)
    }
}
