import Cocoa

// Match the host's 28-point toolbar, without activating the companion.
final class ThemeButton: NSButton {
  private(set) var mode: ThemeMode?
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  override var acceptsFirstResponder: Bool { false }

  func display(_ value: ThemeMode) {
    toolTip = value.actionTitle
    guard value != mode else { return }
    mode = value
    isBordered = false
    title = ""
    imagePosition = .imageOnly
    image = NSImage(systemSymbolName: value.symbol, accessibilityDescription: value.actionTitle)?
      .withSymbolConfiguration(.init(pointSize: 15, weight: .medium))
    setAccessibilityLabel(value.actionTitle)
    let dark = value == .dark
    contentTintColor =
      dark
      ? NSColor(srgbRed: 1, green: 0.8, blue: 0.47, alpha: 1)
      : NSColor(srgbRed: 0.28, green: 0.3, blue: 0.64, alpha: 1)
    wantsLayer = true
    layer?.cornerRadius = 8
    layer?.backgroundColor = contentTintColor?.withAlphaComponent(dark ? 0.10 : 0.08).cgColor
    layer?.borderWidth = 0.7
    layer?.borderColor = contentTintColor?.withAlphaComponent(0.23).cgColor
  }
}
