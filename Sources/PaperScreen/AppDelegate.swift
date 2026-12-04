import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let settings = Settings()
    private let overlay = OverlayController()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let enabledItem = NSMenuItem(title: "Show Paper", action: #selector(toggleEnabled), keyEquivalent: "")
    private let launchAtLoginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
    private let intensitySlider = NSSlider()
    private var textureItems: [NSMenuItem] = []
    private var appearanceObservation: NSKeyValueObservation?

    private var appearance: Appearance {
        NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .dark : .light
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "scroll", accessibilityDescription: "PaperScreen")
        buildMenu()
        statusItem.menu = menu
        observeSystem()
        apply()
        launchAtLoginOnFirstRun()
    }

    private func launchAtLoginOnFirstRun() {
        guard !settings.hasLaunchedBefore else { return }
        settings.hasLaunchedBefore = true
        try? SMAppService.mainApp.register()
    }

    private func buildMenu() {
        menu.delegate = self
        enabledItem.target = self
        launchAtLoginItem.target = self

        menu.addItem(enabledItem)
        menu.addItem(.separator())
        menu.addItem(intensityItem())
        menu.addItem(.separator())
        textureItems = Texture.all.map { texture in
            let item = NSMenuItem(title: texture.name, action: #selector(selectTexture), keyEquivalent: "")
            item.target = self
            item.representedObject = texture.id
            return item
        }
        textureItems.forEach(menu.addItem)
        menu.addItem(.separator())
        menu.addItem(launchAtLoginItem)
        menu.addItem(NSMenuItem(title: "Quit PaperScreen", action: #selector(NSApplication.terminate), keyEquivalent: "q"))
    }

    private func intensityItem() -> NSMenuItem {
        let label = NSTextField(labelWithString: "Intensity")
        label.font = .menuFont(ofSize: 0)
        label.textColor = .secondaryLabelColor

        intensitySlider.isContinuous = true
        intensitySlider.target = self
        intensitySlider.action = #selector(intensityChanged)
        intensitySlider.controlSize = .small

        let stack = NSStackView(views: [label, intensitySlider])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 4
        stack.edgeInsets = NSEdgeInsets(top: 4, left: 14, bottom: 4, right: 14)
        stack.frame = NSRect(x: 0, y: 0, width: 240, height: 48)
        intensitySlider.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -28).isActive = true

        let item = NSMenuItem()
        item.view = stack
        return item
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        let texture = settings.texture
        enabledItem.state = settings.isEnabled ? .on : .off
        launchAtLoginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        textureItems.forEach { $0.state = $0.representedObject as? String == texture.id ? .on : .off }
        intensitySlider.minValue = texture.intensityRange.lowerBound
        intensitySlider.maxValue = texture.intensityRange.upperBound
        intensitySlider.doubleValue = settings.intensity(of: texture, in: appearance)
        intensitySlider.isEnabled = settings.isEnabled
    }

    private func observeSystem() {
        appearanceObservation = NSApp.observe(\.effectiveAppearance) { [weak self] _, _ in
            Task { @MainActor in self?.apply() }
        }
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.rebuild() }
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.rebuild() }
        }
    }

    private func rebuild() {
        guard settings.isEnabled else { return }
        overlay.rebuildWindows()
        apply()
    }

    private func apply() {
        statusItem.button?.appearsDisabled = !settings.isEnabled
        guard settings.isEnabled else { return overlay.hide() }
        let variant = settings.texture.variant(for: appearance)
        overlay.show(variant, opacity: opacity(for: variant))
    }

    private func opacity(for variant: TextureVariant) -> Double {
        min(1, settings.intensity(of: settings.texture, in: appearance) * variant.boost)
    }

    @objc private func toggleEnabled() {
        settings.isEnabled.toggle()
        apply()
    }

    @objc private func selectTexture(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        settings.texture = Texture.named(id)
        settings.isEnabled = true
        apply()
    }

    @objc private func intensityChanged(_ sender: NSSlider) {
        let texture = settings.texture
        settings.setIntensity(sender.doubleValue, of: texture, in: appearance)
        overlay.setOpacity(opacity(for: texture.variant(for: appearance)))
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSAlert(error: error).runModal()
        }
    }
}
