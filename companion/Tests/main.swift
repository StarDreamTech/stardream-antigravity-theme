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
// The overlay must yield to the app's title and native controls.
let toolbarWindow = CGRect(x: 2, y: 33, width: 1455, height: 889)
let controls = [1355, 1387, 1419].map { CGRect(x: 2 + $0, y: 39, width: 28, height: 28) }
let slot = ThemeToolbar.slot(window: toolbarWindow, controls: controls)
expect(slot == CGRect(x: 1325, y: 39, width: 28, height: 28), "theme button alongside More actions")
let title = CGRect(x: 265, y: 39, width: 1085, height: 28)
expect(
  ThemeToolbar.slot(window: toolbarWindow, controls: controls + [title]) == nil,
  "hide when title fills the toolbar")
expect(
  ThemeToolbar.slot(window: toolbarWindow, controls: []) == nil, "do not cover an unknown toolbar")
let compact = CGRect(x: -700, y: 50, width: 680, height: 580)
let zoomed = CGRect(x: -64, y: 56, width: 32, height: 32)
expect(
  ThemeToolbar.slot(window: compact, controls: [zoomed])
    == CGRect(x: -100, y: 56, width: 32, height: 32), "zoomed toolbar on a second screen")
expect(
  !companion.themePanel.canBecomeKey && !companion.themePanel.canBecomeMain,
  "switch doesn't take focus")
expect(ThemeMode(classes: ["theme-standalone"]) == nil, "ignore unknown appearance")
for mode in [ThemeMode.dark, .light] {
  companion.themeButton.display(mode)
  expect(
    companion.themeButton.image != nil && companion.themeButton.toolTip == mode.actionTitle
      && mode.opposite.opposite == mode, "sun and moon actions")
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
// Measured composer frames with and without an attachment, in Cocoa points.
let empty = Rail(
  window: rail.window, composer: CGRect(x: 211, y: 24, width: 768, height: 82), exact: true)
let photo = Rail(
  window: rail.window, composer: CGRect(x: 211, y: 32, width: 768, height: 118), exact: true)
var star = Playground(empty, fraction: 0.5)
func stepStar(_ frames: Int, fps: CGFloat = 60, reduce: Bool = false) {
  for _ in 0..<frames { star.advance(1 / fps, pointer: pointer, reduce: reduce, roam: false) }
}
for fps: CGFloat in [30, 60, 120] {
  star.resize(photo)
  expect(star.baseline + star.height == empty.floor, "takeoff at previous position")
  var peak: CGFloat = 0
  for _ in 0..<Int(fps) {
    star.resize(photo)
    stepStar(1, fps: fps)
    peak = max(peak, star.height)
  }
  expect((8...10).contains(peak) && !star.airborne, "clears the new edge and rests")
  star.resize(empty)
  expect(star.height == 44, "no jump cut on attachment removal")
  stepStar(Int(fps / 10), fps: fps)
  expect((35...38).contains(star.height), "accelerates downward")
  var hit = false
  var rebound: CGFloat = 0
  for _ in 0..<Int(fps) {
    stepStar(1, fps: fps)
    if star.height == 0 && star.pet.stretch < 0 { hit = true }
    if hit { rebound = max(rebound, star.height) }
  }
  expect(
    (2...6).contains(rebound) && !star.airborne && star.baseline == empty.floor,
    "soft touchdown, one small bounce and settle")
}
star.resize(photo)
stepStar(5)
let midair = star.baseline + star.height
star.resize(empty)
expect(star.baseline + star.height == midair, "quick removal keeps current position")
stepStar(3)
star.resize(photo)
stepStar(60)
expect(!star.airborne, "repeated changes settle")
let shifted = Rail(
  window: photo.window.offsetBy(dx: 23, dy: 60), composer: photo.composer.offsetBy(dx: 23, dy: 60),
  exact: true)
star.resize(shifted)
expect(!star.airborne && star.baseline == shifted.floor, "window translation follows immediately")
star.resize(empty, animate: false)
expect(!star.airborne, "no stale hop after switching apps")
star.resize(photo)
stepStar(1, reduce: true)
expect(!star.airborne && star.baseline == photo.floor, "reduce motion snaps to edge")
star.begin(at: CGPoint(x: star.center, y: photo.floor + 20))
star.drag(to: CGPoint(x: star.center, y: photo.floor + 75))
star.resize(empty)
expect(star.baseline + star.height == photo.floor + 55, "attachment removal while held")
star.release()
stepStar(60)
expect(!star.airborne && star.baseline == empty.floor, "release onto changed edge")
star.begin(at: CGPoint(x: star.center, y: empty.floor + 10), calibrate: true)
star.drag(to: CGPoint(x: star.center, y: empty.floor + 4))
star.release()
star.resize(photo)
stepStar(60)
expect(star.baseline == photo.floor - 6 && !star.airborne, "keeps manual offset across attachments")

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
