import Cocoa

enum ThemeMode {
  case dark, light

  init?(classes: [String]) {
    if classes.contains("theme-dark") {
      self = .dark
    } else if classes.contains("theme-light") {
      self = .light
    } else {
      return nil
    }
  }

  var opposite: Self { self == .dark ? .light : .dark }
  var actionTitle: String { self == .dark ? "切换到浅色" : "切换到深色" }
  var symbol: String { self == .dark ? "sun.max.fill" : "moon.stars.fill" }
  var labels: [String] { self == .dark ? ["Dark", "深色"] : ["Light", "浅色"] }
}

// AX uses top-left screen coordinates. Reserve room for the host's controls,
// including title breadcrumbs and any additional buttons from side panels.
struct ThemeToolbar {
  let mode: ThemeMode
  let frame: CGRect?

  static func slot(window: CGRect, controls: [CGRect]) -> CGRect? {
    let right = controls.filter { $0.midX > window.midX && $0.width <= 48 }
    guard let anchor = right.max(by: { $0.maxX < $1.maxX }) else { return nil }
    let size = min(32, max(24, anchor.height))
    var box = CGRect(
      x: anchor.minX - size - 4, y: anchor.midY - size / 2, width: size, height: size)
    for occupied in controls.sorted(by: { $0.minX > $1.minX }) {
      if box.insetBy(dx: -3, dy: 0).intersects(occupied) {
        box.origin.x = occupied.minX - size - 4
      }
    }
    guard box.minX >= window.midX, window.contains(box) else { return nil }
    return box.integral
  }
}

extension AXUIElement {
  fileprivate var role: String { attribute(self, "AXRole") as? String ?? "" }
  fileprivate var subrole: String { attribute(self, "AXSubrole") as? String ?? "" }
  fileprivate var children: [AXUIElement] { attribute(self, "AXChildren") as? [AXUIElement] ?? [] }
  fileprivate var mode: ThemeMode? {
    ThemeMode(classes: attribute(self, "AXDOMClassList") as? [String] ?? [])
  }

  fileprivate func named(_ names: [String]) -> Bool {
    ["AXTitle", "AXDescription"].contains { key in
      guard let text = attribute(self, key) as? String else { return false }
      return names.contains(text)
    }
  }

  // Only traverse container roles. In particular, never inspect the editor's value.
  fileprivate func find(_ match: (AXUIElement, String) -> Bool, limit: Int = 160) -> AXUIElement? {
    var queue = [self]
    var index = 0
    while index < min(limit, queue.count) {
      let item = queue[index]
      index += 1
      let type = item.role
      if match(item, type) { return item }
      if ["AXWindow", "AXGroup", "AXScrollArea", "AXWebArea", "AXSplitGroup"].contains(type) {
        queue.append(contentsOf: item.children.prefix(60))
      }
    }
    return nil
  }

  fileprivate func button(_ names: [String]) -> AXUIElement? {
    find { item, role in role == "AXButton" && item.named(names) }
  }

  fileprivate func press() -> Bool {
    AXUIElementPerformAction(self, kAXPressAction as CFString) == .success
  }
}

// The preset is shared by both modes. Use only Antigravity's own appearance
// toggle so the system appearance, preset and other preferences stay untouched.
final class ThemeSwitch {
  private var window: AXUIElement?
  private var root: AXUIElement?
  private var settings: AXUIElement?
  private(set) var busy = false

