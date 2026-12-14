import AppKit

@MainActor
final class OverlayController {
    private var windows: [OverlayWindow] = []

    func show(_ variant: TextureVariant, opacity: Double) {
        if windows.isEmpty { rebuildWindows() }
        let renderer = TextureRenderer()
        windows.forEach { window in
            window.display(renderer.render(variant, size: window.frame.size, scale: window.backingScaleFactor))
            window.setOpacity(opacity)
            window.orderFrontRegardless()
        }
    }

    func setOpacity(_ opacity: Double) {
        windows.forEach { $0.setOpacity(opacity) }
    }

    func hide() {
        windows.forEach { $0.close() }
        windows = []
    }

    func rebuildWindows() {
        hide()
        windows = NSScreen.screens.map(OverlayWindow.init)
    }
}

@MainActor
final class OverlayWindow: NSWindow {
    private let textureLayer = CALayer()

    init(screen: NSScreen) {
        let menuBarHeight = screen.frame.maxY - screen.visibleFrame.maxY
        var frame = screen.frame
        frame.size.height -= menuBarHeight
        super.init(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)

        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        animationBehavior = .none

        let view = NSView(frame: NSRect(origin: .zero, size: frame.size))
        view.wantsLayer = true
        textureLayer.frame = view.bounds
        textureLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        textureLayer.contentsGravity = .resize
        view.layer?.addSublayer(textureLayer)
        contentView = view
        setFrame(frame, display: false)
        excludeFromScreenshotWindowPicker()
    }

    private func excludeFromScreenshotWindowPicker() {
        _ = CGSSetWindowProperty(
            CGSMainConnectionID(),
            Int32(windowNumber),
            "IgnoreForScreencaptureWindowSelection" as CFString,
            kCFBooleanTrue
        )
    }

    func display(_ surface: IOSurface?) {
        let fade = CATransition()
        fade.type = .fade
        fade.duration = 0.25
        textureLayer.add(fade, forKey: "contents")
        textureLayer.contentsScale = backingScaleFactor
        textureLayer.contents = surface
    }

    func setOpacity(_ opacity: Double) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        textureLayer.opacity = Float(opacity)
        CATransaction.commit()
    }
}

@_silgen_name("CGSMainConnectionID")
private func CGSMainConnectionID() -> Int32

@_silgen_name("CGSSetWindowProperty")
private func CGSSetWindowProperty(_ connection: Int32, _ window: Int32, _ key: CFString, _ value: CFTypeRef) -> Int32
