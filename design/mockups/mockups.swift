import Cocoa
import ImageIO

// Mockups for three new Touchbar Claude animations, drawn with the app's own mascot
// (Renderer.drawMascot + Pose from Sources/Mascot.swift) and saved as GIFs.

// MARK: Palette & helpers (Mascot.swift keeps its own copies file-private)
func col(_ v: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: a)
}
enum P {
    static let clay = col(0xD97757), paper = col(0xF4F1EA), pole = col(0xD9D4CB), gold = col(0xF2C14E)
    static let wood = col(0x8A5A3B), steel = col(0xA7AFB8), steelDark = col(0x7D858F), ink = col(0x4A4A4A)
    static let blue = col(0x6FB7E8), blueLight = col(0xCFEAFA), green = col(0x8BD17C)
}
func c01(_ x: Double) -> Double { min(1, max(0, x)) }
func sg(_ t: Double, _ a: Double, _ b: Double) -> Double { c01((t - a) / (b - a)) }
func out2(_ x: Double) -> Double { 1 - (1 - x) * (1 - x) }
func inOut2(_ x: Double) -> Double { x < 0.5 ? 2 * x * x : 1 - pow(-2 * x + 2, 2) / 2 }
func in3(_ x: Double) -> Double { x * x * x }
func mix(_ a: Double, _ b: Double, _ k: Double) -> Double { a + (b - a) * k }
func wrap(_ a: Double, _ b: Double) -> Double { let r = a.truncatingRemainder(dividingBy: b); return r < 0 ? r + b : r }
struct Rng {
    var s: UInt64
    init(_ seed: Int) { s = UInt64(truncatingIfNeeded: seed &* 2654435761 &+ 1013904223) | 1 }
    mutating func next() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double((s >> 33) & 0xFFFFFF) / Double(0xFFFFFF) }
}
func glyph(_ c: CGContext, _ rows: [String], x: CGFloat, y: CGFloat, px: CGFloat, color: CGColor) {
    var rects: [CGRect] = []
    for (r, row) in rows.enumerated() {
        for (i, ch) in row.enumerated() where ch == "#" {
            rects.append(CGRect(x: x + CGFloat(i) * px, y: y + CGFloat(r) * px, width: px, height: px))
        }
    }
    c.setFillColor(color); c.beginPath(); c.addRects(rects); c.fillPath()
}
let ground: CGFloat = 86

struct MockFrame { var title: String; var subtitle: String }
typealias MockScene = (CGContext, Double) -> MockFrame

// MARK: 1. Falls asleep when you're away, wakes up and waves

let zGlyph = ["####", "..#.", ".#..", "####"]
let checkGlyph = ["......#", ".....##", "#...##.", "##.##..", ".###...", "..#...."]

/// k = 0 standing ... 1 curled up on the ground (legs folded under, arms tucked in).
func lieDown(_ p: inout Pose, _ k: CGFloat) {
    guard k > 0 else { return }
    p.legHipPivot = true
    p.bodyDY += 22 * k
    for i in 0..<4 { p.legLift[i] = 22 * k }
    p.bodySY *= 1 - 0.1 * k
    p.lArm.dx += 5 * k; p.rArm.dx -= 5 * k
    p.lArm.dy += 10 * k; p.rArm.dy += 10 * k
}

