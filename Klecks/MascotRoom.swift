import SwiftUI

/// Klecks' Zimmer. Möbel erscheinen, sobald sie freigeschaltet oder gekauft sind.
struct MascotRoom: View {
    let items: Set<String>
    let night: Bool

    var body: some View {
        Canvas { ctx, sz in
            ctx.scaleBy(x: sz.width / 400, y: sz.height / 360)
            RoomPainter.draw(&ctx, items: items, night: night)
        }
        .accessibilityHidden(true)
    }
}

enum RoomPainter {
    static func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, r: CGFloat = 0) -> Path {
        r > 0 ? Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r) : Path(CGRect(x: x, y: y, width: w, height: h))
    }

    static func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h))
    }

    static func draw(_ ctx: inout GraphicsContext, items: Set<String>, night: Bool) {
        // Wand
        let wall = night ? [Color(hex: 0x2E3466), Color(hex: 0x232850)] : [Color(hex: 0xFFF3DC), Color(hex: 0xFFE4BD)]
        ctx.fill(rect(0, 0, 400, 252), with: .linearGradient(Gradient(colors: wall), startPoint: .zero, endPoint: CGPoint(x: 0, y: 252)))
        // Tapetenpunkte
        let dot = night ? Color.white.opacity(0.05) : Color(hex: 0xF5CF98).opacity(0.5)
        for row in 0..<6 {
            for col in 0..<11 {
                let x = CGFloat(col) * 38 + (row % 2 == 0 ? 10 : 29)
                ctx.fill(oval(x, CGFloat(row) * 40 + 16, 6, 6), with: .color(dot))
            }
        }
        // Boden
        ctx.fill(rect(0, 250, 400, 110), with: .color(night ? Color(hex: 0x5E4C66) : Color(hex: 0xE8B57A)))
        for i in 0..<4 {
            ctx.fill(rect(0, 272 + CGFloat(i) * 24, 400, 2), with: .color(.black.opacity(0.06)))
        }
        ctx.fill(rect(0, 246, 400, 8), with: .color(night ? Color(hex: 0x473A50) : Color(hex: 0xC98E52)))

        drawWindow(&ctx, night: night)
        if items.contains("wimpel") { drawBunting(&ctx) }
        if items.contains("karte") { drawMap(&ctx) }
        if items.contains("regal") { drawShelf(&ctx) }
        if items.contains("globus") { drawGlobe(&ctx, onShelf: items.contains("regal")) }
        if items.contains("pokal") { drawTrophy(&ctx) }
        if items.contains("teleskop") { drawTelescope(&ctx) }
        if items.contains("teppich") { drawRug(&ctx) }
        if items.contains("pflanze") { drawPlant(&ctx) }

        if night {
            ctx.fill(rect(0, 0, 400, 360), with: .color(Color(hex: 0x0B0E2A).opacity(0.28)))
        }
    }

    static func drawWindow(_ ctx: inout GraphicsContext, night: Bool) {
        ctx.fill(rect(244, 34, 122, 106, r: 10), with: .color(.white))
        let sky = night ? [Color(hex: 0x141A4A), Color(hex: 0x2B3375)] : [Color(hex: 0x7CCBFF), Color(hex: 0xC9ECFF)]
        ctx.fill(rect(252, 42, 106, 90, r: 6), with: .linearGradient(Gradient(colors: sky), startPoint: CGPoint(x: 0, y: 42), endPoint: CGPoint(x: 0, y: 132)))
        if night {
            ctx.fill(oval(320, 52, 24, 24), with: .color(Color(hex: 0xFFF3B0)))
            ctx.fill(oval(328, 48, 22, 22), with: .color(Color(hex: 0x141A4A)))
            for p in [CGPoint(x: 270, y: 60), CGPoint(x: 292, y: 96), CGPoint(x: 340, y: 110), CGPoint(x: 268, y: 118)] {
                ctx.fill(MascotPainter.star(center: p, radius: 3), with: .color(.white))
            }
        } else {
            ctx.fill(oval(318, 54, 26, 26), with: .color(Color(hex: 0xFFD54A)))
            ctx.fill(oval(262, 92, 40, 18), with: .color(.white))
            ctx.fill(oval(278, 84, 30, 22), with: .color(.white))
        }
        ctx.fill(rect(303, 42, 4, 90), with: .color(.white))
        ctx.fill(rect(252, 85, 106, 4), with: .color(.white))
        ctx.fill(rect(236, 138, 138, 8, r: 3), with: .color(Color(hex: 0xC98E52)))
    }

    static func drawBunting(_ ctx: inout GraphicsContext) {
        var string = Path()
        string.move(to: CGPoint(x: 0, y: 14))
        string.addQuadCurve(to: CGPoint(x: 230, y: 14), control: CGPoint(x: 115, y: 40))
        ctx.stroke(string, with: .color(Color(hex: 0x8C6A4A)), lineWidth: 2)
        let colors = [Theme.red, Theme.gold, Theme.green, Theme.blue, Theme.purple, Theme.pink]
        for i in 0..<7 {
            let x = CGFloat(i) * 32 + 14
            let t = x / 230
            let y = 14 + 2 * t * (1 - t) * 26
            var flag = Path()
            flag.addLines([CGPoint(x: x - 11, y: y), CGPoint(x: x + 11, y: y), CGPoint(x: x, y: y + 22)])
            flag.closeSubpath()
            ctx.fill(flag, with: .color(colors[i % colors.count]))
        }
    }

    static func drawMap(_ ctx: inout GraphicsContext) {
        ctx.fill(rect(116, 46, 112, 76, r: 4), with: .color(Color(hex: 0x8C5A32)))
        ctx.fill(rect(122, 52, 100, 64), with: .color(Color(hex: 0x9ED8F2)))
        let land = Color(hex: 0x7CC36A)
        ctx.fill(oval(128, 58, 30, 22), with: .color(land))
        ctx.fill(oval(140, 78, 16, 30), with: .color(land))
        ctx.fill(oval(166, 58, 22, 18), with: .color(land))
        ctx.fill(oval(172, 74, 18, 26), with: .color(land))
        ctx.fill(oval(186, 56, 30, 26), with: .color(land))
        ctx.fill(oval(200, 92, 16, 12), with: .color(land))
        ctx.fill(oval(181, 64, 5, 5), with: .color(Theme.red))
    }

    static func drawShelf(_ ctx: inout GraphicsContext) {
        let wood = Color(hex: 0xA86B3C)
        ctx.fill(rect(14, 108, 82, 144, r: 4), with: .color(wood))
        ctx.fill(rect(20, 114, 70, 132), with: .color(Color(hex: 0x7A4A27)))
        let colors = [Theme.red, Theme.blue, Theme.gold, Theme.green, Theme.purple, Theme.orange, Theme.pink]
        for (row, top) in [CGFloat(114), 158, 202].enumerated() {
            var x: CGFloat = 22
            var i = row * 3
            while x < 84 {
                let w: CGFloat = [9, 11, 8, 12][i % 4]
                let h: CGFloat = [36, 30, 38, 33][(i + row) % 4]
                ctx.fill(rect(x, top + 42 - h, w, h, r: 2), with: .color(colors[i % colors.count]))
                x += w + 2
                i += 1
            }
            ctx.fill(rect(16, top + 42, 78, 4), with: .color(wood))
        }
    }

    static func drawGlobe(_ ctx: inout GraphicsContext, onShelf: Bool) {
        let cx: CGFloat = onShelf ? 55 : 60
        let base: CGFloat = onShelf ? 108 : 250
        ctx.fill(oval(cx - 16, base - 7, 32, 8), with: .color(Color(hex: 0x7A4A27)))
        ctx.fill(rect(cx - 2, base - 16, 4, 12), with: .color(Color(hex: 0x7A4A27)))
        let center = CGPoint(x: cx, y: base - 38)
        let globe = Path(ellipseIn: CGRect(x: center.x - 21, y: center.y - 21, width: 42, height: 42))
        ctx.fill(globe, with: .color(Color(hex: 0x4DA6E8)))
        var g = ctx
        g.clip(to: globe)
        g.fill(oval(center.x - 18, center.y - 14, 18, 14), with: .color(Color(hex: 0x7CC36A)))
        g.fill(oval(center.x + 2, center.y - 6, 16, 22), with: .color(Color(hex: 0x7CC36A)))
        g.fill(oval(center.x - 10, center.y + 6, 10, 9), with: .color(Color(hex: 0x7CC36A)))
        var arc = Path()
        arc.addArc(center: center, radius: 26, startAngle: .degrees(110), endAngle: .degrees(-110), clockwise: false)
        ctx.stroke(arc, with: .color(Color(hex: 0xC98E52)), lineWidth: 3)
    }

    static func drawTrophy(_ ctx: inout GraphicsContext) {
        let gold = Color(hex: 0xF5B72E)
        ctx.fill(rect(140, 168, 64, 6, r: 2), with: .color(Color(hex: 0xC98E52)))
        ctx.fill(rect(160, 158, 24, 10, r: 2), with: .color(Color(hex: 0x8C5A32)))
        ctx.fill(rect(168, 146, 8, 12), with: .color(gold))
        var cup = Path()
        cup.move(to: CGPoint(x: 156, y: 122))
        cup.addLine(to: CGPoint(x: 188, y: 122))
        cup.addQuadCurve(to: CGPoint(x: 172, y: 148), control: CGPoint(x: 188, y: 146))
        cup.addQuadCurve(to: CGPoint(x: 156, y: 122), control: CGPoint(x: 156, y: 146))
        cup.closeSubpath()
        ctx.fill(cup, with: .color(gold))
        ctx.stroke(Path(ellipseIn: CGRect(x: 146, y: 126, width: 14, height: 14)), with: .color(gold), lineWidth: 3)
        ctx.stroke(Path(ellipseIn: CGRect(x: 184, y: 126, width: 14, height: 14)), with: .color(gold), lineWidth: 3)
        ctx.fill(MascotPainter.star(center: CGPoint(x: 172, y: 132), radius: 5), with: .color(.white.opacity(0.85)))
    }

    static func drawTelescope(_ ctx: inout GraphicsContext) {
        let legs = Color(hex: 0x6B5A4A)
        for end in [CGPoint(x: 322, y: 268), CGPoint(x: 360, y: 268), CGPoint(x: 342, y: 272)] {
            ctx.stroke(MascotPainter.line([CGPoint(x: 342, y: 206), end]), with: .color(legs), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
        var t = ctx
        t.translateBy(x: 342, y: 200)
        t.rotate(by: .degrees(-32))
        t.fill(rect(-34, -9, 74, 18, r: 5), with: .color(Color(hex: 0x3C4A6B)))
        t.fill(rect(36, -11, 10, 22, r: 3), with: .color(Color(hex: 0xF5B72E)))
        t.fill(rect(-42, -6, 10, 12, r: 2), with: .color(Color(hex: 0x2A3550)))
    }

    static func drawRug(_ ctx: inout GraphicsContext) {
        ctx.fill(oval(84, 298, 232, 50), with: .color(Color(hex: 0xE86A6A)))
        ctx.stroke(oval(98, 304, 204, 38), with: .color(Color(hex: 0xFFD3A0)), lineWidth: 3)
    }

    static func drawPlant(_ ctx: inout GraphicsContext) {
        let leaf = Color(hex: 0x4FAE5B)
        for (i, a) in [-0.9, -0.4, 0.1, 0.6, 1.0].enumerated() {
            var l = ctx
            l.translateBy(x: 372, y: 296)
            l.rotate(by: .radians(a))
            l.fill(oval(-8, -48, 16, 44), with: .color(i % 2 == 0 ? leaf : leaf.darker(0.1)))
        }
        var pot = Path()
        pot.addLines([CGPoint(x: 352, y: 292), CGPoint(x: 392, y: 292), CGPoint(x: 386, y: 330), CGPoint(x: 358, y: 330)])
        pot.closeSubpath()
        ctx.fill(pot, with: .color(Color(hex: 0xD7703F)))
        ctx.fill(rect(348, 288, 48, 9, r: 3), with: .color(Color(hex: 0xC05E31)))
    }
}
