import Cocoa

private func rgb(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
  NSColor(
    srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
    blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

private func ellipse(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> NSBezierPath {
  NSBezierPath(ovalIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2))
}

private func line(_ points: [CGPoint], _ color: NSColor, _ width: CGFloat) {
  let path = NSBezierPath()
  path.move(to: points[0])
  path.curve(to: points[3], controlPoint1: points[1], controlPoint2: points[2])
  path.lineWidth = width
  path.lineCapStyle = .round
  color.setStroke()
  path.stroke()
}

private func drawLayer(_ transform: AffineTransform, _ paint: () -> Void) {
  NSGraphicsContext.saveGraphicsState()
  (transform as NSAffineTransform).concat()
  paint()
  NSGraphicsContext.restoreGraphicsState()
}

// The neutral Starclip 星芽 contour and leaf curves are adapted under MIT.
// Local coordinates use the same downward y axis as the 240 × 240 artwork.
struct Xingya {
  static let body: NSBezierPath = {
    let shape = NSBezierPath()
    shape.move(to: .init(x: 82.26, y: 77.81))
    shape.curve(
      to: .init(x: 116.79, y: 35.06), controlPoint1: .init(x: 99.71, y: 64.42),
      controlPoint2: .init(x: 94.8, y: 35.82))
    shape.curve(
      to: .init(x: 156, y: 76.52), controlPoint1: .init(x: 138.78, y: 34.29),
      controlPoint2: .init(x: 138.09, y: 63.75))
    shape.curve(
      to: .init(x: 206.07, y: 100.69), controlPoint1: .init(x: 173.91, y: 89.3),
      controlPoint2: .init(x: 199.93, y: 80.6))
    shape.curve(
      to: .init(x: 178.44, y: 147.7), controlPoint1: .init(x: 212.21, y: 120.77),
      controlPoint2: .init(x: 185.79, y: 126.96))
    shape.curve(
      to: .init(x: 166.97, y: 196.64), controlPoint1: .init(x: 171.1, y: 168.43),
      controlPoint2: .init(x: 186.04, y: 183.78))
    shape.curve(
      to: .init(x: 120, y: 189), controlPoint1: .init(x: 147.9, y: 209.5),
      controlPoint2: .init(x: 142, y: 189))
    shape.curve(
      to: .init(x: 73.03, y: 196.64), controlPoint1: .init(x: 98, y: 189),
      controlPoint2: .init(x: 92.1, y: 209.5))
    shape.curve(
      to: .init(x: 61.56, y: 147.7), controlPoint1: .init(x: 53.96, y: 183.78),
      controlPoint2: .init(x: 68.9, y: 168.43))
    shape.curve(
      to: .init(x: 33.93, y: 100.69), controlPoint1: .init(x: 54.21, y: 126.96),
      controlPoint2: .init(x: 27.79, y: 120.77))
    shape.curve(
      to: .init(x: 82.26, y: 77.81), controlPoint1: .init(x: 40.07, y: 80.6),
      controlPoint2: .init(x: 64.8, y: 91.2))
    return shape
  }()

  private static let honey = NSGradient(
    colors: [rgb(0xfff6d4), rgb(0xffe194), rgb(0xffd360), rgb(0xeaaa34)],
    atLocations: [0, 0.52, 0.83, 1], colorSpace: .sRGB)!
  private static let blush = NSGradient(starting: rgb(0xff887b, 0.9), ending: rgb(0xff887b, 0))!
  private static let leaf = NSGradient(starting: rgb(0x75c493), ending: rgb(0xc7f4b0))!

  var time: CGFloat = 0
  var tilt: CGFloat = 0
  var stretch: CGFloat = 0
  var look = CGPoint.zero
  var happy = false
  var held = false
  var blink = false
  var sparkle: CGFloat = 0
  var still = false

  func pose(_ size: CGSize) -> AffineTransform {
    var t = AffineTransform()
    t.translate(x: size.width / 2, y: size.height - 6)
    t.scale(x: 0.306 * (1 - stretch * 0.57), y: 0.306 * (1 + stretch))
    t.translate(x: 0, y: -74)
    t.rotate(byDegrees: tilt)
    t.translate(x: -120, y: -125)
    return t
  }

  func contains(_ p: CGPoint, in size: CGSize) -> Bool {
    guard let inverse = pose(size).inverted() else { return false }
    let q = inverse.transform(p)
    return Self.body.contains(q) || CGRect(x: 94, y: 10, width: 51, height: 39).contains(q)
  }

  func paint(_ size: CGSize) {
    drawLayer(pose(size)) {
      var sprout = AffineTransform()
      sprout.translate(x: 117, y: 39)
      sprout.rotate(byDegrees: -6 - tilt * 0.9 + (still ? 0 : sin(time * 3) * 6))
      drawLayer(sprout) {
        line(
          [.init(x: 0, y: 6), .init(x: -1, y: -3), .init(x: 0, y: -9), .init(x: 1, y: -12)],
          rgb(0x5e9a74), 3.4)
        let leaves = NSBezierPath()
        leaves.move(to: .init(x: 1, y: -10))
        leaves.curve(
          to: .init(x: -17, y: -13), controlPoint1: .init(x: -3, y: -19),
          controlPoint2: .init(x: -14, y: -20))
        leaves.curve(
          to: .init(x: 1, y: -10), controlPoint1: .init(x: -12, y: -7),
          controlPoint2: .init(x: -4, y: -6))
        leaves.move(to: .init(x: 1, y: -12))
        leaves.curve(
          to: .init(x: 22, y: -19), controlPoint1: .init(x: 4, y: -25),
          controlPoint2: .init(x: 18, y: -27))
        leaves.curve(
          to: .init(x: 1, y: -12), controlPoint1: .init(x: 18, y: -10),
          controlPoint2: .init(x: 8, y: -8))
        Self.leaf.draw(in: leaves, angle: -90)
        rgb(0x498364).setStroke()
        leaves.lineWidth = 2
        leaves.stroke()
      }
      NSGraphicsContext.saveGraphicsState()
      let shadow = NSShadow()
      shadow.shadowColor = rgb(0x5a3216, 0.26)
      shadow.shadowOffset = NSSize(width: 0, height: -2)
      shadow.shadowBlurRadius = 4
      shadow.set()
      rgb(0xffd66e).setFill()
      Self.body.fill()
      NSGraphicsContext.restoreGraphicsState()
      Self.honey.draw(in: Self.body, relativeCenterPosition: .init(x: -0.3, y: -0.45))
      rgb(0xd29637).setStroke()
      Self.body.lineWidth = 2.1
      Self.body.stroke()
      rgb(0xfffef1, 0.94).setFill()
      ellipse(59, 103, 12, 5).fill()
      ellipse(105, 59, 5, 9).fill()
      ellipse(118, 45, 2.8, 2.8).fill()
      ellipse(79, 98, 2.5, 2.5).fill()
      var face = AffineTransform()
      face.translate(x: look.x * 4, y: look.y * 3)
      drawLayer(face) {
        for sign: CGFloat in [-1, 1] {
          let x = 120 + sign * 23
          Self.blush.draw(
            in: ellipse(120 + 40 * sign, 135, happy ? 22 : 17, 12), relativeCenterPosition: .zero)
          if happy {
            line(
              [
                .init(x: x - 9, y: 122), .init(x: x - 4, y: 111), .init(x: x + 4, y: 111),
                .init(x: x + 9, y: 122),
              ], rgb(0x562926), 4.6)
          } else {
            let px = x + look.x * 3
            let py = 119 + look.y * 2
            rgb(0x48251f).setFill()
            ellipse(px, py, held ? 9 : 7.8, blink ? 1.8 : held ? 13 : 10.8).fill()
            if !blink {
              NSColor.white.setFill()
              ellipse(px - 2, py - 4, 2.7, 3.4).fill()
            }
          }
        }
        if held || happy {
          rgb(0x784035).setFill()
          ellipse(120, 141, happy ? 10 : 5, happy ? 8 : 6).fill()
          if happy {
            rgb(0xf3958f).setFill()
            ellipse(120, 145, 6, 3).fill()
          }
        } else {
          line(
            [
              .init(x: 110, y: 138), .init(x: 115, y: 146), .init(x: 125, y: 146),
              .init(x: 130, y: 138),
            ], rgb(0x663331), 4)
        }
      }
    }
    if sparkle > 0 {
      var fx = AffineTransform()
      fx.translate(x: size.width / 2 + 23, y: size.height - 51 - 22 * sparkle)
      fx.scale(0.6 + 0.4 * sin(sparkle * .pi))
      drawLayer(fx) {
        let heart = NSBezierPath()
        heart.move(to: .init(x: 0, y: 6))
        heart.curve(
          to: .zero, controlPoint1: .init(x: -14, y: -2), controlPoint2: .init(x: -5, y: -10))
        heart.curve(
          to: .init(x: 0, y: 6), controlPoint1: .init(x: 5, y: -10),
          controlPoint2: .init(x: 14, y: -2))
        rgb(0xff7798, min(1, 3 * (1 - sparkle))).setFill()
        heart.fill()
      }
    }
  }
}
