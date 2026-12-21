import Cocoa

final class PetPanel: NSPanel {
  override var canBecomeKey: Bool { false }
  override var canBecomeMain: Bool { false }
}

final class PetView: NSView {
  override var isFlipped: Bool { true }
  override var isOpaque: Bool { false }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  weak var controller: Companion?
  var star = Xingya()
  override func draw(_ rect: NSRect) {
    NSColor.clear.setFill()
    rect.fill(using: .copy)
    star.paint(bounds.size)
  }
  private func location(_ event: NSEvent) -> CGPoint {
    window?.convertPoint(toScreen: event.locationInWindow) ?? NSEvent.mouseLocation
  }
  override func mouseDown(with event: NSEvent) {
    if event.modifierFlags.contains(.control) {
      rightMouseDown(with: event)
      return
    }
    controller?.play?.begin(at: location(event), calibrate: event.modifierFlags.contains(.option))
  }
  override func mouseDragged(with event: NSEvent) {
    controller?.play?.drag(to: location(event))
    controller?.render()
  }
  override func mouseUp(with event: NSEvent) {
    controller?.releaseMouse()
  }
  override func rightMouseDown(with event: NSEvent) {
    guard let controller else { return }
    let menu = NSMenu(title: "星芽")
    let label = controller.play?.rail.exact == true ? "星芽 · 跟随输入框" : "星芽 · 按窗口估算位置"
    menu.addItem(withTitle: label, action: nil, keyEquivalent: "")
    if !AXIsProcessTrusted() {
      let follow = menu.addItem(
        withTitle: "开启辅助功能以跟随输入框…", action: #selector(Companion.requestTracking), keyEquivalent: "")
      follow.target = controller
    }
    menu.addItem(withTitle: "⌥ 拖动可校准高度", action: nil, keyEquivalent: "")
    menu.addItem(.separator())
    if controller.play?.rail.exact == true && controller.themeButton.mode != nil {
      let toggle = menu.addItem(
        withTitle: controller.themeButton.mode?.actionTitle ?? "切换明暗模式",
        action: #selector(Companion.toggleTheme), keyEquivalent: "")
      toggle.target = controller
    }
    for (title, action) in [
      (controller.roam ? "暂停散步" : "继续散步", #selector(Companion.toggleRoam)),
      ("重置位置", #selector(Companion.resetPosition)),
      ("退出星芽", #selector(Companion.stop)),
    ] {
      let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
      item.target = controller
    }
    NSMenu.popUpContextMenu(menu, with: event, for: self)
  }
}

final class Companion: NSObject, NSApplicationDelegate {
  let panel = PetPanel(
    contentRect: NSRect(x: 0, y: 0, width: 78, height: 89),
    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
  let view = PetView()
  let locator = ComposerLocator()
  let themeButton = ThemeButton(frame: NSRect(x: 0, y: 0, width: 28, height: 28))
  let themePanel = PetPanel(
    contentRect: NSRect(x: 0, y: 0, width: 28, height: 28),
    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
  private let theme = ThemeSwitch()
  private var lastWindow: CGRect?
  private var nextCheck = 0.0
  var play: Playground?
  var roam = true
  private var anchor: CGFloat = 0.87
  private var animation: Timer?
  private var tracking: Timer?
  private var previousTime = 0.0
  private var missingSince: Double?
  private var lastStillPose: (held: Bool, happy: Bool)?
  private var now: Double { ProcessInfo.processInfo.systemUptime }

  override init() {
    super.init()
    for overlay in [panel, themePanel] {
      overlay.isOpaque = false
      overlay.backgroundColor = .clear
      overlay.level = .floating
      overlay.hasShadow = false
      overlay.hidesOnDeactivate = false
      overlay.isMovable = false
      overlay.isReleasedWhenClosed = false
      overlay.collectionBehavior = [
        .canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .transient,
      ]
    }
    panel.ignoresMouseEvents = true
    themeButton.target = self
    themeButton.action = #selector(toggleTheme)
    themePanel.contentView = themeButton
    view.controller = self
    view.frame = CGRect(origin: .zero, size: panel.frame.size)
    panel.contentView = view
  }

  @objc func toggleTheme() {
    guard themeButton.isEnabled, let host = NSWorkspace.shared.frontmostApplication,
      host.bundleIdentifier == hostID, let win = locator.window, AXIsProcessTrusted()
    else { return }
    themeButton.isEnabled = false
    Task { @MainActor in
      let switched = await self.theme.toggle(in: host, window: win)
      self.themeButton.isEnabled = true
      self.nextCheck = 0
      if !switched && host.isActive {
        self.themeButton.toolTip = "未能切换，请检查辅助功能权限或 Antigravity 的外观设置"
        NSSound.beep()
      }
      self.refresh()
    }
  }

  private func updateToolbar(_ rail: Rail) {
    guard rail.exact, let win = locator.window else {
      themePanel.orderOut(nil)
      return
    }
    guard locator.windowChanged || rail.window != lastWindow || now >= nextCheck else { return }
    lastWindow = rail.window
    nextCheck = now + 0.7
    guard let toolbar = theme.inspect(window: win) else {
      themePanel.orderOut(nil)
      return
    }
    themeButton.display(toolbar.mode)
    guard let slot = toolbar.frame, let top = NSScreen.screens.first?.frame.maxY else {
      themePanel.orderOut(nil)
      return
    }
    let frame = CGRect(x: slot.minX, y: top - slot.maxY, width: slot.width, height: slot.height)
    if themePanel.frame != frame { themePanel.setFrame(frame, display: true) }
    if !themePanel.isVisible { themePanel.orderFrontRegardless() }
  }

  @objc func requestTracking() {
    let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
    _ = AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
  }
  @objc func toggleRoam() { roam.toggle() }
  @objc func resetPosition() {
    anchor = 0.87
    if let rail = play?.rail { play = Playground(rail, fraction: anchor) }
    render()
  }
  @objc func stop() { NSApp.terminate(nil) }

  func applicationDidFinishLaunching(_ notification: Notification) {
    let events = NSWorkspace.shared.notificationCenter
    for event in [
      NSWorkspace.didActivateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification,
      NSWorkspace.didHideApplicationNotification, NSWorkspace.didUnhideApplicationNotification,
    ] {
      events.addObserver(self, selector: #selector(refresh), name: event, object: nil)
    }
    refresh()
  }

  private func hide() {
    play?.release(cancelled: true)
    panel.ignoresMouseEvents = true
    panel.orderOut(nil)
    themePanel.orderOut(nil)
    nextCheck = 0
    animation?.invalidate()
    animation = nil
  }

  @objc func refresh() {
    tracking?.invalidate()
    tracking = nil
    guard let host = NSWorkspace.shared.frontmostApplication, host.bundleIdentifier == hostID,
      !host.isHidden
    else {
      hide()
      return
    }
    update(host)
    let interval = AXIsProcessTrusted() ? 0.075 : 0.22
    let t = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
      guard let self else { return }
      if !host.isActive || host.isTerminated { self.refresh() } else { self.update(host) }
    }
    t.tolerance = interval * 0.15
    RunLoop.main.add(t, forMode: .common)
    tracking = t
  }

  private func update(_ host: NSRunningApplication) {
    guard !theme.busy else { return }
    guard let rail = locator.locate(host) else {
      if missingSince == nil { missingSince = now }
      if now - (missingSince ?? now) > 0.35 { hide() }
      return
    }
    missingSince = nil
    updateToolbar(rail)
    if play == nil || locator.windowChanged {
      play = Playground(rail, fraction: anchor)
    } else {
      play?.resize(rail, animate: animation != nil)
    }
    if animation == nil {
      previousTime = now
      render()
      panel.orderFrontRegardless()
      let t = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
        guard let self else { return }
        // Keep idle drawing at 30 Hz. Render every tick during a jump or drag.
        if self.play?.airborne == true || self.play?.held == true
          || self.now - self.previousTime >= 0.025
        {
          self.render()
        }
      }
      RunLoop.main.add(t, forMode: .common)
      animation = t
    }
  }

  func releaseMouse() {
    if let state = play, state.moved { anchor = state.rail.fraction(state.center) }
    play?.release()
    render()
  }

  func render() {
    let stamp = now
    let dt = min(0.045, max(0, stamp - previousTime))
    previousTime = stamp
    let pointer = NSEvent.mouseLocation
    let reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    play?.advance(dt, pointer: pointer, reduce: reduced, roam: roam)
    guard let state = play else { return }
    let size = panel.frame.size
    let x = state.center - size.width / 2
    let y = state.baseline + state.height - 6
    let origin = CGPoint(x: round(x), y: round(y))
    if panel.frame.origin != origin { panel.setFrameOrigin(origin) }
    view.star = state.pet
    let local = CGPoint(x: pointer.x - origin.x, y: size.height - (pointer.y - origin.y))
    let pass =
      !state.held && (pointer.y < state.baseline - 2 || !view.star.contains(local, in: size))
    if pass != panel.ignoresMouseEvents { panel.ignoresMouseEvents = pass }
    if reduced, let last = lastStillPose, last.held == state.pet.held, last.happy == state.pet.happy
    {
      return
    }
    lastStillPose = reduced ? (state.pet.held, state.pet.happy) : nil
    view.needsDisplay = true
  }
}
