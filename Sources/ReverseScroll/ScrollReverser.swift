import AppKit
import CoreGraphics

/// Reverses mouse-wheel scrolling with a CGEventTap. Trackpad and other
/// gesture-based scrolls (continuous, with a scroll or momentum phase) pass through.
enum ScrollReverser {
    nonisolated(unsafe) static var reverseVertical = true
    nonisolated(unsafe) static var reverseHorizontal = false
    /// Minimum lines one wheel notch scrolls (0 = leave macOS acceleration alone).
    nonisolated(unsafe) static var linesPerNotch: Int64 = 3
    nonisolated(unsafe) private static var tap: CFMachPort?

    static var isRunning: Bool { tap != nil }

    static var hasPermission: Bool { AXIsProcessTrusted() }

    static func requestPermission() {
        let key = "AXTrustedCheckOptionPrompt"
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    @discardableResult
    static func start() -> Bool {
        if tap != nil { return true }
        let mask = CGEventMask(1 << CGEventType.scrollWheel.rawValue)
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: nil
        ) else { return false }
        let source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        tap = port
        return true
    }

    static func isMouseWheel(_ event: CGEvent) -> Bool {
        if event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0 { return true }
        // Some mice send continuous (smooth) events, but never with a gesture phase.
        return event.getIntegerValueField(.scrollWheelEventScrollPhase) == 0
            && event.getIntegerValueField(.scrollWheelEventMomentumPhase) == 0
    }

    /// macOS accelerates a classic wheel: one slow notch moves about a pixel.
    /// Give every notch at least `lines` lines, like Windows; fast spins that
    /// macOS already accelerated beyond that keep their larger step.
    static func applyMinimumStep(_ event: CGEvent, lines: Int64) {
        guard lines > 0, event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0 else { return }
        for (delta, fixed) in [
            (CGEventField.scrollWheelEventDeltaAxis1, CGEventField.scrollWheelEventFixedPtDeltaAxis1),
            (.scrollWheelEventDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2),
        ] {
            let d = event.getIntegerValueField(delta)
            let f = event.getDoubleValueField(fixed)
            let sign: Int64 = d != 0 ? d.signum() : (f > 0 ? 1 : (f < 0 ? -1 : 0))
            guard sign != 0, abs(d) < lines else { continue }
            // Setting the line delta makes CoreGraphics recompute the point and fixed-point deltas.
            event.setIntegerValueField(delta, value: sign * lines)
        }
    }

    static func invert(_ event: CGEvent, vertical: Bool, horizontal: Bool) {
        var fields: [(CGEventField, CGEventField, CGEventField)] = []
        if vertical {
            fields.append((.scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1))
        }
        if horizontal {
            fields.append((.scrollWheelEventDeltaAxis2, .scrollWheelEventPointDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2))
        }
        for (delta, point, fixed) in fields {
            let d = event.getIntegerValueField(delta)
            let p = event.getIntegerValueField(point)
            let f = event.getDoubleValueField(fixed)
            event.setIntegerValueField(delta, value: -d)
            event.setIntegerValueField(point, value: -p)
            event.setDoubleValueField(fixed, value: -f)
        }
    }

    private static let callback: CGEventTapCallBack = { _, type, event, _ in
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap = ScrollReverser.tap { CGEvent.tapEnable(tap: tap, enable: true) }
        case .scrollWheel:
            if ScrollReverser.isMouseWheel(event) {
                ScrollReverser.applyMinimumStep(event, lines: ScrollReverser.linesPerNotch)
                ScrollReverser.invert(
                    event,
                    vertical: ScrollReverser.reverseVertical,
                    horizontal: ScrollReverser.reverseHorizontal
                )
            }
        default:
            break
        }
        return Unmanaged.passUnretained(event)
    }
}
