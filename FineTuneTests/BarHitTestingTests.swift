import AppKit
import Testing
@testable import FineTune

@Suite("Bar hit testing — self-query isolation")
struct BarHitTestingTests {
    @Test("The initial system-wide position lookup enters on the main thread")
    func positionLookupUsesMainThread() async {
        let onMain = await Task.detached {
            await BarHitTesting.resolvePosition { Thread.isMainThread }
        }.value
        #expect(onMain)
    }

    @Test("Menu bar and Dock bounds reject ordinary content")
    func barBoundsExcludeScreenContent() {
        let menu = CGRect(x: 0, y: 0, width: 1512, height: 33)
        let dock = CGRect(x: 350, y: 900, width: 700, height: 80)
        #expect(!BarHitTesting.surfaceContainsPointer(CGPoint(x: 700, y: 400), bounds: menu))
        #expect(!BarHitTesting.surfaceContainsPointer(CGPoint(x: 700, y: 400), bounds: dock))
        #expect(BarHitTesting.surfaceContainsPointer(CGPoint(x: 700, y: 16), bounds: menu))
        #expect(BarHitTesting.surfaceContainsPointer(CGPoint(x: 700, y: 940), bounds: dock))
        for sideDock in [CGRect(x: 0, y: 100, width: 90, height: 800),
                         CGRect(x: 1422, y: 100, width: 90, height: 800)] {
            #expect(BarHitTesting.surfaceContainsPointer(CGPoint(x: sideDock.midX, y: 400), bounds: sideDock))
            #expect(!BarHitTesting.surfaceContainsPointer(CGPoint(x: 700, y: 400), bounds: sideDock))
        }
    }

    @Test("Unknown, invalid, and off-screen bar geometry fails open")
    func unknownBarGeometryFailsOpen() {
        #expect(!BarHitTesting.surfaceContainsPointer(.zero, bounds: nil))
        #expect(!BarHitTesting.surfaceContainsPointer(.zero, bounds: .zero))
        #expect(!BarHitTesting.surfaceContainsPointer(.zero, bounds: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 33)))
        let secondaryMenu = CGRect(x: -1920, y: 0, width: 1920, height: 30)
        #expect(BarHitTesting.surfaceContainsPointer(CGPoint(x: -1500, y: 15), bounds: secondaryMenu))
        #expect(!BarHitTesting.surfaceContainsPointer(CGPoint(x: -1500, y: 500), bounds: secondaryMenu))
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
