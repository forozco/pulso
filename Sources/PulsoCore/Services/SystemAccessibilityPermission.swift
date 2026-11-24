import AppKit
import ApplicationServices

public struct SystemAccessibilityPermission: AccessibilityPermissionProviding {
    public init() {}

    public var isGranted: Bool { AXIsProcessTrusted() }

    @discardableResult
    public func requestIfNeeded() -> Bool {
        // Literal de kAXTrustedCheckOptionPrompt (evita el global mutable de C).
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    public func openSystemSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else { return }
        NSWorkspace.shared.open(url)
    }
}
