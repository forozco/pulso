import AppKit
import PulsoCore
import SwiftUI

/// Pie: abrir al iniciar sesión, versión y salir.
struct PanelFooter: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Abrir al iniciar sesión").font(.system(size: 12))
                Spacer()
                Toggle("Abrir al iniciar sesión", isOn: launchAtLoginBinding)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .tint(Theme.green)
            }

            Divider().opacity(0.5)

            HStack {
                Text("Pulso \(Self.version)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer()
                Button("Salir") { NSApp.terminate(nil) }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .keyboardShortcut("q")
            }
        }
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(get: { controller.launchAtLogin }, set: { controller.setLaunchAtLogin($0) })
    }

    private static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
}
