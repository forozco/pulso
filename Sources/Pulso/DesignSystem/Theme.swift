import SwiftUI

/// Colores y medidas compartidas por toda la interfaz.
enum Theme {
    static let mint = Color(red: 0.42, green: 0.93, blue: 0.68)
    static let green = Color(red: 0.16, green: 0.72, blue: 0.47)
    static let deep = Color(red: 0.07, green: 0.45, blue: 0.32)
    /// Relleno de módulos y controles, como los del Centro de control (sin bordes).
    static let card = Color.primary.opacity(0.07)
    static let cardHover = Color.primary.opacity(0.12)
    static let onAccent = Color.black.opacity(0.85)

    static let panelWidth: CGFloat = 300
    /// Radio de la ventana del panel, similar al de los menús de la barra en macOS 26.
    static let panelCornerRadius: CGFloat = 18
    static let panelPadding: CGFloat = 14
    static let cornerRadius: CGFloat = 12
    static let chipRadius: CGFloat = 9
    static let menuRowRadius: CGFloat = 7

    /// Tipografía con los tamaños de los menús del sistema.
    static let body = Font.system(size: 13)
    static let sectionHeader = Font.system(size: 13, weight: .semibold)
    static let spring = Animation.spring(response: 0.35, dampingFraction: 0.85)
}
