import AppKit
import AfterscreenCore

/// 120 Hz while moving; 30 Hz after 0.5 s still
struct CursorPollRate {
    static let moving: TimeInterval = 1.0 / 120
    static let still: TimeInterval = 1.0 / 30
    static let stillPolls = 60

    private var unchanged = 0
    private(set) var interval = CursorPollRate.moving

    mutating func observe(moved: Bool) {
        unchanged = moved ? 0 : unchanged + 1
        interval = unchanged >= CursorPollRate.stillPolls ? CursorPollRate.still : CursorPollRate.moving
    }
}

/// Three back-and-forth motions in any orientation, measured in millimeters.
struct ScreenShake {
    private let minimumStroke: CGFloat = 30
    private var turningPoint: CGPoint?
    private var farthest: CGPoint = .zero
    private var completed = 0

    mutating func observe(_ point: CGPoint, dragging: Bool) -> Bool {
        guard !dragging, let turningPoint = turningPoint else {
            self = ScreenShake()
            self.turningPoint = point
            farthest = point
            return false
        }
        let dx = farthest.x - turningPoint.x
        let dy = farthest.y - turningPoint.y
        let extent = hypot(dx, dy)
        let backX = point.x - farthest.x
        let backY = point.y - farthest.y
        if extent >= minimumStroke, hypot(backX, backY) >= minimumStroke,
           dx * backX + dy * backY < 0 {
            self.turningPoint = farthest
            farthest = point
            completed += 1
            guard completed == 5 else { return false }
            self = ScreenShake()
            return true
        }

        if hypot(point.x - turningPoint.x, point.y - turningPoint.y) > extent {
            farthest = point
        }
        return false
    }
}

/// Polls pointer position and image changes for one display
final class CursorTracker {
    var onPosition: ((Float, Float, Bool) -> Void)?
    var onImage: ((CursorImage) -> Void)?

    private let displayID: CGDirectDisplayID
    private let crop: CGRect?
    private let switchesScreens: Bool
    var receiverPosition: ReceiverPosition {
        didSet { arrangeDisplays() }
    }
    private var shake = ScreenShake()
    private var shakeDisplay: CGDirectDisplayID?
    private var millimetersPerPoint: CGFloat = 0
    private var lastGlobalPosition: CGPoint?
    private var timer: DispatchSourceTimer?
    private var rate = CursorPollRate()
    private var lastPosition: (Float, Float, Bool)?
    private var lastImage: Int?
    private var lastSeed: Int32?

    /// `crop`: display points the stream shows; nil for all
    init(displayID: CGDirectDisplayID, crop: CGRect? = nil, switchesScreens: Bool = false,
         receiverPosition: ReceiverPosition = .left) {
        self.displayID = displayID
        self.crop = crop
        self.switchesScreens = switchesScreens
        self.receiverPosition = receiverPosition
    }

    /// Global points the stream shows
    static func area(display: CGRect, crop: CGRect?) -> CGRect {
        guard let c = crop else { return display }
        return CGRect(x: display.minX + c.minX, y: display.minY + c.minY, width: c.width, height: c.height)
    }

    /// Quartz global coordinates (top-left origin); visible inside [min, max)
    static func normalize(point: CGPoint, displayBounds b: CGRect) -> (x: Float, y: Float, visible: Bool) {
        let visible = point.x >= b.minX && point.x < b.maxX && point.y >= b.minY && point.y < b.maxY
        guard b.width > 0, b.height > 0 else { return (0, 0, false) }
        return (Float((point.x - b.minX) / b.width), Float((point.y - b.minY) / b.height), visible)
    }

    /// Private CoreGraphics cursor image counter, about 2 µs
    /// `NSCursor.currentSystem` (about 300 µs) runs only on seed change
    static let seed: (@convention(c) () -> Int32)? = {
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGSCurrentCursorSeed") else { return nil }
        return unsafeBitCast(symbol, to: (@convention(c) () -> Int32).self)
    }()

    /// Changes entirely off the display are not moves
    static func isMove(from old: (Float, Float, Bool), to new: (Float, Float, Bool)) -> Bool {
        (old.2 || new.2) && old != new
    }

    /// Smallest bitmap ≥ 2x for Retina receivers; else the largest
    static func bitmap(_ cursor: NSCursor) -> NSBitmapImageRep? {
        let want = Int(cursor.image.size.width * 2)
        let reps = cursor.image.representations.compactMap { $0 as? NSBitmapImageRep }
        return reps.filter { $0.pixelsWide >= want }.min { $0.pixelsWide < $1.pixelsWide }
            ?? reps.max { $0.pixelsWide < $1.pixelsWide }
    }

    /// Hash of hot spot, size and 2x pixels
    /// Cheap enough for every poll
    static func fingerprint(_ cursor: NSCursor) -> Int {
        var h = Hasher()
        h.combine(cursor.hotSpot.x)
        h.combine(cursor.hotSpot.y)
        h.combine(cursor.image.size.width)
        h.combine(cursor.image.size.height)
        if let rep = bitmap(cursor), let bytes = rep.bitmapData {
            h.combine(rep.pixelsWide)
            h.combine(bytes: UnsafeRawBufferPointer(start: bytes, count: rep.bytesPerRow * rep.pixelsHigh))
        }
        return h.finalize()
    }

