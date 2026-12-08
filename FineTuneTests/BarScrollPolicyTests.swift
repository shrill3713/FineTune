import Testing
import Foundation
@testable import FineTune

@Suite("Bar scrolling — input policy and opt-in persistence")
struct BarScrollPolicyTests {
    @Test func rejectsContinuousMomentumPhasesAndHorizontalInput() {
        #expect(BarScrollPolicy.detents(vertical: 1, horizontal: 0, continuous: 1, momentum: 0, phase: 0, inverted: false) == nil)
        #expect(BarScrollPolicy.detents(vertical: 1, horizontal: 0, continuous: 0, momentum: 1, phase: 0, inverted: false) == nil)
        #expect(BarScrollPolicy.detents(vertical: 1, horizontal: 0, continuous: 0, momentum: 0, phase: 1, inverted: false) == nil)
        #expect(BarScrollPolicy.detents(vertical: 1, horizontal: 1, continuous: 0, momentum: 0, phase: 0, inverted: false) == nil)
        #expect(BarScrollPolicy.detents(vertical: 0, horizontal: 0, continuous: 0, momentum: 0, phase: 0, inverted: false) == nil)
    }
    @Test func ignoresAccelerationAndNaturalScrolling() {
        #expect(BarScrollPolicy.detents(vertical: 1, horizontal: 0, continuous: 0, momentum: 0, phase: 0, inverted: false) == 1)
        #expect(BarScrollPolicy.detents(vertical: 20, horizontal: 0, continuous: 0, momentum: 0, phase: 0, inverted: false) == 1)
        #expect(BarScrollPolicy.detents(vertical: -3, horizontal: 0, continuous: 0, momentum: 0, phase: 0, inverted: true) == 1)
        #expect(BarScrollPolicy.detents(vertical: 3, horizontal: 0, continuous: 0, momentum: 0, phase: 0, inverted: true) == -1)
    }
    @Test func existingSettingsDefaultOffAndTogglesRoundTrip() throws {
        let old = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        #expect(!old.menuBarScrollEnabled && !old.dockScrollEnabled)
        var current = old
        current.menuBarScrollEnabled = true
        let restored = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(current))
        #expect(restored.menuBarScrollEnabled && !restored.dockScrollEnabled)
    }
}
