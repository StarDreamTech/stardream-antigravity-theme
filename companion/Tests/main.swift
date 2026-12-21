import Cocoa

// Run outside a conversation. No system mouse events are posted.
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let rail = Rail(
  window: CGRect(x: 0, y: 0, width: 1190, height: 800),
  composer: CGRect(x: 211, y: 47, width: 768, height: 112), exact: true)
let companion = Companion()
companion.play = Playground(rail, fraction: 0.87)
let pointer = CGPoint(x: -500, y: -500)
let dt = 1.0 / 30.0
func tick(_ n: Int, reduce: Bool = false, roam: Bool = false) {
  for _ in 0..<n { companion.play!.advance(dt, pointer: pointer, reduce: reduce, roam: roam) }
}
let panel = companion.panel
let view = companion.view
let size = view.bounds.size
func event(_ type: NSEvent.EventType, at p: CGPoint) {
  let location = panel.convertPoint(fromScreen: p)
  let e = NSEvent.mouseEvent(
    with: type, location: location, modifierFlags: [],
    timestamp: ProcessInfo.processInfo.systemUptime,
    windowNumber: panel.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1)!
  switch type {
  case .leftMouseDown: view.mouseDown(with: e)
  case .leftMouseDragged: view.mouseDragged(with: e)
  case .leftMouseUp: view.mouseUp(with: e)
  default: fatalError("Unexpected test event")
  }
}
func expect(_ ok: Bool, _ text: String) {
  guard ok else { fatalError("Failed: " + text) }
  print("OK", text)
}
let originalX = companion.play!.center
let start = CGPoint(x: originalX, y: rail.floor + 22)
expect(!panel.canBecomeKey && !panel.canBecomeMain, "no focus change")
expect(
  view.star.contains(.init(x: 39, y: 60), in: size) && !view.star.contains(.zero, in: size),
  "body hit and empty corner")
event(.leftMouseDown, at: start)
event(.leftMouseUp, at: start)
tick(10)
let happy = companion.play!.pet
expect(happy.happy && companion.play!.height > 10, "tap, smile and hop")
tick(42)
expect(companion.play!.height == 0 && !companion.play!.pet.happy, "land")
event(.leftMouseDown, at: start)
let end = CGPoint(x: rail.left + 25, y: rail.floor + 151)
event(.leftMouseDragged, at: end)
tick(3)
let carried = companion.play!.pet
expect(
  companion.play!.moved && carried.held && abs(companion.play!.center - end.x) < 0.1
    && companion.play!.height > 100, "two-axis drag")
event(.leftMouseUp, at: end)
tick(65)
expect(
  !companion.play!.pet.happy && companion.play!.height == 0
    && abs(companion.play!.center - end.x) < 0.1, "drop stays horizontally and does not trigger tap"
)
let ratio = rail.fraction(companion.play!.center)
let smaller = Rail(
  window: rail.window, composer: CGRect(x: 110, y: 80, width: 400, height: 155), exact: true)
companion.play!.resize(smaller)
expect(
  abs(companion.play!.center - smaller.point(ratio)) < 0.1 && smaller.floor == 237,
  "follows resized composer")
let startY = companion.play!.baseline
let at = CGPoint(x: companion.play!.center, y: startY + 24)
companion.play!.begin(at: at, calibrate: true)
companion.play!.drag(to: CGPoint(x: at.x, y: at.y - 34))
companion.play!.release()
tick(8)
expect(
  companion.play!.baseline == startY - 34 && companion.play!.height == 0,
  "Option-drag adjusts baseline")
let before = companion.play!.center
tick(240, reduce: true, roam: true)
expect(companion.play!.center == before && companion.play!.pet.still, "reduced motion")
tick(140, roam: true)
expect(abs(companion.play!.center - before) > 5, "walk")
for x in [-500, 1600] {
  event(.leftMouseDown, at: .init(x: companion.play!.center, y: 250))
  let point = CGPoint(x: x, y: 2000)
  event(.leftMouseDragged, at: point)
  expect(
    companion.play!.center == smaller.clamp(CGFloat(x))
      && companion.play!.height <= smaller.window.maxY - companion.play!.baseline - 96,
    "clamp within window")
  event(.leftMouseUp, at: point)
  tick(100)
}
if let target = NSRunningApplication.runningApplications(withBundleIdentifier: hostID).first {
  let locator = ComposerLocator()
  for _ in 0..<4 {
    if let position = locator.locate(target) {
      print("Detected rail", position.composer, "exact", position.exact)
      break
    }
    Thread.sleep(forTimeInterval: 0.5)
  }
}

// Optional visual fixtures for inspecting the three poses.
if let directory = ProcessInfo.processInfo.environment["XINGYA_FIXTURES"] {
  for (index, pose) in [Xingya(), happy, carried].enumerated() {
    let scale = 4
    let rep = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: Int(size.width) * scale,
      pixelsHigh: Int(size.height) * scale,
      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    let context = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = context
    context.cgContext.translateBy(x: 0, y: size.height * CGFloat(scale))
    context.cgContext.scaleBy(x: CGFloat(scale), y: -CGFloat(scale))
    pose.paint(size)
    NSGraphicsContext.restoreGraphicsState()
    try rep.representation(using: .png, properties: [:])!.write(
      to: URL(fileURLWithPath: directory + "/pose-\(index).png"))
  }
}
