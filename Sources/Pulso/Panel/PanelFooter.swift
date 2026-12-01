import AppKit
import PulsoCore
import SwiftUI

/// Pie al estilo de los menús del sistema: ajuste de inicio de sesión y "Salir de Pulso".
struct PanelFooter: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(spacing: 6) {
            Divider()

            HStack {
                Text("Abrir al iniciar sesión").font(Theme.body)
                Spacer()
                Toggle("Abrir al iniciar sesión", isOn: launchAtLoginBinding)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .tint(Theme.green)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 2)

            Divider()

            MenuRowButton(title: "Salir de Pulso", shortcut: "⌘Q") {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q")

            Text("Pulso \(Self.version)")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.bottom, 2)
        }
        .padding(.horizontal, -8)
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(get: { controller.launchAtLogin }, set: { controller.setLaunchAtLogin($0) })
    }

    private static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
}
