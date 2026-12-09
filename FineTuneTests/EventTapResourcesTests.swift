import CoreFoundation
import Testing
@testable import FineTune

@Suite("Event tap teardown — invalidate externally retained resources")
@MainActor
struct EventTapResourcesTests {
    @Test("Stopping invalidates both the Mach port and its source, even with other references")
    func invalidatesRetainedResources() throws {
        let createdPort = CFMachPortCreate(nil, { _, _, _, _ in }, nil, nil)
        let port = try #require(createdPort)
        let source = try #require(CFMachPortCreateRunLoopSource(nil, port, 0))
        defer { CFRunLoopSourceInvalidate(source); CFMachPortInvalidate(port) }
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        EventTapResources.invalidate(tap: port, source: source)
        #expect(!CFMachPortIsValid(port))
        #expect(!CFRunLoopSourceIsValid(source))
        EventTapResources.invalidate(tap: port, source: source)
        #expect(!CFMachPortIsValid(port))
    }
}
