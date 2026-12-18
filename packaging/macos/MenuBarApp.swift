import Cocoa
import Foundation

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var statusMenuItem: NSMenuItem!
    private var pollTimer: Timer?
    private let listenAddr = "127.0.0.1:53535"
    private let cliBin = "/Library/Application Support/sTLD Anycast/stld-anycast"

    func applicationDidFinishLaunching(_ notification: Notification) {
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "org.pphlx.stld-anycast.app")
        if running.count > 1 {
            ensureDaemonRunning()
            showAlreadyRunningAlert()
            NSApp.terminate(nil)
            return
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let img = NSImage(systemSymbolName: "shield.lefthalf.filled", accessibilityDescription: "sTLD Anycast") {
                img.isTemplate = true
                button.image = img
            } else {
                button.title = "sTLD"
            }
            button.toolTip = "sTLD Anycast — Sovereign Web Resolver"
        }

        let menu = NSMenu()
        let appVersion = (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0.1"
        let titleItem = NSMenuItem(title: "sTLD Anycast v\(appVersion)", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        statusMenuItem = NSMenuItem(title: "Checking Daemon (127.0.0.1:53535)...", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTarget: self, title: "Open Status Dashboard", action: #selector(openDashboard))
        menu.addItem(withTarget: self, title: "Open Sovereign Verifier", action: #selector(openVerifier))
        menu.addItem(withTarget: self, title: "Trust Sovereign Root CA (G2)", action: #selector(trustRootCA))
        menu.addItem(withTarget: self, title: "Restart Background Daemon", action: #selector(restartDaemon))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTarget: self, title: "Uninstall sTLD Anycast...", action: #selector(uninstallApp))
        menu.addItem(withTarget: self, title: "Quit Menu Bar Icon", action: #selector(quitMenuBar))

        statusItem.menu = menu

        ensureDaemonRunning()
        refreshHealth()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.refreshHealth()
        }
    }

    private func showAlreadyRunningAlert() {
        let alert = NSAlert()
        alert.messageText = "sTLD Anycast is Active"
        alert.informativeText = "The sTLD Anycast Sovereign Resolver daemon and menu bar icon are already running on 127.0.0.1:53535."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Open Dashboard")
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertSecondButtonReturn {
            openDashboard()
        }
    }

    private func ensureDaemonRunning() {
        checkHealth { [weak self] online in
            guard let self = self, !online else { return }
            let uid = getuid()
            self.runCommand("/bin/launchctl", args: ["kickstart", "-k", "gui/\(uid)/org.pphlx.stld-anycast"])
        }
    }

    private func checkHealth(completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "http://\(listenAddr)/health") else {
            completion(false)
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 1.5
        URLSession.shared.dataTask(with: req) { _, resp, err in
            let ok = (err == nil) && ((resp as? HTTPURLResponse)?.statusCode == 200)
            DispatchQueue.main.async {
                completion(ok)
            }
        }.resume()
    }

    private func refreshHealth() {
        checkHealth { [weak self] online in
            guard let self = self else { return }
            if online {
                self.statusMenuItem.title = "● Daemon Active: \(self.listenAddr)"
                if let button = self.statusItem.button {
                    button.appearsDisabled = false
                }
            } else {
                self.statusMenuItem.title = "○ Daemon Offline (Click Restart)"
                if let button = self.statusItem.button {
                    button.appearsDisabled = true
                }
            }
        }
    }

    @objc private func openDashboard() {
        if let url = URL(string: "http://\(listenAddr)/") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func openVerifier() {
        if let url = URL(string: "https://zerotrustssl.org/verify") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func restartDaemon() {
        let uid = getuid()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let plist = "/Library/LaunchAgents/org.pphlx.stld-anycast.plist"
            self.runCommand("/bin/launchctl", args: ["bootstrap", "gui/\(uid)", plist])
            self.runCommand("/bin/launchctl", args: ["kickstart", "-k", "gui/\(uid)/org.pphlx.stld-anycast"])
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.refreshHealth()
            }
        }
    }

    @objc private func trustRootCA() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            guard let url = URL(string: "https://acme.zerotrustssl.org/ca.crt"),
                  let data = try? Data(contentsOf: url),
                  data.count > 100 else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Root CA Fetch Failed", body: "Could not download live Root CA from https://acme.zerotrustssl.org/ca.crt. Check your internet connection.", style: .warning)
                }
                return
            }

            let tmpPath = NSTemporaryDirectory() + "pphlx_root_ca.crt"
            try? data.write(to: URL(fileURLWithPath: tmpPath))
            let quoted = "'" + tmpPath.replacingOccurrences(of: "'", with: "'\\''") + "'"
            let script = "do shell script \"security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain \(quoted)\" with administrator privileges"
            let (ok, errOut) = self.runCommandWithOutput("/usr/bin/osascript", args: ["-e", script])
            DispatchQueue.main.async {
                if ok {
                    self.showAlert(title: "ZeroTrustSSL Root CA Trusted", body: "Successfully pulled the latest live Root CA (G2) from acme.zerotrustssl.org and registered it in macOS System Keychain.", style: .informational)
                } else {
                    self.showAlert(title: "Trust Cancelled or Failed", body: errOut.isEmpty ? "Administrator authorization was cancelled." : errOut, style: .warning)
                }
            }
        }
    }

    @objc private func uninstallApp() {
        let confirm = NSAlert()
        confirm.messageText = "Uninstall sTLD Anycast?"
        confirm.informativeText = "This will stop the local sovereign resolver daemon, restore macOS network proxy settings, and remove sTLD Anycast from /Applications."
        confirm.alertStyle = .warning
        confirm.addButton(withTitle: "Uninstall")
        confirm.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        guard confirm.runModal() == .alertFirstButtonReturn else { return }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let exe = FileManager.default.fileExists(atPath: self.cliBin) ? self.cliBin : "/usr/local/bin/stld-anycast"
            let quoted = "'" + exe.replacingOccurrences(of: "'", with: "'\\''") + "'"
            let script = "do shell script \"\(quoted) uninstall\" with administrator privileges"
            let (ok, _) = self.runCommandWithOutput("/usr/bin/osascript", args: ["-e", script])
            DispatchQueue.main.async {
                if ok {
                    self.showAlert(title: "sTLD Anycast Uninstalled", body: "Background resolver stopped, macOS proxy restored, and application files removed cleanly.", style: .informational)
                    NSApp.terminate(nil)
                }
            }
        }
    }

    @objc private func quitMenuBar() {
        NSApp.terminate(nil)
    }

    @discardableResult
    private func runCommand(_ path: String, args: [String]) -> Int32 {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = args
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        try? task.run()
        task.waitUntilExit()
        return task.terminationStatus
    }

    private func runCommandWithOutput(_ path: String, args: [String]) -> (Bool, String) {
        let task = Process()
        let pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = args
        task.standardOutput = pipe
        task.standardError = pipe
        try? task.run()
        task.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return (task.terminationStatus == 0, text)
    }

    private func showAlert(title: String, body: String, style: NSAlert.Style) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = body
        alert.alertStyle = style
        alert.addButton(withTitle: "OK")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

private extension NSMenu {
    func addItem(withTarget target: AnyObject, title: String, action: Selector) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = target
        addItem(item)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.setActivationPolicy(.accessory)
app.delegate = delegate
app.run()
