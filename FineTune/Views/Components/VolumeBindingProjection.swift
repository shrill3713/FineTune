import SwiftUI

/// SwiftUI may read computed bindings on its asynchronous renderer. Capture only
/// the source binding here, without inheriting a View's main-actor isolation.
nonisolated enum VolumeBindingProjection {
    static func percentage<V: BinaryFloatingPoint & Sendable>(_ source: Binding<V>) -> Binding<Int> {
        Binding(get: { @Sendable in Int((source.wrappedValue * 100).rounded()) },
                set: { @Sendable value in source.wrappedValue = V(value) / 100 })
    }

    static func double<V: BinaryFloatingPoint & Sendable>(_ source: Binding<V>) -> Binding<Double> {
        Binding(get: { @Sendable in Double(source.wrappedValue) },
                set: { @Sendable value in source.wrappedValue = V(value) })
    }
}
