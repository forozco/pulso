import Foundation
import IOKit.pwr_mgt

/// Aserción de energía de IOKit. Según el modo evita que se apague la pantalla
/// (`PreventUserIdleDisplaySleep`) o solo que se duerma la Mac (`PreventUserIdleSystemSleep`).
public final class PowerAssertion: SleepPreventing {
    private var assertionID: IOPMAssertionID = 0
    public private(set) var prevention: SleepPrevention?
    private let reason: String

    public init(reason: String = "Pulso mantiene la Mac despierta") {
        self.reason = reason
    }

    public func setPrevention(_ prevention: SleepPrevention?) {
        guard prevention != self.prevention else { return }
        release()
        guard let prevention else { return }
        let type: String
        switch prevention {
        case .display: type = kIOPMAssertionTypePreventUserIdleDisplaySleep
        case .system: type = kIOPMAssertionTypePreventUserIdleSystemSleep
        }
        var id: IOPMAssertionID = 0
        let result = IOPMAssertionCreateWithName(
            type as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason as CFString,
            &id)
        if result == kIOReturnSuccess {
            assertionID = id
            self.prevention = prevention
        }
    }

    private func release() {
        if assertionID != 0 { IOPMAssertionRelease(assertionID) }
        assertionID = 0
        prevention = nil
    }

    deinit {
        if assertionID != 0 { IOPMAssertionRelease(assertionID) }
    }
}
