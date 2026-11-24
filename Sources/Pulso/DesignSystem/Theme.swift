import SwiftUI

/// Colores y medidas compartidas por toda la interfaz.
enum Theme {
    static let mint = Color(red: 0.42, green: 0.93, blue: 0.68)
    static let green = Color(red: 0.16, green: 0.72, blue: 0.47)
    static let deep = Color(red: 0.07, green: 0.45, blue: 0.32)
    static let card = Color.primary.opacity(0.06)
    static let cardHover = Color.primary.opacity(0.10)
    static let stroke = Color.primary.opacity(0.08)
    static let onAccent = Color.black.opacity(0.85)

    static let panelWidth: CGFloat = 300
    static let cornerRadius: CGFloat = 14
    static let chipRadius: CGFloat = 10
    static let spring = Animation.spring(response: 0.35, dampingFraction: 0.85)
}