let sleepLength = 9.0
func sleepScene(_ c: CGContext, _ T: Double) -> MockFrame {
    let t = wrap(T, sleepLength)
    var p = Pose()
    var f = MockFrame(title: "Napping", subtitle: "Away for 12m · wake me if you need me")
    let breath = CGFloat(sin(t * 2 * .pi / 3.0))
    if t < 1.0 {                                   // drowsy: eyes droop, one slow blink
        p.bodySY = 1 + 0.02 * breath
        p.blink = CGFloat(mix(1, 0.45, inOut2(sg(t, 0.15, 0.85))))
        if t > 0.5 && t < 0.66 { p.blink = 0.15 }
        p.eyeDY = CGFloat(2 * sg(t, 0.15, 0.85))
        f = MockFrame(title: "Ready", subtitle: "No keyboard or mouse for 5m...")
    } else if t < 6.2 {                            // curls up and sleeps, breathing slowly
        let k = CGFloat(inOut2(sg(t, 1.0, 1.8)))
        lieDown(&p, k)
        p.blink = CGFloat(mix(0.45, 0.15, Double(k)))
        p.eyeDY = 2 + 2 * k
        if t > 1.8 {
            p.bodySY *= 1 + 0.025 * breath
            p.lArm.dy -= 0.8 * breath; p.rArm.dy -= 0.8 * breath
        }
    } else if t < 6.6 {                            // you're back: wakes with a start
        lieDown(&p, CGFloat(1 - out2(sg(t, 6.2, 6.38))))
        p.gy = CGFloat(-10 * sin(.pi * sg(t, 6.3, 6.6)))
        p.eyeDY = -2
        f = MockFrame(title: "Welcome back!", subtitle: "Finished while you were away · 3m ago")
    } else {                                       // waves: something happened while you were gone
        let w = t - 6.6
        let settle = CGFloat(1 - inOut2(sg(t, 8.5, 9.0)))
        let wave = CGFloat(sin(w * 2 * .pi * 2.2))
        p.eyes = .happy
        p.rArmReach = 6 * settle
        p.rArm.rot = (-58 + 24 * wave) * settle
        p.bodyRot = 1.5 * wave * settle
        f = MockFrame(title: "Welcome back!", subtitle: "Finished while you were away · 3m ago")
    }
    Renderer.drawMascot(c, p)

    if t >= 2.0 && t < 6.2 {                       // zzz drifting up and fading
        var e = 2.0
        while e < 6.2 {
            let u = (t - e) / 2.4
            if u >= 0 && u <= 1 {
                let px = CGFloat(2.2 + 1.8 * u)
                let x = CGFloat(98 + 26 * u + 3 * sin(u * 7)), y = CGFloat(12 - 46 * u)
                glyph(c, zGlyph, x: x, y: y, px: px, color: col(0xF4F1EA, CGFloat(min(1, u * 6) * (1 - u * u))))
            }
            e += 1.1
        }
    }
    if t >= 6.62 {                                 // ✓ pops up: a session finished while you were away
        let sc = CGFloat(out2(sg(t, 6.62, 6.78))) * (1 - CGFloat(inOut2(sg(t, 8.5, 8.9))))
        let bob = CGFloat(sin((t - 6.62) * 2 * .pi * 1.4)) * 2
        let px: CGFloat = 3.4, w = 7 * px, h = 6 * px
        let o = CGPoint(x: 114, y: -18 + bob)
        c.saveGState()
        c.translateBy(x: o.x + w / 2, y: o.y + h / 2); c.scaleBy(x: sc, y: sc); c.translateBy(x: -w / 2, y: -h / 2)
        glyph(c, checkGlyph, x: 0, y: 0, px: px, color: P.green)
        c.restoreGState()
    }
    return f
}

// MARK: 2. Hot Mac: sweats, puts the hammer down and fans itself