    func start() {
        arrangeDisplays()
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.setEventHandler { [weak self] in self?.poll() }
        schedule(timer)
        timer.resume()
        self.timer = timer
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }

    /// Sends the current image again on the next poll
    func resendImage() {
        lastImage = nil
        lastSeed = nil
    }

    private func schedule(_ timer: DispatchSourceTimer) {
        let interval = rate.interval
        timer.schedule(deadline: .now() + interval, repeating: interval, leeway: .milliseconds(interval > 0.02 ? 5 : 1))
    }

    private func poll() {
        guard let location = CGEvent(source: nil)?.location else { return }
        let changedGlobally = lastGlobalPosition != location
        lastGlobalPosition = location
        if switchesScreens {
            let dragging = NSEvent.pressedMouseButtons != 0
            if observeShake(at: location, dragging: dragging),
               switchScreen(from: location) { return }
        }
        let p = CursorTracker.normalize(point: location, displayBounds: CursorTracker.area(display: CGDisplayBounds(displayID), crop: crop))
        let moved = lastPosition.map { CursorTracker.isMove(from: $0, to: p) } ?? true
        if moved {
            lastPosition = p
            onPosition?(p.x, p.y, p.visible)
        }
        let before = rate.interval
        rate.observe(moved: moved || (switchesScreens && changedGlobally))
        if rate.interval != before, let timer = timer { schedule(timer) }
        if p.visible { pollImage() }
    }

    private func observeShake(at location: CGPoint, dragging: Bool) -> Bool {
        if let id = shakeDisplay, CGDisplayBounds(id).contains(location) {
            guard millimetersPerPoint > 0 else { return false }
        } else {
            shake = ScreenShake()
            var id: CGDirectDisplayID = 0
            var count: UInt32 = 0
            guard CGGetDisplaysWithPoint(location, 1, &id, &count) == .success, count == 1 else {
                shakeDisplay = nil
                return false
            }
            shakeDisplay = id
            let width = CGDisplayBounds(id).width
            millimetersPerPoint = width > 0 ? CGDisplayScreenSize(id).width / width : 0
            guard millimetersPerPoint > 0 else { return false }
        }
        return shake.observe(CGPoint(x: location.x * millimetersPerPoint, y: location.y * millimetersPerPoint),
                             dragging: dragging)
    }

    private func switchScreen(from point: CGPoint) -> Bool {
        let extended = CGDisplayBounds(displayID)
        let localDisplays = NSScreen.screens.compactMap {
            ($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
        }.filter { $0 != displayID }
        guard let localID = localDisplays.first(where: { CGDisplayIsBuiltin($0) != 0 }) ?? localDisplays.first else { return false }
        let local = CGDisplayBounds(localID)
        let onExtension = extended.contains(point)
        guard onExtension || local.contains(point) else { return false }
        let source = onExtension ? extended : local
        let target = onExtension ? local : extended
        guard source.width > 0, source.height > 0, target.width > 0, target.height > 0 else { return false }
        let x = (point.x - source.minX) / source.width
        let y = (point.y - source.minY) / source.height
        return CGWarpMouseCursorPosition(CGPoint(x: target.minX + max(0.05, min(0.95, x)) * target.width,
                                                y: target.minY + max(0.05, min(0.95, y)) * target.height)) == .success
    }

    /// Keeps macOS's normal edge crossing consistent with the physical placement.
    private func arrangeDisplays() {
        let extended = CGDisplayBounds(displayID)
        let localDisplays = NSScreen.screens.compactMap {
            ($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
        }.filter { $0 != displayID }
        guard let localID = localDisplays.first(where: { CGDisplayIsBuiltin($0) != 0 }) ?? localDisplays.first else { return }
        let local = CGDisplayBounds(localID)
        let wantedX = receiverPosition == .left ? local.minX - extended.width : local.maxX
        guard abs(extended.minX - wantedX) >= 1 || abs(extended.minY - local.minY) >= 1 else { return }
        var configuration: CGDisplayConfigRef?
        guard CGBeginDisplayConfiguration(&configuration) == .success, let configuration else { return }
        guard CGConfigureDisplayOrigin(configuration, displayID, Int32(wantedX.rounded()), Int32(local.minY.rounded())) == .success else {
            CGCancelDisplayConfiguration(configuration)
            return
        }
        if CGCompleteDisplayConfiguration(configuration, .forSession) != .success {
            CGCancelDisplayConfiguration(configuration)
        }
    }

    private func pollImage() {
        let seed = CursorTracker.seed?()
        guard seed == nil || seed != lastSeed, let cursor = NSCursor.currentSystem else { return }
        lastSeed = seed
        let print = CursorTracker.fingerprint(cursor)
        guard print != lastImage,
              let png = CursorTracker.bitmap(cursor)?.representation(using: .png, properties: [:]) else { return }
        lastImage = print
        let size = cursor.image.size
        onImage?(CursorImage(width: Int(size.width.rounded()), height: Int(size.height.rounded()),
                             hotX: Int(cursor.hotSpot.x.rounded()), hotY: Int(cursor.hotSpot.y.rounded()), png: png))
    }
}
