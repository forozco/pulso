import PulsoCore
import SwiftUI

/// Panel que se abre al pulsar el icono de la barra de menú.
struct PanelView: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(spacing: 16) {
            HeroView()
            PrimaryActionButton()
            if !controller.hasAccessibility {
                PermissionBanner()
            }
            DurationPicker()
            StatsRow()
            PanelFooter()
        }
        .padding(.horizontal, 18)
        .padding(.top, 22)
        .padding(.bottom, 14)
        .frame(width: Theme.panelWidth)
        .animation(Theme.spring, value: controller.isActive)
        .animation(Theme.spring, value: controller.hasAccessibility)
    }
}