func swingAngle(_ u: Double) -> Double {         // same swing as the working animation
    if u < 0.34 { return mix(95, -35, out2(u / 0.34)) }
    if u < 0.48 { return -35 - 5 * sin(.pi * (u - 0.34) / 0.14) }
    if u < 0.58 { return mix(-35, 95, in3((u - 0.48) / 0.10)) }
    return 95 - 10 * sin(.pi * (u - 0.58) / 0.14)
}
func drawHammer(_ c: CGContext) {
    c.setFillColor(P.wood); c.fill(CGRect(x: 110, y: 4, width: 5, height: 30))
    c.setFillColor(P.steel); c.fill(CGRect(x: 101, y: -4, width: 23, height: 11))
    c.setFillColor(P.steelDark); c.fill(CGRect(x: 119, y: -4, width: 5, height: 11))
    c.setFillColor(P.clay); c.fill(CGRect(x: 85, y: 22, width: 33, height: 22))
}
func drawHammerOnGround(_ c: CGContext) {
    c.setFillColor(P.wood); c.fill(CGRect(x: 127, y: 81, width: 30, height: 5))
    c.setFillColor(P.steel); c.fill(CGRect(x: 117, y: 63, width: 11, height: 23))
    c.setFillColor(P.steelDark); c.fill(CGRect(x: 117, y: 63, width: 11, height: 5))
}
/// Round paper fan with pleats, held up from the hand; scale pops it in and out.
func drawFan(_ c: CGContext, scale: CGFloat) {
    c.setFillColor(P.wood); c.fill(CGRect(x: 110, y: 8, width: 4, height: 18))
    c.saveGState()
    let cx: CGFloat = 112, cy: CGFloat = -2
    c.translateBy(x: cx, y: cy + 10); c.scaleBy(x: scale, y: scale); c.translateBy(x: -cx, y: -cy - 10)
    let r: CGFloat = 12, cell: CGFloat = 2
    var y = -r
    while y < r {
        let mid = y + cell / 2
        let half = (sqrt(max(0, r * r - mid * mid)) / cell).rounded() * cell
        var x = -half, i = 0
        while x < half {
            c.setFillColor(i % 2 == 0 ? P.paper : P.pole)
            c.fill(CGRect(x: cx + x, y: cy + y, width: cell, height: cell))
            x += cell; i += 1
        }
        y += cell
    }
    c.restoreGState()
    c.setFillColor(P.clay); c.fill(CGRect(x: 85, y: 22, width: 33, height: 22))   // hand over the handle
}
func drawDrop(_ c: CGContext, x: CGFloat, y: CGFloat) {
    c.setFillColor(P.blue)
    c.fill(CGRect(x: x + 1, y: y, width: 2, height: 2))
    c.fill(CGRect(x: x, y: y + 2, width: 4, height: 4))
    c.setFillColor(P.blueLight); c.fill(CGRect(x: x + 1, y: y + 2, width: 1, height: 2))
}

let hotLength = 4.8
func hotScene(_ c: CGContext, _ T: Double) -> MockFrame {
    let t = wrap(T, hotLength)
    var p = Pose()
    p.eyes = .focused
    p.rArmReach = 11
    var fanScale: CGFloat = 0
    let holdingHammer = t < 1.44 || t >= 4.3
    if t < 1.44 {                                  // two hammer strikes
        let u = wrap(t, 0.72), ang = swingAngle(u)
        p.rArm.rot = CGFloat(ang)
        p.bodyRot = CGFloat((ang - 30) / 65 * 2.5); p.bodyDX = CGFloat((ang - 30) / 65 * 1.5)
        if u >= 0.58 { p.bodySY = 1 - 0.05 * CGFloat(1 - (u - 0.58) / 0.14) }
        p.eyeDX = 3
    } else if t < 4.3 {                            // hammer down, fan up, fan fan fan
        let up = inOut2(sg(t, 1.44, 1.7)), down = inOut2(sg(t, 4.0, 4.3))
        let flap = sin((t - 1.7) * 2 * .pi * 3.2) * sg(t, 1.6, 1.75) * (1 - sg(t, 3.95, 4.05))
        let fanRot = -22 + 16 * flap
        p.rArm.rot = CGFloat(mix(mix(95, fanRot, up), 95, down))
        p.bodyRot = CGFloat(2.5 * (1 - up) + 2.5 * down - 1.0 * up * (1 - down))
        p.eyeDX = CGFloat(3 * up * (1 - down)); p.eyeDY = -1
        fanScale = CGFloat(out2(sg(t, 1.55, 1.72)) * (1 - in3(sg(t, 4.0, 4.15))))
    } else {
        p.rArm.rot = 95; p.bodyRot = 2.5; p.eyeDX = 3
    }
    for i in 0..<4 { p.legRot[i] = p.bodyRot * 0.8 }
    let eyeShift = p.eyeDX
    if !holdingHammer { drawHammerOnGround(c) }
    Renderer.drawMascot(c, p,
        prop: { c in if holdingHammer { drawHammer(c) } else if fanScale > 0 { drawFan(c, scale: fanScale) } },
        bodyProp: { c in                            // flushed cheeks
            c.setFillColor(col(0xE86FA8, 0.6))
            c.fill(CGRect(x: 18 + eyeShift, y: 25, width: 13, height: 4))
            c.fill(CGRect(x: 74 + eyeShift, y: 25, width: 13, height: 4))
        })
    // Sweat flies off both sides of the head (and extra on each hammer strike).
    var spawns: [(Double, Bool, Int)] = []
    var s = -1.0; var k = 0
    while s < hotLength { spawns.append((s, k % 2 == 0, k)); s += 0.28; k += 1 }
    for impact in [0.58, 1.30] { for j in 0..<3 { spawns.append((impact, j % 2 == 0, 100 + j + Int(impact * 10))) } }
    for (start, left, seed) in spawns {
        let a = wrap(t - start, hotLength)
        guard a < 0.6 else { continue }
        var r = Rng(seed)
        let vx = (18 + 14 * r.next()) * (left ? -1 : 1), vy = -(24 + 14 * r.next())
        let x = (left ? 10.0 : 95.0) + vx * a, y = 6 + vy * a + 150 * a * a
        drawDrop(c, x: CGFloat(x), y: CGFloat(y))
    }
    return MockFrame(title: "Phew, it's hot", subtitle: "Your Mac is running warm · Running a command · 4m 12s")
}

