import SwiftUI
import Testing
@testable import FineTune

@Suite("Volume bindings during asynchronous SwiftUI rendering")
@MainActor
struct VolumeBindingProjectionTests {
    @Test func percentageGetterCanRunOnTheAsyncRenderer() async {
        let projected = VolumeBindingProjection.percentage(Binding.constant(Double(0.375)))
        let result = await Task.detached { projected.wrappedValue }.value
        #expect(result == 38)
    }
    @Test func floatSliderGetterCanRunOnTheAsyncRenderer() async {
        let projected = VolumeBindingProjection.double(Binding.constant(Float(0.5)))
        let result = await Task.detached { projected.wrappedValue }.value
        #expect(result == 0.5)
    }
}
