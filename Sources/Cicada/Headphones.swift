import Foundation

enum HeadphoneRoute: Equatable {
    case airPods
    case bluetooth
    case wired
    case other

    var isHeadphones: Bool { self != .other }

    var code: String {
        switch self {
        case .airPods: "airpods"
        case .bluetooth: "bluetooth"
        case .wired: "wired"
        case .other: "other"
        }
    }

    static func from(code: String?) -> HeadphoneRoute? {
        switch code {
        case "airpods": .airPods
        case "bluetooth": .bluetooth
        case "wired": .wired
        case "other": .other
        default: nil
        }
    }

    static func of(name: String, wireless: Bool = false, wired: Bool = false) -> HeadphoneRoute {
        let n = name.lowercased()
        if ["airpods", "beats", "buds"].contains(where: { n.contains($0) }) { return .airPods }
        if wireless { return .bluetooth }
        if wired { return .wired }
        return .other
    }

    static func of(port: String, name: String) -> HeadphoneRoute {
        let wireless = ["BluetoothA2DP", "BluetoothHFP", "BluetoothLE", "HeadphonesBT"].contains(port)
        let wired = ["Headphones", "HeadsetMic"].contains(port)
        return of(name: name, wireless: wireless, wired: wired)
    }
}

enum HeadphonesAutoStart {
    enum Mode: String, Equatable {
        case subtitles
        case interpret
    }

    enum Action: Equatable {
        case listen
        case interpret
    }

    static func mode(_ raw: String?) -> Mode { Mode(rawValue: raw ?? "") ?? .subtitles }

    static func arrived(_ route: HeadphoneRoute?, after previous: HeadphoneRoute?) -> Bool {
        guard let route, route.isHeadphones else { return false }
        return previous?.isHeadphones != true
    }

    static func decide(route: HeadphoneRoute?, after previous: HeadphoneRoute?, enabled: Bool,
                       mode: Mode, busy: Bool, ready: Bool) -> Action? {
        guard enabled, ready, !busy, arrived(route, after: previous) else { return nil }
        return mode == .interpret ? .interpret : .listen
    }
}

@MainActor
enum HeadphoneMemory {
    private static let key = "headphoneRoute"

    static var last: HeadphoneRoute? { HeadphoneRoute.from(code: UserDefaults.standard.string(forKey: key)) }

    static func note(_ route: HeadphoneRoute?) {
        UserDefaults.standard.set(route?.code ?? "", forKey: key)
    }
}