// MARK: 3. Compaction: squashes a stack of papers

let paperLength = 4.8
let sheetCount = 9
let impacts = [1.0, 1.8, 2.6]
let squashLevels: [Double] = [0, 0.42, 0.76, 1.0]
func stackHeight(_ lv: Double) -> Double { Double(sheetCount) * (mix(3.2, 1.7, lv) + mix(2.2, 0, lv)) }
func hitAngle(_ lv: Double) -> Double {           // arm angle where the hand meets the top of the stack
    let top = Double(ground) - stackHeight(lv)
    return asin(max(-1, min(1, (top - 11 - 33) / 41))) * 180 / .pi
}

func paperScene(_ c: CGContext, _ T: Double) -> MockFrame {
    let t = wrap(T, paperLength)
    var level = 0.0, lastImpact: Double?
    for (i, ti) in impacts.enumerated() where t >= ti {
        level = mix(squashLevels[i], squashLevels[i + 1], out2(sg(t, ti, ti + 0.08))); lastImpact = ti
    }
    var squish = 1.0
    if let li = lastImpact, t - li < 0.25 { let a = (t - li) / 0.25; squish = 1 - 0.12 * sin(a * .pi) * (1 - a) }
    let fade = CGFloat(1 - sg(t, 4.35, 4.7))

    // The stack: messy sheets that get flatter and tidier with each smack.
    let th = mix(3.2, 1.7, level) * squish, gap = mix(2.2, 0, level) * squish
    var rng = Rng(7)
    for i in 0..<sheetCount {
        let jx = (rng.next() * 2 - 1) * 5 * (1 - level), jr = (rng.next() * 2 - 1) * 7 * (1 - level)
        let d = 0.07 * Double(i), fall = 1 - out2(sg(t, d, d + 0.3))
        let yb = Double(ground) - Double(i) * (th + gap) - 110 * fall
        let r = CGRect(x: 115 + jx, y: yb - th, width: 38, height: th)
        c.saveGState()
        c.translateBy(x: r.midX, y: r.midY); c.rotate(by: CGFloat(jr) * .pi / 180); c.translateBy(x: -r.midX, y: -r.midY)
        c.setFillColor(col(0xF4F1EA, fade)); c.fill(r)
        c.setFillColor(col(0xB9B2A6, fade)); c.fill(CGRect(x: r.minX, y: r.maxY - 0.7, width: r.width, height: 0.7))
        if th > 2.2 { c.setFillColor(col(0x9C958A, fade)); c.fill(CGRect(x: r.minX + 5, y: r.midY - 0.5, width: 22, height: 0.9)) }
        c.restoreGState()
    }

    // The mascot reaches out with a long arm and smacks the top of the stack, three times.
    var p = Pose()
    let rest = -28.0, wind = -72.0
    var rot = 0.0
    if t < 0.4 { rot = 0 } else if t < 0.6 { rot = mix(0, rest, inOut2(sg(t, 0.4, 0.6))) } else { rot = rest }
    for (i, ti) in impacts.enumerated() {
        let a = t - (ti - 0.4)
        guard a >= 0 && a < 0.8 else { continue }
        let hit = hitAngle(squashLevels[i]), after = hitAngle(squashLevels[i + 1])
        if a < 0.3 { rot = mix(rest, wind, out2(a / 0.3)) }
        else if a < 0.4 { rot = mix(wind, hit, in3((a - 0.3) / 0.1)) }
        else if a < 0.48 { rot = mix(hit, after, out2((a - 0.4) / 0.08)) }
        else if a < 0.58 { rot = after }
        else { rot = mix(after, rest, inOut2((a - 0.58) / 0.22)) }
    }
    if t >= 3.0 { rot = mix(rest, 0, inOut2(sg(t, 3.0, 3.3))) }
    p.rArm.rot = CGFloat(rot)
    p.rArmReach = CGFloat(30 * sg(t, 0.4, 0.6) * (1 - sg(t, 3.0, 3.3)))
    p.bodyRot = CGFloat(max(-3, min(3, rot / 14)))
    for i in 0..<4 { p.legRot[i] = p.bodyRot * 0.8 }
    p.eyeDX = 3
    if t >= 0.6 && t < 3.0 { p.eyes = .focused }
    if t >= 3.0 && t < 4.4 { p.eyes = .happy }
    Renderer.drawMascot(c, p, prop: { c in   // keep the long arm joined to the body however far it swings
        c.setFillColor(P.clay); c.fill(CGRect(x: 85, y: 22, width: 22 + p.rArmReach, height: 22))
    })

    // Paper dust puffs out on each smack.
    let top = Double(ground) - stackHeight(level) * squish
    for (i, ti) in impacts.enumerated() {
        let a = t - ti
        guard a >= 0 && a < 0.4 else { continue }
        var r = Rng(40 + i)
        for j in 0..<6 {
            let left = j % 2 == 0
            let vx = (22 + 30 * r.next()) * (left ? -1 : 1), vy = -(25 + 35 * r.next())
            let x = (left ? 115.0 : 153.0) + vx * a, y = top + vy * a + 220 * a * a
            c.setFillColor(col(0xF4F1EA, CGFloat(1 - a / 0.4)))
            c.fill(CGRect(x: x, y: y, width: 2.5, height: 2.5))
        }
    }
    // Neat at last: a band wraps the stack, and it sparkles.
    if t >= 2.75 {
        let w = 44 * CGFloat(out2(sg(t, 2.75, 2.9)))
        let h = CGFloat(stackHeight(level) * squish)
        c.setFillColor(col(0xF2C14E, fade)); c.fill(CGRect(x: 134 - w / 2, y: ground - h / 2 - 2.5, width: w, height: 5))
    }
    if t >= 2.85 && t < 3.9 {
        for (i, (sx, sy)) in [(110.0, 58.0), (160.0, 62.0), (136.0, 50.0)].enumerated() {
            let ph = sg(t, 2.85 + 0.15 * Double(i), 3.45 + 0.15 * Double(i))
            let s = CGFloat(sin(ph * .pi)) * 2.2
            guard s > 0.2 else { continue }
            c.setFillColor(P.gold)
            c.fill(CGRect(x: sx - Double(s) / 2, y: sy - Double(s) * 2, width: Double(s), height: Double(s) * 4))
            c.fill(CGRect(x: sx - Double(s) * 2, y: sy - Double(s) / 2, width: Double(s) * 4, height: Double(s)))
        }
    }
    return t < 2.6 ? MockFrame(title: "Compacting...", subtitle: "The conversation hit 167k tokens")
                   : MockFrame(title: "Compacted!", subtitle: "167k → 29k tokens")
}

