import AVFoundation

@MainActor
enum HeadphoneWatch {
    static func route() -> HeadphoneRoute? {
        port(AVAudioSession.sharedInstance().currentRoute.outputs.first)
    }

    static func peek() -> HeadphoneRoute? {
        let session = AVAudioSession.sharedInstance()
        if let now = route(), now.isHeadphones { return now }
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            let found = route()
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
            return found
        } catch {
            return nil
        }
    }

    private static func port(_ port: AVAudioSessionPortDescription?) -> HeadphoneRoute? {
        guard let port else { return nil }
        return HeadphoneRoute.of(port: port.portType.rawValue, name: port.portName)
    }
}
