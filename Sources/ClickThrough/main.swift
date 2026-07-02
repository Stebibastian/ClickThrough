import AppKit

// ClickThrough - macOS Menueleisten-Agent.
// Ein Linksklick auf ein Hintergrundfenster holt es nach vorne UND wird direkt an
// das Control durchgereicht (Windows-artiges Verhalten statt "erst fokussieren,
// dann klicken").
let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.setActivationPolicy(.accessory)
application.run()