// MARK: Rendering

func makeContext(_ w: Int, _ h: Int) -> CGContext {
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.translateBy(x: 0, y: CGFloat(h)); c.scaleBy(x: 1, y: -1)   // flipped, like the Touch Bar view
    return c
}
/// Big close-up of the stage (x -16...204, y -36...89 in mascot units).
func stageFrame(_ scene: MockScene, _ t: Double) -> CGImage {
    let W = 528, H = 300, S: CGFloat = 2.4
    let c = makeContext(W, H)
    c.setFillColor(.black); c.fill(CGRect(x: 0, y: 0, width: W, height: H))
    c.clip(to: CGRect(x: 0, y: 0, width: W, height: H))
    c.translateBy(x: 16 * S, y: 36 * S); c.scaleBy(x: S, y: S)
    _ = scene(c, t)
    return c.makeImage()!
}
/// Actual size on the Touch Bar: the 660 x 30 pt bar at 2x, laid out like Renderer.draw.
func barFrame(_ scene: MockScene, _ t: Double) -> CGImage {
    let c = makeContext(1320, 60)
    c.scaleBy(x: 2, y: 2)
    c.setFillColor(.black); c.fill(CGRect(x: 0, y: 0, width: 660, height: 30))
    let s: CGFloat = 30.0 / 125, x0 = 8 + 22 * s
    c.saveGState()
    c.clip(to: CGRect(x: 0, y: 0, width: 660, height: 30))
    c.translateBy(x: x0, y: 36 * s); c.scaleBy(x: s, y: s)
    let f = scene(c, t)
    c.restoreGState()
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: true)
    let title = NSAttributedString(string: f.title, attributes: [.font: NSFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: NSColor.white])
    let sub = NSAttributedString(string: f.subtitle, attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor(white: 1, alpha: 0.6)])
    let tx = 8 + 228 * s + 10, th = title.size().height, ty = 15 - th / 2
    title.draw(at: NSPoint(x: tx, y: ty))
    sub.draw(at: NSPoint(x: tx + title.size().width + 10, y: ty + (th - sub.size().height) / 2 + 0.5))
    NSGraphicsContext.restoreGraphicsState()
    return c.makeImage()!
}
func writeGIF(_ path: String, _ frames: [CGImage], delay: Double) {
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, "com.compuserve.gif" as CFString, frames.count, nil)!
    CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
    let props = [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: delay, kCGImagePropertyGIFUnclampedDelayTime: delay]] as CFDictionary
    for f in frames { CGImageDestinationAddImage(dest, f, props) }
    CGImageDestinationFinalize(dest)
}
func writePNG(_ path: String, _ img: CGImage) {
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, img, nil); CGImageDestinationFinalize(dest)
}

