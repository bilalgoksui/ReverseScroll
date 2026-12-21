import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    @Published var enabled = true
    @Published var reverseHorizontal = false
    @Published var windowsStep = true
    @Published var launchAtLoginEnabled = false
    @Published var hasPermission = false

    private let defaults = UserDefaults.standard
    private var retryTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        defaults.register(defaults: [
            "enabled": true, "reverseHorizontal": false, "windowsStep": true, "wheelLines": 3,
        ])
        enabled = defaults.bool(forKey: "enabled")
        reverseHorizontal = defaults.bool(forKey: "reverseHorizontal")
        windowsStep = defaults.bool(forKey: "windowsStep")
        launchAtLoginEnabled = LaunchAtLogin.isEnabled
        apply()

        if !ScrollReverser.start() {
            ScrollReverser.requestPermission()
            // Wait for Accessibility to be granted, then start the tap.
            retryTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, ScrollReverser.start() else { return }
                    self.retryTimer?.invalidate()
                    self.retryTimer = nil
                    self.hasPermission = true
                }
            }
        }
        hasPermission = ScrollReverser.isRunning

        HubLink.start { [weak self] in
            guard let self else { return }
            self.enabled = self.defaults.bool(forKey: "enabled")
            self.reverseHorizontal = self.defaults.bool(forKey: "reverseHorizontal")
            self.windowsStep = self.defaults.bool(forKey: "windowsStep")
            self.launchAtLoginEnabled = LaunchAtLogin.isEnabled
            self.apply()
        }
    }

    /// Opening the app again (e.g. from Finder) brings a hidden menu bar icon back.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        defaults.set(true, forKey: "showMenuBarIcon")
        return false
    }

    func setEnabled(_ value: Bool) {
        enabled = value
        defaults.set(value, forKey: "enabled")
        apply()
    }

    func setReverseHorizontal(_ value: Bool) {
        reverseHorizontal = value
        defaults.set(value, forKey: "reverseHorizontal")
        apply()
    }

    func setWindowsStep(_ value: Bool) {
        windowsStep = value
        defaults.set(value, forKey: "windowsStep")
        apply()
    }

    func setLaunchAtLogin(_ value: Bool) {
        launchAtLoginEnabled = LaunchAtLogin.setEnabled(value)
        HubLink.reportLaunchAtLogin()
    }

    func openAccessibilitySettings() {
        ScrollReverser.requestPermission()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func apply() {
        ScrollReverser.reverseVertical = enabled
        ScrollReverser.reverseHorizontal = enabled && reverseHorizontal
        let lines = min(max(defaults.integer(forKey: "wheelLines"), 1), 20)
        ScrollReverser.linesPerNotch = windowsStep ? Int64(lines) : 0
    }
}
