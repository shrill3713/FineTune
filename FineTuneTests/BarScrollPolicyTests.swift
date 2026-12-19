import Testing
import Foundation
import AudioToolbox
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

    @Test func trackpadSwipeMatchesPopupSliderIncludingSidewaysDrift() {
        let samples: [(vertical: CGFloat, horizontal: CGFloat)] = [(10, 3), (2, 8), (0, 1), (-1, 4), (8, 1)]
        var barVolume = 0.3
        var sliderVolume = barVolume
        var gesture = BarScrollGesture.idle
        for sample in samples {
            ScrollWheelStep.apply(
                deltaY: sample.vertical, hasPreciseDeltas: true, isDirectionInverted: true,
                isMomentumTail: false, value: &sliderVolume,
                sensitivity: 1 / ScrollWheelStep.pointsPerSliderRange, in: 0...1
            )
            if gesture.allowsAdjustment(over: .dock, startsVertically: abs(sample.vertical) > abs(sample.horizontal)) {
                barVolume += BarScrollPolicy.trackpadDelta(vertical: sample.vertical, inverted: true)
            }
            #expect(abs(barVolume - sliderVolume) < 0.000001)
        }
    }

    @Test func horizontalSwipeKeepsPassingThrough() {
        var gesture = BarScrollGesture.idle
        let adjustments = [false, true].map { gesture.allowsAdjustment(over: .menuBar, startsVertically: $0) }
        #expect(adjustments == [false, false])
    }

    @Test func gestureStaysOnItsOriginalBarOrPassesThrough() {
        var gesture = BarScrollGesture.idle
        let enteringFromOutside = [nil, .dock].map { gesture.allowsAdjustment(over: $0, startsVertically: true) }
        #expect(enteringFromOutside == [false, false])
        gesture = .idle
        let crossingBars = [.menuBar, .menuBar, .dock, .menuBar].map {
            gesture.allowsAdjustment(over: $0, startsVertically: true)
        }
        #expect(crossingBars == [true, true, false, false])
    }

    @Test func accumulatesSubFloorMotionAtZeroForEachOutput() {
        let first: AudioDeviceID = 1
        let second: AudioDeviceID = 2
        var remainder = PreciseVolumeRemainder()
        #expect(remainder.adjustment(by: 0.005, device: first, tier: .hardware, volume: 0) == nil)
        #expect(remainder.adjustment(by: 0.005, device: second, tier: .ddc, volume: 0) == nil)
        #expect(remainder.adjustment(by: 0.005, device: second, tier: .ddc, volume: 0) == 0.01)
        #expect(remainder.adjustment(by: 0.005, device: second, tier: .ddc, volume: 0.01) == 0.005)
        #expect(remainder.adjustment(by: 0.005, device: first, tier: .software, volume: 0) == 0.005)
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
