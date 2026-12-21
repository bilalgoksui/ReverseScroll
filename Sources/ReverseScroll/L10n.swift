import Foundation

enum L10n {
    static let isTurkish = Locale.autoupdatingCurrent.language.languageCode?.identifier == "tr"

    static let enabled = isTurkish ? "Kaydırmayı ters çevir (fare)" : "Reverse scrolling (mouse)"
    static let horizontal = isTurkish ? "Yatay kaydırmayı da çevir" : "Reverse horizontal too"
    static let windowsStep = isTurkish ? "Windows tarzı teker adımı" : "Windows-style wheel steps"
    static let launchAtLogin = isTurkish ? "Girişte otomatik başlat" : "Launch at Login"
    static let grantPermission = isTurkish ? "Erişilebilirlik izni ver…" : "Grant Accessibility Access…"
    static let quit = isTurkish ? "Çıkış" : "Quit"
}
