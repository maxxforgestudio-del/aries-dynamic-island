import AppKit

/// Aries Code, the code workspace, can show lessons, focus time, downloads and builds in the island.
/// It sends `aries://` links marked `app=aries-code`. They count only after the person presses Allow here.
/// The answer, and a click on one of its activities, go back through `aries-code://` links.
enum AriesCodeLink {
    static let pref = "ariesCodeLink"           // "" not asked | on | off
    static let bundleID = "com.maxxforge.ariescode"
    private static let back = "aries-code://maxxforge.aries-workspace/"
    private static var asking = false

    static var isInstalled: Bool { NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) != nil }
    static var state: String { UserDefaults.standard.string(forKey: pref) ?? "" }
    static var isOn: Bool { state == "on" }

    /// Only links that open Aries Code itself are kept.
    static func link(_ s: String?) -> URL? {
        guard let s, s.hasPrefix(back), let u = URL(string: s) else { return nil }
        return u
    }

    /// Asks once at a time. `reply` tells Aries Code what was chosen.
    static func ask(reply: Bool, then done: @escaping (Bool) -> Void = { _ in }) {
        if isOn { if reply { answer(true) }; done(true); return }
        guard !asking else { return }
        asking = true
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let a = NSAlert()
            a.messageText = "Let Aries Code use the island?"
            a.informativeText = "Your lesson, focus time, downloads and finished builds will show here. It stays on this Mac. You can turn it off in Settings, Popups."
            a.addButton(withTitle: "Allow")
            a.addButton(withTitle: "Don't Allow")
            let yes = a.runModal() == .alertFirstButtonReturn
            asking = false
            UserDefaults.standard.set(yes ? "on" : "off", forKey: pref)
            if reply { answer(yes) }
            done(yes)
        }
    }

    private static func answer(_ yes: Bool) {
        if isInstalled, let u = URL(string: "\(back)island?ok=\(yes ? 1 : 0)") { NSWorkspace.shared.open(u) }
    }
}
