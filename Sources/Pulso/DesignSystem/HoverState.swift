import SwiftUI

/// Estado de hover sin `@State`: las Command Line Tools de Apple no incluyen el plugin
/// de macros de SwiftUI que `@State` necesita en los SDK recientes, así que la app
/// evita `@State` para poder compilarse sin Xcode.
final class HoverState: ObservableObject {
    @Published var isHovering = false
}
