import AppKit
import SwiftUI
import ApplicationServices
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var enabledItem: NSMenuItem!
    private let engine = ClickThroughEngine.shared

    private var trustTimer: Timer?
    private var trustedAtLaunch = false
    private var didForceRelaunch = false
    private var updateProgressWindow: NSWindow?

    // MARK: - Start

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        configureSettings()

        if offerMoveToApplications() { return }   // verschiebt + startet neu -> Rest überspringen
        autoCheckForUpdates()

        engine.enabled = Settings.enabled
        promptAccessibility()
        trustedAtLaunch = AXIsProcessTrusted()
        engine.start()

        // Auf Änderung der Bedienungshilfen-Freigabe lauschen und dann neu starten -
        // ein frischer Prozess erhält den Event-Tap zuverlässig.
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(accessibilityChanged),
            name: NSNotification.Name("com.apple.accessibility.api"), object: nil)
        if !trustedAtLaunch { startTrustBackupPolling() }
    }

    // MARK: - Statusleiste

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            let cfg = NSImage.SymbolConfiguration(pointSize: 16, weight: .medium)
            let img = NSImage(systemSymbolName: "cursorarrow.click.2", accessibilityDescription: Strings.statusTooltip)?
                .withSymbolConfiguration(cfg)
            img?.isTemplate = true
            button.image = img
            button.toolTip = Strings.statusTooltip
        }

        let menu = NSMenu()
        menu.delegate = self
        enabledItem = NSMenuItem(title: Strings.menuEnabled, action: #selector(toggleEnabled), keyEquivalent: "")
        enabledItem.state = Settings.enabled ? .on : .off
        menu.addItem(enabledItem)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: Strings.menuSettings, action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: Strings.menuCheckUpdate, action: #selector(checkForUpdates), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: Strings.menuQuit, action: #selector(quit), keyEquivalent: "q"))
        for item in menu.items where item.action != nil { item.target = self }
        statusItem.menu = menu
    }

    func menuWillOpen(_ menu: NSMenu) {
        enabledItem.state = Settings.enabled ? .on : .off
    }

    @objc private func toggleEnabled() {
        Settings.enabled.toggle()
        engine.enabled = Settings.enabled
        enabledItem.state = Settings.enabled ? .on : .off
    }

    @objc private func openSettings() { SettingsWindow.shared.present() }
    @objc private func quit() { NSApp.terminate(nil) }

    // MARK: - Einstellungen verdrahten

    private func configureSettings() {
        SettingsWindow.shared.onToggleEnabled = { [weak self] on in
            self?.engine.enabled = on
            self?.enabledItem.state = on ? .on : .off
        }
        SettingsWindow.shared.onToggleLogin = { [weak self] on in self?.setLogin(on) }
        SettingsWindow.shared.onToggleAutoUpdate = { _ in }
        SettingsWindow.shared.onCheckUpdate = { [weak self] in self?.checkForUpdates() }
        SettingsWindow.shared.onOpenAccessibility = { [weak self] in self?.openAccessibilitySettings() }
    }

    private func setLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
        } catch {
            NSLog("Login-Item-Fehler: \(error.localizedDescription)")
        }
    }

    // MARK: - Bedienungshilfen

    private func promptAccessibility() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    private func openAccessibilitySettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }

    @objc private func accessibilityChanged() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self, !self.didForceRelaunch else { return }
            if AXIsProcessTrusted() != self.trustedAtLaunch {
                self.didForceRelaunch = true
                self.relaunchSelf()
            }
        }
    }

    private func startTrustBackupPolling() {
        trustTimer?.invalidate()
        let timer = Timer(timeInterval: 2.0, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            if self.didForceRelaunch { timer.invalidate(); return }
            if !self.trustedAtLaunch && AXIsProcessTrusted() {
                self.didForceRelaunch = true
                timer.invalidate(); self.trustTimer = nil
                self.relaunchSelf()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        trustTimer = timer
    }

    private func relaunchSelf() {
        let path = Bundle.main.bundlePath
        let pid = ProcessInfo.processInfo.processIdentifier
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c",
            "while /bin/kill -0 \(pid) 2>/dev/null; do sleep 0.2; done; /usr/bin/open \"\(path)\""]
        try? process.run()
        NSApp.terminate(nil)
    }

    // MARK: - Nach /Applications verschieben

    @discardableResult
    private func offerMoveToApplications() -> Bool {
        let path = Bundle.main.bundlePath
        guard !path.hasPrefix("/Applications/"), !Settings.moveDeclined else { return false }
        if path.contains("/.build/") || path.contains("/DerivedData/") { return false }

        let folder = (path as NSString).deletingLastPathComponent
        let alert = NSAlert()
        alert.messageText = Strings.moveTitle
        alert.informativeText = Strings.moveBody((folder as NSString).lastPathComponent)
        alert.addButton(withTitle: Strings.moveNow)
        alert.addButton(withTitle: Strings.moveLater)
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            moveToApplications()
            return true
        }
        Settings.moveDeclined = true
        return false
    }

    private func moveToApplications() {
        let src = Bundle.main.bundlePath
        let dest = "/Applications/" + (src as NSString).lastPathComponent
        let inner = "sleep 1; rm -rf '\(dest)'; mv '\(src)' '\(dest)' && open '\(dest)'"
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/bash")
        task.arguments = ["-c", "nohup bash -c \"\(inner)\" >/tmp/clickthrough-move.log 2>&1 &"]
        do { try task.run(); NSApp.terminate(nil) }
        catch { NSLog("Verschieben fehlgeschlagen: \(error)") }
    }

    // MARK: - Updates

    private func autoCheckForUpdates() {
        let last = UserDefaults.standard.double(forKey: "lastUpdateCheck")
        let now = Date().timeIntervalSince1970
        guard now - last > 86_400 else { return }
        UserDefaults.standard.set(now, forKey: "lastUpdateCheck")
        UpdateChecker.check { [weak self] result in
            guard case .success(let info?) = result else { return }
            if Settings.autoUpdate { self?.runUpdate() }
            else { self?.showUpdateAlert(info) }
        }
    }

    @objc private func checkForUpdates() {
        UpdateChecker.check { [weak self] result in
            switch result {
            case .success(let info?): self?.showUpdateAlert(info)
            case .success(nil):
                self?.infoAlert(Strings.updateNoneTitle, Strings.updateNoneBody(UpdateChecker.currentVersion))
            case .failure:
                self?.infoAlert(Strings.updateFailTitle, Strings.updateFailBody)
            }
        }
    }

    private func showUpdateAlert(_ info: UpdateInfo) {
        let alert = NSAlert()
        alert.messageText = Strings.updateTitle(info.version)
        let host = NSHostingView(rootView: UpdateView(notes: info.notes))
        host.frame.size = host.fittingSize
        alert.accessoryView = host
        alert.addButton(withTitle: Strings.updateInstall)
        alert.addButton(withTitle: Strings.updatePage)
        alert.addButton(withTitle: Strings.updateLater)
        NSApp.activate(ignoringOtherApps: true)
        switch alert.runModal() {
        case .alertFirstButtonReturn: runUpdate()
        case .alertSecondButtonReturn:
            if let url = URL(string: info.pageURL) { NSWorkspace.shared.open(url) }
        default: break
        }
    }

    private func showUpdateProgress() {
        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 320, height: 120),
                           styleMask: [.titled], backing: .buffered, defer: false)
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.level = .floating
        win.isReleasedWhenClosed = false
        win.contentView = NSHostingView(rootView: UpdateProgressView())
        win.center()
        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
        updateProgressWindow = win
    }

    private func runUpdate() {
        showUpdateProgress()
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/bash")
        task.arguments = ["-c",
            "nohup /bin/bash -c '\(UpdateChecker.installCommand)' >/tmp/clickthrough-update.log 2>&1 &"]
        do { try task.run() }
        catch {
            updateProgressWindow?.orderOut(nil)
            infoAlert(Strings.updateFailTitle, Strings.updateFailBody)
        }
    }

    private func infoAlert(_ title: String, _ body: String) {
        let a = NSAlert()
        a.messageText = title
        a.informativeText = body
        a.addButton(withTitle: Strings.ok)
        NSApp.activate(ignoringOtherApps: true)
        a.runModal()
    }
}