  func inspect(window win: AXUIElement) -> ThemeToolbar? {
    if window != win || root?.mode == nil {
      window = win
      root = win.find({ item, role in role == "AXGroup" && item.mode != nil }, limit: 40)
    }
    settings = nil
    guard let root, let mode = root.mode, let frame = bounds(win) else { return nil }
    var controls = [CGRect]()
    var hasSidebarToggle = false
    let header = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: 38)
    func visit(_ item: AXUIElement, depth: Int) {
      guard depth < 18, let f = bounds(item), f.height > 3, header.intersects(f) else { return }
      let type = item.role
      if type == "AXGroup" {
        if item.subrole == "AXLandmarkNavigation" {
          if f.height > frame.height / 2 {
            settings = item.children.first {
              $0.role == "AXButton" && $0.named(["Settings", "设置"])
            }
          } else {
            controls.append(f)
          }
          return
        }
        for child in item.children.prefix(20) { visit(child, depth: depth + 1) }
      } else if f.height <= 48 && f.width > 1 {
        if type == "AXButton" && f.maxX < frame.midX
          && item.named(["Toggle Sidebar", "切换侧边栏", "切换侧栏"])
        {
          hasSidebarToggle = true
        }
        controls.append(f)
      }
    }
    visit(root, depth: 0)
    guard settings != nil || hasSidebarToggle else { return nil }
    return ThemeToolbar(mode: mode, frame: ThemeToolbar.slot(window: frame, controls: controls))
  }

  // A collapsed sidebar removes its Settings button. Use the app's Open
  // Settings shortcut in that case, addressed only to Antigravity.
  private func openSettings(_ host: NSRunningApplication) -> Bool {
    if let settings, let frame = bounds(settings), frame.width > 4 {
      return settings.press()
    }
    guard host.isActive,
      let down = CGEvent(keyboardEventSource: nil, virtualKey: 43, keyDown: true),
      let up = CGEvent(keyboardEventSource: nil, virtualKey: 43, keyDown: false)
    else { return false }
    for event in [down, up] {
      event.flags = .maskCommand
      event.postToPid(host.processIdentifier)
    }
    return true
  }

  private func dialog(in root: AXUIElement) -> AXUIElement? {
    root.find(
      { item, role in
        role == "AXGroup" && item.subrole == "AXApplicationDialog"
          && item.named(["Settings", "设置"])
      }, limit: 24)
  }

  // Wait for each UI transition rather than sending keys or assuming a fixed delay.
  @MainActor private func waitFor(_ lookup: () -> AXUIElement?) async -> AXUIElement? {
    let end = ProcessInfo.processInfo.systemUptime + 0.85
    repeat {
      if let result = lookup() { return result }
      try? await Task.sleep(nanoseconds: 20_000_000)
    } while ProcessInfo.processInfo.systemUptime < end
    return nil
  }

  @MainActor func toggle(in host: NSRunningApplication, window win: AXUIElement) async -> Bool {
    guard !busy, host.bundleIdentifier == hostID, AXIsProcessTrusted() else { return false }
    let app = AXUIElementCreateApplication(host.processIdentifier)
    func active() -> Bool {
      host.isActive && element(app, "AXFocusedWindow") == win
    }
    guard active(), let toolbar = inspect(window: win), let root,
      dialog(in: root) == nil
    else { return false }
    let target = toolbar.mode.opposite
    busy = true
    defer { busy = false }
    guard active(), openSettings(host), let box = await waitFor({ self.dialog(in: root) }) else {
      return false
    }
    // Close only the Settings dialog opened by this operation.
    defer {
      if self.dialog(in: root) == box {
        _ = box.button(["Close", "关闭"])?.press()
      }
    }
    guard active(), let tab = await waitFor({ box.button(["Appearance", "外观"]) }), active(),
      tab.press()
    else { return false }
    let toggle = await waitFor {
      box.find { item, role in
        role == "AXCheckBox" && item.subrole == "AXToggleButton" && item.named(target.labels)
      }
    }
    guard active(), let toggle, let group = element(toggle, "AXParent"),
      group.subrole == "AXApplicationGroup",
      group.children.contains(where: { $0.named(toolbar.mode.labels) }),
      group.children.contains(where: { $0.named(["System", "系统", "跟随系统"]) }),
      root.mode == toolbar.mode, toggle.press()
    else { return false }
    return await waitFor { root.mode == target ? root : nil } != nil
  }
}
