import CoreFoundation

/// Removing a source alone leaves valid, registered Mach-port resources behind.
/// Explicit invalidation also makes teardown safe with retained external handles.
@MainActor
enum EventTapResources {
    static func invalidate(tap: CFMachPort?, source: CFRunLoopSource?) {
        if let source { CFRunLoopSourceInvalidate(source) }
        if let tap { CFMachPortInvalidate(tap) }
    }
}
