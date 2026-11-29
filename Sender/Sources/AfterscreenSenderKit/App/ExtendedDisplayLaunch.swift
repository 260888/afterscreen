import AppKit
import ApplicationServices

/// Moves a newly activated application's main window to the clicked extension.
final class ExtendedDisplayLaunch {
    private let displayID: CGDirectDisplayID
    private var observer: NSObjectProtocol?

    init(displayID: CGDirectDisplayID) {
        self.displayID = displayID
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            if let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
                self?.activated(app)
            }
        }
    }

    deinit {
        if let observer = observer { NSWorkspace.shared.notificationCenter.removeObserver(observer) }
    }

    static func requestAccess() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private func activated(_ app: NSRunningApplication) {
        guard UserDefaults.standard.bool(forKey: "openAppsOnExtendedDisplay"),
              app.activationPolicy == .regular, app.bundleIdentifier != "com.apple.finder",
              AXIsProcessTrusted(),
              CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .leftMouseDown) < 1.5,
              let location = CGEvent(source: nil)?.location, CGDisplayBounds(displayID).contains(location)
        else { return }
        moveWindow(of: app, attempts: 10)
    }

    private func moveWindow(of app: NSRunningApplication, attempts: Int) {
        guard app.isActive, CGDisplayIsActive(displayID) != 0,
              UserDefaults.standard.bool(forKey: "openAppsOnExtendedDisplay") else { return }
        let element = AXUIElementCreateApplication(app.processIdentifier)
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXMainWindowAttribute as CFString, &result) == .success,
              let result = result, CFGetTypeID(result) == AXUIElementGetTypeID() else {
            if attempts > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                    self?.moveWindow(of: app, attempts: attempts - 1)
                }
            }
            return
        }
        let bounds = CGDisplayBounds(displayID)
        let window = result as! AXUIElement
        var position: CFTypeRef?
        if AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &position) == .success,
           let position = position, CFGetTypeID(position) == AXValueGetTypeID() {
            var current = CGPoint.zero
            if AXValueGetValue(position as! AXValue, .cgPoint, &current), bounds.contains(current) { return }
        }
        var origin = CGPoint(x: bounds.minX + 32, y: bounds.minY + 48)
        if let value = AXValueCreate(.cgPoint, &origin) {
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value)
        }
    }
}