let outDir = CommandLine.arguments[1]
let fps = 20.0
let scenes: [(String, MockScene, Double, [(Double, String)])] = [
    ("sleep", sleepScene, sleepLength, [(0.7, "getting drowsy"), (1.4, "curling up"), (4.0, "asleep, zzz"), (6.4, "you're back!"), (7.4, "waves: done while away")]),
    ("hot", hotScene, hotLength, [(0.3, "hammering, sweating"), (1.65, "puts the hammer down"), (2.6, "fans itself"), (3.4, "still fanning")]),
    ("compact", paperScene, paperLength, [(0.35, "papers land"), (0.9, "winds up"), (1.0, "smack!"), (2.62, "third smack"), (3.3, "neat, banded, sparkly")]),
]
for (name, scene, length, keys) in scenes {
    let n = Int(length * fps)
    writeGIF("\(outDir)/\(name)-closeup.gif", (0..<n).map { stageFrame(scene, Double($0) / fps) }, delay: 1 / fps)
    writeGIF("\(outDir)/\(name)-touchbar.gif", (0..<n).map { barFrame(scene, Double($0) / fps) }, delay: 1 / fps)
    // Storyboard: key frames side by side with captions.
    let cw = 528, chh = 300, cap = 30, W = cw * keys.count, H = chh + cap
    let sb = makeContext(W, H)
    sb.setFillColor(CGColor(gray: 0.12, alpha: 1)); sb.fill(CGRect(x: 0, y: 0, width: W, height: H))
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: sb, flipped: true)
    for (i, (kt, label)) in keys.enumerated() {
        let img = stageFrame(scene, kt)
        sb.saveGState()
        sb.translateBy(x: CGFloat(i * cw), y: CGFloat(cap + chh)); sb.scaleBy(x: 1, y: -1)   // CGImage draws unflipped
        sb.draw(img, in: CGRect(x: 2, y: 0, width: cw - 4, height: chh))
        sb.restoreGState()
        NSAttributedString(string: label, attributes: [.font: NSFont.systemFont(ofSize: 17, weight: .medium), .foregroundColor: NSColor.white])
            .draw(at: NSPoint(x: CGFloat(i * cw + 10), y: 5))
    }
    NSGraphicsContext.restoreGraphicsState()
    writePNG("\(outDir)/\(name)-storyboard.png", sb.makeImage()!)
}
print("done")
