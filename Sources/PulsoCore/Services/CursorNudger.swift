import Foundation
import CoreGraphics

/// Mueve el cursor 1 px y lo devuelve a su sitio. Imperceptible para el usuario,
/// pero reinicia el contador de inactividad del sistema (y con ello el de Teams, Slack, etc.).
/// Requiere permiso de Accesibilidad.
public struct CursorNudger: ActivitySimulating {
    public var offset: CGFloat

    public init(offset: CGFloat = 1) {
        self.offset = offset
    }

    public func simulateActivity() {
        guard let origin = CGEvent(source: nil)?.location else { return }
        let source = CGEventSource(stateID: .hidSystemState)
        let shifted = CGPoint(x: origin.x + offset, y: origin.y)
        for point in [shifted, origin] {
            CGEvent(mouseEventSource: source, mouseType: .mouseMoved,
                    mouseCursorPosition: point, mouseButton: .left)?
                .post(tap: .cghidEventTap)
        }
    }
}
