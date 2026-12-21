import SwiftUI

@main
struct ReverseScrollApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    /// MacHub can hide the icon. It stays visible while Accessibility is missing,
    /// so the "grant access" item is always reachable.
    @AppStorage("showMenuBarIcon") private var showMenuBarIcon = true

    var body: some Scene {
        MenuBarExtra("Reverse Scroll", systemImage: "computermouse", isInserted: Binding(
            get: { showMenuBarIcon || !appDelegate.hasPermission },
            // Ignore SwiftUI writing back the forced-visible state while permission is missing.
            set: { if appDelegate.hasPermission { showMenuBarIcon = $0 } }
        )) {
            if !appDelegate.hasPermission {
                Button(L10n.grantPermission) {
                    appDelegate.openAccessibilitySettings()
                }
                Divider()
            }
            Toggle(
                L10n.enabled,
                isOn: Binding(get: { appDelegate.enabled }, set: { appDelegate.setEnabled($0) })
            )
            Toggle(
                L10n.horizontal,
                isOn: Binding(get: { appDelegate.reverseHorizontal }, set: { appDelegate.setReverseHorizontal($0) })
            )
            .disabled(!appDelegate.enabled)
            Toggle(
                L10n.windowsStep,
                isOn: Binding(get: { appDelegate.windowsStep }, set: { appDelegate.setWindowsStep($0) })
            )
            Divider()
            Toggle(
                L10n.launchAtLogin,
                isOn: Binding(get: { appDelegate.launchAtLoginEnabled }, set: { appDelegate.setLaunchAtLogin($0) })
            )
            Divider()
            Button(L10n.quit) {
                NSApplication.shared.terminate(nil)
            }
        }
    }
}
