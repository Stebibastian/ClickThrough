import SwiftUI
import AppKit
import ServiceManagement
import ApplicationServices

/// Einstellungsfenster (Singleton). Verdrahtung der Aktionen erfolgt im AppDelegate.
final class SettingsWindow {
    static let shared = SettingsWindow()
    private var window: NSWindow?

    var onToggleEnabled: ((Bool) -> Void)?
    var onToggleLogin: ((Bool) -> Void)?
    var onToggleAutoUpdate: ((Bool) -> Void)?
    var onCheckUpdate: (() -> Void)?
    var onOpenAccessibility: (() -> Void)?

    func present() {
        if window == nil {
            let hosting = NSHostingController(rootView: SettingsView())
            let win = NSWindow(contentViewController: hosting)
            win.title = Strings.settingsTitle
            win.styleMask = [.titled, .closable]
            win.isReleasedWhenClosed = false
            win.center()
            window = win
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralTab()
                .tabItem { Label(Strings.tabGeneral, systemImage: "cursorarrow.click.2") }
            AboutTab()
                .tabItem { Label(Strings.tabAbout, systemImage: "info.circle") }
        }
        .frame(width: 460, height: 320)
        .padding(20)
    }
}

private struct GeneralTab: View {
    @State private var enabled = Settings.enabled
    @State private var login = (SMAppService.mainApp.status == .enabled)
    @State private var trusted = AXIsProcessTrusted()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Toggle(Strings.setEnabled, isOn: $enabled)
                    .onChange(of: enabled) { v in
                        Settings.enabled = v
                        SettingsWindow.shared.onToggleEnabled?(v)
                    }
                Text(Strings.setEnabledHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Toggle(Strings.setLogin, isOn: $login)
                .onChange(of: login) { v in SettingsWindow.shared.onToggleLogin?(v) }

            GroupBox(Strings.permBox) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: trusted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(trusted ? Color.green : Color.orange)
                    Text(trusted ? Strings.permGranted : Strings.permMissing)
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(6)
                if !trusted {
                    HStack {
                        Button(Strings.openAccessibility) { SettingsWindow.shared.onOpenAccessibility?() }
                        Spacer()
                    }
                    .padding([.horizontal, .bottom], 6)
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            trusted = AXIsProcessTrusted()
            login = (SMAppService.mainApp.status == .enabled)
        }
    }
}

private struct AboutTab: View {
    @State private var autoUpdate = Settings.autoUpdate

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "cursorarrow.click.2")
                    .font(.system(size: 34))
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text("ClickThrough").font(.title2).bold()
                    Text(Strings.versionLabel(UpdateChecker.currentVersion))
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            HStack {
                Button(Strings.menuCheckUpdate) { SettingsWindow.shared.onCheckUpdate?() }
                Spacer()
            }
            Toggle(Strings.setAutoUpdate, isOn: $autoUpdate)
                .onChange(of: autoUpdate) { v in
                    Settings.autoUpdate = v
                    SettingsWindow.shared.onToggleAutoUpdate?(v)
                }

            HStack {
                Button(Strings.aboutGithub) {
                    if let url = URL(string: "https://github.com/Stebibastian/ClickThrough") {
                        NSWorkspace.shared.open(url)
                    }
                }
                Spacer()
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Release-Notes im Update-Dialog.
struct UpdateView: View {
    let notes: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Strings.updateAvailableLabel).font(.headline)
            ScrollView {
                Text(notes.isEmpty ? "-" : notes)
                    .font(.callout)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .frame(width: 360, height: 140)
        }
        .padding(4)
    }
}

/// Kleines Fortschrittsfenster, sichtbar bis das Update-Skript die App neu startet.
struct UpdateProgressView: View {
    var body: some View {
        VStack(spacing: 12) {
            ProgressView().progressViewStyle(.linear)
            Text(Strings.updateInstalling).font(.headline)
            Text(Strings.updateRelaunchHint)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(width: 320)
    }
}
