import Foundation

/// Alle dauerhaften Einstellungen in UserDefaults.
enum Settings {
    private static let d = UserDefaults.standard

    /// Klick-Durchreichen aktiv (Standard: an).
    static var enabled: Bool {
        get { d.object(forKey: "enabled") == nil ? true : d.bool(forKey: "enabled") }
        set { d.set(newValue, forKey: "enabled") }
    }

    /// Updates automatisch installieren (Standard: an).
    static var autoUpdate: Bool {
        get { d.object(forKey: "autoUpdate") == nil ? true : d.bool(forKey: "autoUpdate") }
        set { d.set(newValue, forKey: "autoUpdate") }
    }

    /// "Nicht nach /Applications verschieben"-Merker.
    static var moveDeclined: Bool {
        get { d.bool(forKey: "moveDeclined") }
        set { d.set(newValue, forKey: "moveDeclined") }
    }
}
