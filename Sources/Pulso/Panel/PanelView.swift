import PulsoCore
import SwiftUI

/// Panel que se abre al pulsar el icono de la barra de menú.
struct PanelView: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(spacing: 14) {
            HeroView()
            PrimaryActionButton()
            if !controller.hasAccessibility {
                PermissionBanner()
            }
            DurationPicker()
            StatsRow()
            PanelFooter()
        }
        .padding(.horizontal, Theme.panelPadding)
        .padding(.top, 20)
        .padding(.bottom, 8)
        .frame(width: Theme.panelWidth)
        .nativeMenuWindowChrome()
        .animation(Theme.spring, value: controller.isActive)
        .animation(Theme.spring, value: controller.hasAccessibility)
    }
}
