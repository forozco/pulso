import Foundation
import IOKit.pwr_mgt

/// Aserción de IOKit que evita que la pantalla se apague (y se bloquee) por inactividad.
public final class DisplaySleepAssertion: DisplaySleepPreventing {
    private var assertionID: IOPMAssertionID = 0
    private let reason: String

    public init(reason: String = "Pulso mantiene tu estado activo") {
        self.reason = reason
    }

    public var isPreventing: Bool { assertionID != 0 }

    public func setPreventing(_ preventing: Bool) {
        if preventing, assertionID == 0 {
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                reason as CFString,
                &assertionID)
            if result != kIOReturnSuccess { assertionID = 0 }
        } else if !preventing, assertionID != 0 {
            IOPMAssertionRelease(assertionID)
            assertionID = 0
        }
    }

    deinit {
        if assertionID != 0 { IOPMAssertionRelease(assertionID) }
    }
}
