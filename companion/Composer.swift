import ApplicationServices
import Cocoa

let hostID = "com.google.antigravity"

struct Rail: Equatable {
  let window: CGRect
  let composer: CGRect
  let exact: Bool

  // Cocoa coordinates. Keep the cursor, focus ring and text below the pet.
  var left: CGFloat { composer.minX + 29 }
  var right: CGFloat { composer.maxX - 29 }
  var floor: CGFloat { composer.maxY + 2 }
  func clamp(_ x: CGFloat) -> CGFloat { min(right, max(left, x)) }
  func point(_ fraction: CGFloat) -> CGFloat { left + (right - left) * fraction }
  func fraction(_ x: CGFloat) -> CGFloat { (clamp(x) - left) / max(1, right - left) }
}

private func attribute(_ elem: AXUIElement, _ key: String) -> CFTypeRef? {
  var result: CFTypeRef?
  AXUIElementCopyAttributeValue(elem, key as CFString, &result)
  return result
}

private func element(_ elem: AXUIElement, _ key: String) -> AXUIElement? {
  guard let value = attribute(elem, key), CFGetTypeID(value) == AXUIElementGetTypeID() else {
    return nil
  }
  return (value as! AXUIElement)
}

private func bounds(_ elem: AXUIElement) -> CGRect? {
  var p = CGPoint.zero
  var s = CGSize.zero
  guard let pos = attribute(elem, "AXPosition"), let size = attribute(elem, "AXSize"),
    CFGetTypeID(pos) == AXValueGetTypeID(), CFGetTypeID(size) == AXValueGetTypeID(),
    AXValueGetValue(pos as! AXValue, .cgPoint, &p),
    AXValueGetValue(size as! AXValue, .cgSize, &s)
  else { return nil }
  return CGRect(origin: p, size: s)
}

// Only query the active Antigravity window's roles and geometry, never AXValue text.
final class ComposerLocator {
  private var pid: pid_t = -1
  private var app: AXUIElement?
  private var field: AXUIElement?
  private(set) var windowChanged = false
  private var window: AXUIElement?
  private var nextScan = 0.0
  private var manualEnabled = false

  private func findEditor(in win: AXUIElement, frame: CGRect) -> AXUIElement? {
    let deadline = ProcessInfo.processInfo.systemUptime + 0.45
    var queue: [AXUIElement] = [win]
    var count = 0
    while let item = queue.popLast(), count < 650 {
      if ProcessInfo.processInfo.systemUptime > deadline { return nil }
      count += 1
      guard let role = attribute(item, "AXRole") as? String else { continue }
      if role == "AXTextArea", let r = bounds(item), r.width >= 160,
        r.height >= 12, r.midY > frame.minY + frame.height * 0.34,
        frame.contains(CGPoint(x: r.midX, y: r.midY))
      {
        return item
      }
      if ["AXWindow", "AXWebArea", "AXScrollArea", "AXGroup", "AXSplitGroup", "AXUnknown"].contains(
        role),
        let children = attribute(item, "AXChildren") as? [AXUIElement]
      {
        queue.append(contentsOf: children.suffix(100))
      }
    }
    return nil
  }

  private func composer(around area: AXUIElement, in frame: CGRect) -> CGRect? {
    guard let edit = bounds(area), edit.width > 150 else { return nil }
    var parent = area
    var result: CGRect?
    for _ in 0..<12 {
      guard let p = element(parent, "AXParent"), let r = bounds(p) else { break }
      if r.width > edit.width + 70 || r.height > min(frame.height * 0.72, edit.height + 225) {
        break
      }
      if r.height >= edit.height + 24, r.width >= edit.width, r.minY <= edit.minY,
        r.maxY >= edit.maxY
      {
        result = r
      }
      parent = p
    }
    guard let r = result, frame.contains(r), r.width >= 170, r.minY > frame.minY + 85 else {
      return nil
    }
    return r
  }

  private func flip(_ r: CGRect) -> CGRect {
    CGRect(
      x: r.minX, y: (NSScreen.screens.first?.frame.maxY ?? 0) - r.maxY, width: r.width,
      height: r.height)
  }

  func locate(_ target: NSRunningApplication) -> Rail? {
    windowChanged = false
    guard AXIsProcessTrusted() else { return estimated(target.processIdentifier) }
    if pid != target.processIdentifier {
      pid = target.processIdentifier
      app = AXUIElementCreateApplication(pid)
      AXUIElementSetMessagingTimeout(app!, 0.14)
      manualEnabled = false
      window = nil
    }
    guard let app else { return nil }
    if !manualEnabled {
      AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
      manualEnabled = true
    }
    guard let win = element(app, "AXFocusedWindow") ?? element(app, "AXMainWindow"),
      (attribute(win, "AXMinimized") as? Bool) != true, let frame = bounds(win),
      frame.width >= 300, frame.height >= 220
    else { return nil }
    if window == nil || !CFEqual(window!, win) {
      window = win
      field = nil
      windowChanged = true
      nextScan = 0
    }
    let now = ProcessInfo.processInfo.systemUptime
    // Attachments may replace the wrapper without moving the text area.
    // Keep the expensive editor search cached, but re-check its ancestors.
    if let field, let r = composer(around: field, in: frame) {
      return Rail(window: flip(frame), composer: flip(r), exact: true)
    }
    guard now >= nextScan else { return nil }
    field = findEditor(in: win, frame: frame)
    guard let field, let r = composer(around: field, in: frame) else {
      nextScan = now + 0.5
      return nil
    }
    nextScan = 0
    return Rail(window: flip(frame), composer: flip(r), exact: true)
  }

  // Without Accessibility permission, align to a standard single-line chat.
  private func estimated(_ owner: pid_t) -> Rail? {
    let list = CGWindowListCopyWindowInfo(
      [.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
    for row in (list as? [[String: Any]]) ?? [] {
      guard row[kCGWindowOwnerPID as String] as? Int32 == owner,
        row[kCGWindowLayer as String] as? Int == 0,
        let data = row[kCGWindowBounds as String] as? [String: Any],
        let frame = CGRect(dictionaryRepresentation: data as CFDictionary),
        frame.width >= 380, frame.height > 240
      else { continue }
      let w = flip(frame)
      let sidebar: CGFloat = w.width > 980 ? 250 : 0
      let width = min(768, w.width - sidebar - 64)
      let r = CGRect(x: w.midX + (sidebar - width) / 2, y: w.minY + 24, width: width, height: 82)
      return Rail(window: w, composer: r, exact: false)
    }
    return nil
  }
}
