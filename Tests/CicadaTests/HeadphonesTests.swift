import Testing
@testable import Cicada

@Suite struct HeadphonesTests {
    @Test func airPodsAreRecognisedByName() {
        #expect(HeadphoneRoute.of(port: "BluetoothA2DP", name: "Chris's AirPods Pro") == .airPods)
        #expect(HeadphoneRoute.of(port: "BuiltInSpeaker", name: "AirPods Max") == .airPods)
        #expect(HeadphoneRoute.of(port: "BluetoothA2DP", name: "Jabra Elite") == .bluetooth)
    }

    @Test(arguments: ["BluetoothA2DP", "BluetoothHFP", "BluetoothLE", "HeadphonesBT"])
    func bluetoothPortsCountAsHeadphones(port: String) {
        #expect(HeadphoneRoute.of(port: port, name: "Something").isHeadphones)
    }

    @Test func theSpeakerAndTheDeviceMicAreNotHeadphones() {
        #expect(!HeadphoneRoute.of(port: "BuiltInSpeaker", name: "iPhone").isHeadphones)
        #expect(!HeadphoneRoute.of(port: "BuiltInMic", name: "iPhone Microphone").isHeadphones)
        #expect(HeadphoneRoute.of(port: "Headphones", name: "Headphones").isHeadphones)
    }

    @Test func arrivingMeansGoingFromSomethingElseToHeadphones() {
        #expect(HeadphonesAutoStart.arrived(.airPods, after: .other))
        #expect(HeadphonesAutoStart.arrived(.airPods, after: nil))
        #expect(!HeadphonesAutoStart.arrived(.airPods, after: .airPods))
        #expect(!HeadphonesAutoStart.arrived(.airPods, after: .bluetooth))
        #expect(!HeadphonesAutoStart.arrived(.other, after: .airPods))
        #expect(!HeadphonesAutoStart.arrived(nil, after: .other))
    }

    @Test func autoStartNeedsTheToggleAndAnIdleApp() {
        func decide(_ route: HeadphoneRoute?, _ previous: HeadphoneRoute?, enabled: Bool = true,
                    mode: HeadphonesAutoStart.Mode = .subtitles, busy: Bool = false, ready: Bool = true) -> HeadphonesAutoStart.Action? {
            HeadphonesAutoStart.decide(route: route, after: previous, enabled: enabled, mode: mode, busy: busy, ready: ready)
        }
        #expect(decide(.airPods, .other) == .listen)
        #expect(decide(.bluetooth, .other) == .listen)
        #expect(decide(.airPods, .other, mode: .interpret) == .interpret)
        #expect(decide(.airPods, .other, enabled: false) == nil)
        #expect(decide(.airPods, .other, busy: true) == nil)
        #expect(decide(.airPods, .other, ready: false) == nil)
        #expect(decide(.airPods, .airPods) == nil)
        #expect(decide(.other, .airPods) == nil)
    }

    @Test func modeFallsBackToSubtitles() {
        #expect(HeadphonesAutoStart.mode("interpret") == .interpret)
        #expect(HeadphonesAutoStart.mode("subtitles") == .subtitles)
        #expect(HeadphonesAutoStart.mode(nil) == .subtitles)
        #expect(HeadphonesAutoStart.mode("garbage") == .subtitles)
    }

    @Test func storedCodesRoundTrip() {
        for route in [HeadphoneRoute.airPods, .bluetooth, .wired, .other] {
            #expect(HeadphoneRoute.from(code: route.code) == route)
        }
        #expect(HeadphoneRoute.from(code: nil) == nil)
        #expect(HeadphoneRoute.from(code: "") == nil)
    }
}
