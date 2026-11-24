import Foundation
import CoreGraphics

/// Lee el tiempo de inactividad global de la sesión (HID).
public struct SystemIdleTimeProvider: IdleTimeProviding {
    public init() {}

    public func secondsSinceLastInput() -> TimeInterval {
        // kCGAnyInputEventType (~0): cualquier evento de teclado, ratón o trackpad.
        guard let anyInput = CGEventType(rawValue: ~0) else { return 0 }
        return CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
    }
}
