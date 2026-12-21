import SwiftUI

@main
struct ReverseScrollApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("Reverse Scroll", systemImage: "computermouse") {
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
