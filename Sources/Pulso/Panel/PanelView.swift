import PulsoCore
import SwiftUI

/// Panel que se abre al pulsar el icono de la barra de menú.
struct PanelView: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(spacing: 14) {
            HeroView()
            PrimaryActionButton()
            if controller.needsAccessibilityPrompt {
                PermissionBanner()
            }
            ModePicker()
            DurationPicker()
            StatsRow()
            PanelFooter()
        }
        .padding(.horizontal, Theme.panelPadding)
        .padding(.top, 20)
        .padding(.bottom, 8)
        .frame(width: Theme.panelWidth)
        .overlay {
            // Filo fino como el de los menús (el vidrio de macOS 26 ya dibuja el suyo).
            if !LiquidGlass.isAvailable {
                RoundedRectangle(cornerRadius: Theme.panelCornerRadius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5)
                    .allowsHitTesting(false)
            }
        }
        .animation(.modeChange, value: controller.isActive)
        .animation(Theme.spring, value: controller.needsAccessibilityPrompt)
    }
}
