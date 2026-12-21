import Cocoa

struct Playground {
  private(set) var rail: Rail
  private(set) var center: CGFloat
  private(set) var height: CGFloat = 0
  private(set) var pet = Xingya()
  private(set) var held = false
  private(set) var moved = false
  private var adjusting = false
  private var initialOffset: CGFloat = 0
  private var offset: CGFloat = 0
  var baseline: CGFloat {
    min(rail.window.maxY - 96, max(rail.window.minY + 48, rail.floor + offset))
  }
  private var origin = CGPoint.zero
  private var grab = CGPoint.zero
  private var speed: CGFloat = 0
  private static let gravity: CGFloat = 1450
  private var velocity: CGFloat = 0
  var airborne: Bool { height != 0 || velocity != 0 }
  private var destination: CGFloat?
  private var nextPlay: CGFloat = 3.5
  private var clock: CGFloat = 0
  private var lastTap: CGFloat = -2
  private var nextBlink: CGFloat = 2.2
  private var cooldown: CGFloat = 0

  init(_ rail: Rail, fraction: CGFloat) {
    self.rail = rail
    center = rail.point(fraction)
  }

  mutating func resize(_ newRail: Rail, animate: Bool = true) {
    guard newRail != rail || !animate else { return }
    // In Cocoa, Y increases upwards. Keep the feet in place relative to
    // the window when the composer changes height, even halfway through a hop.
    let oldFloor = baseline - rail.window.minY
    let sameMode = rail.exact == newRail.exact
    if !sameMode { offset = 0 }
    center = newRail.point(rail.fraction(center))
    rail = newRail
    destination = nil
    speed = 0
    let rise = baseline - rail.window.minY - oldFloor
    guard animate && sameMode else {
      height = 0
      velocity = 0
      return
    }
    guard rise != 0 && !(adjusting && held) else { return }
    if !airborne && !held && abs(rise) < 2 { return }
    height -= rise
    guard !held else { return }
    if height < 0 {
      jumpOntoRail()
    } else if rise < 0 {
      // If an attachment disappears during takeoff, gently turn back down.
      velocity = min(velocity, 80)
    }
  }

  private mutating func jumpOntoRail() {
    let clearance = min(9, -height * 0.25)
    velocity = sqrt(2 * Self.gravity * (clearance - height))
  }

  private mutating func fly(_ dt: CGFloat) {
    guard airborne else { return }
    // A raised ledge can be above the feet. Only land on the way down.
    height += velocity * dt - Self.gravity * dt * dt / 2
    velocity -= Self.gravity * dt
    if height <= 0 && velocity <= 0 {
      height = 0
      pet.stretch = -min(0.18, -velocity / 1900)
      velocity = velocity < -180 ? min(130, -velocity * 0.3) : 0
    }
  }

  mutating func begin(at p: CGPoint, calibrate: Bool = false) {
    adjusting = calibrate
    initialOffset = baseline - rail.floor
    held = true
    moved = false
    origin = p
    grab = .init(x: p.x - center, y: p.y - baseline - height)
    destination = nil
    velocity = 0
    speed = 0
  }

  mutating func drag(to p: CGPoint) {
    guard held else { return }
    if !moved && hypot(p.x - origin.x, p.y - origin.y) < 4 { return }
    moved = true
    let next = rail.clamp(p.x - grab.x)
    speed = max(-400, min(400, (next - center) * 45))
    center = next
    if adjusting {
      offset = initialOffset + p.y - origin.y
      offset = baseline - rail.floor
      height = 0
    } else {
      height = min(max(0, rail.window.maxY - baseline - 96), max(0, p.y - grab.y - baseline))
    }
  }

  mutating func release(cancelled: Bool = false) {
    guard held else { return }
    if !cancelled && !moved { lastTap = clock }
    if cancelled {
      height = 0
      if adjusting { offset = initialOffset }
    }
    held = false
    moved = false
    nextPlay = clock + 6.5
    speed = 0
    if height < 0 { jumpOntoRail() }
  }

  mutating func advance(_ dt: CGFloat, pointer p: CGPoint, reduce: Bool, roam: Bool) {
    clock += dt
    let since = clock - lastTap
    let dx = p.x - center
    let dy = p.y - baseline - height - 28
    let near = hypot(dx, dy) < 98
    let follow = near && !held && !reduce
    if near { cooldown = clock + 1.4 }
    pet.look.x += ((follow ? max(-1, min(1, dx / 45)) : 0) - pet.look.x) * min(1, dt * 12)
    pet.look.y += ((follow ? max(-1, min(1, -dy / 45)) : 0) - pet.look.y) * min(1, dt * 12)
    pet.still = reduce
    pet.held = held && moved
    pet.happy = !held && since < 0.96
    pet.time = clock
    pet.sparkle = !reduce && pet.happy && since > 0.12 ? (since - 0.12) / 0.84 : 0
    if clock > nextBlink + 0.15 { nextBlink = clock + .random(in: 2.7...5.8) }
    pet.blink = !reduce && !held && clock >= nextBlink
    if reduce {
      if !held { height = 0 }
      pet.look = .zero
      velocity = 0
      speed = 0
      pet.stretch = 0
      pet.tilt = 0
      return
    }

    let playing = !held && !airborne && roam && clock >= cooldown
    if playing && clock >= nextPlay {
      let side: CGFloat = center > rail.point(0.5) ? -1 : 1
      destination = rail.clamp(center + side * .random(in: 60...175))
      nextPlay = clock + .random(in: 8...15)
    }
    if !held {
      if let goal = destination, playing {
        let distance = goal - center
        let target = max(-36, min(36, distance * 3))
        speed += (target - speed) * min(1, dt * 8)
        if abs(distance) < 0.8 {
          destination = nil
          speed = 0
        }
        center = rail.clamp(center + speed * dt)
      } else {
        speed = 0
      }
      if since >= 0.12 && since - dt < 0.12 { velocity = max(velocity, 300) }
      fly(dt)
    }
    let stride = sin(clock * 11) * min(1, abs(speed) / 30)
    let tip =
      held ? speed * 0.035 : pet.happy ? sin(since * 11) * 11 : 1.4 * sin(clock * 2.1) + stride * 6
    pet.tilt += (tip - pet.tilt) * min(1, dt * 11)
    let stretch: CGFloat
    if held {
      stretch = moved ? 0.09 : -0.08
    } else if since < 0.12 {
      stretch = -0.16
    } else if abs(height) > 1 {
      stretch = 0.08
    } else {
      stretch = 0.025 * sin(clock * 2.4) + stride * 0.045
    }
    pet.stretch += (stretch - pet.stretch) * min(1, dt * 13)
  }
}
