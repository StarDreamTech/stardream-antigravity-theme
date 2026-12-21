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
  private var drop: CGFloat = 0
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

  mutating func resize(_ newRail: Rail) {
    guard newRail != rail else { return }
    center = newRail.point(rail.fraction(center))
    if rail.exact != newRail.exact { offset = 0 }
    rail = newRail
    destination = nil
    speed = 0
    if !moved {
      height = 0
      drop = 0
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
    drop = 0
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
    drop = 0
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
      drop = 0
      speed = 0
      pet.stretch = 0
      pet.tilt = 0
      return
    }

    let playing = !held && roam && clock >= cooldown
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
      if since >= 0.12 && since - dt < 0.12 { drop = 247 }
      drop -= 960 * dt
      height += drop * dt
      if height <= 0 {
        height = 0
        if drop < -105 {
          pet.stretch = -0.18
          drop = min(135, -drop * 0.31)
        } else {
          drop = 0
        }
      }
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
    } else if height > 1 {
      stretch = 0.08
    } else {
      stretch = 0.025 * sin(clock * 2.4) + stride * 0.045
    }
    pet.stretch += (stretch - pet.stretch) * min(1, dt * 13)
  }
}
