import SwiftUI

/// Botón en forma de píldora. `prominent` lo pinta con el color de acento.
struct PillButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        PillButton(configuration: configuration, prominent: prominent)
    }

    private struct PillButton: View {
        let configuration: ButtonStyleConfiguration
        let prominent: Bool
        @StateObject private var hover = HoverState()

        var body: some View {
            configuration.label
                .foregroundStyle(prominent ? Theme.onAccent : Color.primary)
                .background(Capsule().fill(fill))
                .overlay(Capsule().strokeBorder(Theme.stroke, lineWidth: prominent ? 0 : 1))
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
                .onHover { hover.isHovering = $0 }
                .contentShape(Capsule())
        }

        private var fill: AnyShapeStyle {
            if prominent { return AnyShapeStyle(Theme.mint) }
            return AnyShapeStyle(hover.isHovering ? Theme.cardHover : Theme.card)
        }
    }
}
