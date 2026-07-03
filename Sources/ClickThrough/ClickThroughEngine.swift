import AppKit
import ApplicationServices

/// Kernstueck: ein globaler Event-Tap auf den linken Maus-Button. Bei einem Klick
/// auf ein Fenster, das NICHT zur aktuell vordersten App gehoert, wird dieses
/// Fenster nach vorne geholt und die App aktiviert - der Klick selbst wird
/// unveraendert durchgereicht, sodass er direkt das Control unter dem Cursor trifft.
final class ClickThroughEngine {
    static let shared = ClickThroughEngine()

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private(set) var isActive = false

    /// Laufzeit-Schalter (Menue "Aktiv" / Einstellungen). Bei false laeuft der Tap
    /// weiter, reicht Klicks aber nur unveraendert durch.
    var enabled = true

    // MARK: - Lebenszyklus

    func start() {
        guard eventTap == nil else { return }
        let mask = CGEventMask(1 << CGEventType.leftMouseDown.rawValue)
        guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap,
                                          place: .headInsertEventTap,
                                          options: .defaultTap,
                                          eventsOfInterest: mask,
                                          callback: ctEventCallback,
                                          userInfo: nil) else {
            isActive = false
            return
        }
        eventTap = tap
        let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        runLoopSource = src
        CFRunLoopAddSource(CFRunLoopGetCurrent(), src, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        isActive = true
    }

    /// Nach einem Timeout/Nutzer-Input kann macOS den Tap stilllegen - dann hier
    /// aus dem Callback heraus wieder scharfschalten.
    func reEnable() {
        if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
    }

    // MARK: - Klick verarbeiten

    func handleLeftMouseDown(at point: CGPoint) {
        guard let target = windowUnderCursor(at: point) else { return }
        let frontPid = NSWorkspace.shared.frontmostApplication?.processIdentifier ?? -1
        guard target.pid != frontPid else { return }   // schon vorne -> nichts zu tun
        raiseWindow(pid: target.pid, bounds: target.bounds)
        NSRunningApplication(processIdentifier: target.pid)?.activate()
    }
}

// MARK: - Fenster unter dem Cursor bestimmen

private func windowUnderCursor(at point: CGPoint) -> (pid: pid_t, bounds: CGRect)? {
    let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
    guard let infoList = CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]] else {
        return nil
    }
    let myPid = getpid()
    // Liste ist von vorne nach hinten sortiert. Wir schauen NUR das oberste Fenster
    // am Klickpunkt an - nicht was dahinter liegt.
    for info in infoList {
        guard let boundsDict = info[kCGWindowBounds as String] as? NSDictionary,
              let b = CGRect(dictionaryRepresentation: boundsDict as CFDictionary),
              b.contains(point) else { continue }
        // Vollständig transparente Overlays überspringen (fangen keinen sichtbaren
        // Klick), damit das wirklich sichtbare oberste Fenster zählt.
        if let alpha = (info[kCGWindowAlpha as String] as? NSNumber)?.doubleValue, alpha <= 0.01 {
            continue
        }
        // Menü, Popup, Panel, Spotlight, Raycast-Overlay etc. liegen über Layer 0.
        // Ist das oberste Fenster am Klickpunkt so eins, NICHTS tun - der Nutzer
        // bedient ein Overlay, keinen Fensterwechsel. (Behebt das Flackern bei
        // Kontextmenüs und Raycast-/Clipboard-Panels.)
        let layer = (info[kCGWindowLayer as String] as? Int) ?? 0
        if layer != 0 { return nil }
        guard let pidNum = (info[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value else { return nil }
        if pidNum == myPid { return nil }
        return (pidNum, b)
    }
    return nil
}

// MARK: - Konkretes Fenster per Accessibility nach vorne holen

private func raiseWindow(pid: pid_t, bounds: CGRect) {
    let app = AXUIElementCreateApplication(pid)
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value) == .success,
          let windows = value as? [AXUIElement] else { return }
    for win in windows {
        var posVal: CFTypeRef?
        var sizeVal: CFTypeRef?
        guard AXUIElementCopyAttributeValue(win, kAXPositionAttribute as CFString, &posVal) == .success,
              AXUIElementCopyAttributeValue(win, kAXSizeAttribute as CFString, &sizeVal) == .success else { continue }
        var pos = CGPoint.zero
        var size = CGSize.zero
        AXValueGetValue(posVal as! AXValue, .cgPoint, &pos)
        AXValueGetValue(sizeVal as! AXValue, .cgSize, &size)
        // Passendes Fenster ueber Position matchen (kleine Toleranz).
        if abs(pos.x - bounds.origin.x) < 8 && abs(pos.y - bounds.origin.y) < 8 {
            AXUIElementPerformAction(win, kAXRaiseAction as CFString)
            return
        }
    }
}

// MARK: - C-Callback (@convention(c): darf nur globalen Zustand nutzen)

private func ctEventCallback(proxy: CGEventTapProxy,
                             type: CGEventType,
                             event: CGEvent,
                             refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    let engine = ClickThroughEngine.shared
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        engine.reEnable()
        return Unmanaged.passUnretained(event)
    }
    if type == .leftMouseDown && engine.enabled {
        engine.handleLeftMouseDown(at: event.location)
    }
    // Klick immer unveraendert durchreichen.
    return Unmanaged.passUnretained(event)
}
