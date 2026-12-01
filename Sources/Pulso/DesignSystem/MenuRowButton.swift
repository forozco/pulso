import SwiftUI

/// Fila de acción con el aspecto de un elemento de menú del sistema:
/// texto a la izquierda, atajo en gris a la derecha y resaltado redondeado al pasar el ratón.
struct MenuRowButton: View {
    let title: String
    var shortcut: String?
    let action: () -> Void

    @StateObject private var hover = HoverState()

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                if let shortcut {
                    Text(shortcut).foregroundStyle(.secondary)
                }
            }
            .font(Theme.body)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Theme.menuRowRadius, style: .continuous)
                    .fill(hover.isHovering ? Theme.cardHover : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover.isHovering = $0 }
    }
}
