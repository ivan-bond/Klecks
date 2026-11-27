import SwiftUI

/// Was Klecks gerade trägt. Werte sind Item-IDs aus dem Katalog.
struct MascotLook: Equatable {
    var skin: String? = nil
    var head: String? = nil
    var face: String? = nil
    var neck: String? = nil
    var back: String? = nil
    var aura: String? = nil
    /// 0 = sauber, 1 = voller Tintenflecken
    var dirt: Double = 0

    /// Nur ein einzelnes Teil – für Vorschaubilder im Shop.
    static func only(_ item: Item) -> MascotLook {
        var look = MascotLook()
        switch item.slot {
        case .head: look.head = item.id
        case .face: look.face = item.id
        case .neck: look.neck = item.id
        case .back: look.back = item.id
        case .aura: look.aura = item.id
        case .skin: look.skin = item.id
        case .room: break
        }
        return look
    }
}

enum MascotMood: Equatable { case happy, ok, sad, sleeping, eating, cheering }

enum Skin {
    /// (hell, Grundton)
    static func colors(_ id: String?) -> (Color, Color) {
        switch id ?? "" {
        case "mint": return (Color(hex: 0x8DF2C6), Color(hex: 0x27C487))
        case "koralle": return (Color(hex: 0xFFB2A3), Color(hex: 0xFF6E5A))
        case "lavendel": return (Color(hex: 0xD9C6FF), Color(hex: 0x9D78F5))
        case "kirsche": return (Color(hex: 0xFF9FBE), Color(hex: 0xE8457A))
        case "nacht": return (Color(hex: 0x7684DD), Color(hex: 0x323B86))
        case "gold": return (Color(hex: 0xFFEC95), Color(hex: 0xF0B21F))
        default: return (Color(hex: 0x86BCFF), Color(hex: 0x3D7EF0))
        }
    }
}

/// Klecks, das Maskottchen – ein freundlicher Tintenklecks, komplett in Code gezeichnet.
struct MascotFigure: View {
    var look = MascotLook()
    var mood: MascotMood = .happy
    var size: CGFloat = 160
    var growth: CGFloat = 1
    var animated = true
    /// Blickrichtung der Pupillen, jeweils −1…1 (z. B. dem Finger folgen).
    var gaze: CGSize = .zero

    @State private var blink = false
    @State private var breathe = false
    @State private var chewOpen = false

    var body: some View {
        ZStack {
            if look.aura != nil {
                AuraView(animated: animated)
            }
            Canvas { ctx, sz in
                ctx.scaleBy(x: sz.width / 200, y: sz.height / 200)
                MascotPainter.draw(&ctx, look: look, mood: mood, blink: blink, chewOpen: chewOpen, gaze: gaze)
            }
            .scaleEffect(x: breathe ? 1.025 : 1, y: breathe ? 0.975 : 1, anchor: .bottom)
        }
        .frame(width: size, height: size)
        .scaleEffect(growth, anchor: .bottom)
        .accessibilityElement()
        .accessibilityLabel("Maskottchen Klecks")
        .onAppear {
            guard animated else { return }
            withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) { breathe = true }
        }
        .task(id: animated) {
            guard animated else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64.random(in: 2_400_000_000...5_200_000_000))
                blink = true
                try? await Task.sleep(nanoseconds: 130_000_000)
                blink = false
            }
        }
        .task(id: mood) {
            guard mood == .eating else {
                chewOpen = false
                return
            }
            while !Task.isCancelled {
                chewOpen.toggle()
                try? await Task.sleep(nanoseconds: 150_000_000)
            }
        }
    }
}

struct AuraView: View {
    var animated = true
    @State private var spin = false

    var body: some View {
        Canvas { ctx, sz in
            ctx.scaleBy(x: sz.width / 200, y: sz.height / 200)
            ctx.fill(Path(ellipseIn: CGRect(x: 8, y: 8, width: 184, height: 184)),
                     with: .radialGradient(Gradient(colors: [Color(hex: 0xFFE680).opacity(0.6), Color(hex: 0xB28CFF).opacity(0)]),
                                           center: CGPoint(x: 100, y: 100), startRadius: 20, endRadius: 96))
            for i in 0..<10 {
                let a = Double(i) / 10 * Double.pi * 2
                let c = CGPoint(x: 100 + cos(a) * 88, y: 100 + sin(a) * 88)
                let r: CGFloat = i % 2 == 0 ? 8 : 5
                ctx.fill(MascotPainter.star(center: c, radius: r),
                         with: .color(i % 2 == 0 ? Color(hex: 0xFFD54A) : Color(hex: 0xC6A8FF)))
            }
        }
        .rotationEffect(.degrees(spin ? 360 : 0))
        .onAppear {
            guard animated else { return }
            withAnimation(.linear(duration: 16).repeatForever(autoreverses: false)) { spin = true }
        }
    }
}

// MARK: - Zeichnen (Koordinaten in einem 200 × 200-Raster)

enum MascotPainter {
    static let ink = Color(hex: 0x1F2440)

    static func blob(_ r: CGRect) -> Path {
        let x = r.minX, y = r.minY, w = r.width, h = r.height
        var p = Path()
        p.move(to: CGPoint(x: x + w * 0.5, y: y))
        p.addCurve(to: CGPoint(x: x + w, y: y + h * 0.76),
                   control1: CGPoint(x: x + w * 0.86, y: y),
                   control2: CGPoint(x: x + w, y: y + h * 0.4))
        p.addCurve(to: CGPoint(x: x + w * 0.5, y: y + h),
                   control1: CGPoint(x: x + w, y: y + h * 0.96),
                   control2: CGPoint(x: x + w * 0.78, y: y + h))
        p.addCurve(to: CGPoint(x: x, y: y + h * 0.76),
                   control1: CGPoint(x: x + w * 0.22, y: y + h),
                   control2: CGPoint(x: x, y: y + h * 0.96))
        p.addCurve(to: CGPoint(x: x + w * 0.5, y: y),
                   control1: CGPoint(x: x, y: y + h * 0.4),
                   control2: CGPoint(x: x + w * 0.14, y: y))
        p.closeSubpath()
        return p
    }

    static func star(center c: CGPoint, radius r: CGFloat) -> Path {
        var p = Path()
        for i in 0..<10 {
            let a = -Double.pi / 2 + Double(i) * Double.pi / 5
            let rr = i % 2 == 0 ? r : r * 0.45
            let pt = CGPoint(x: c.x + CGFloat(cos(a)) * rr, y: c.y + CGFloat(sin(a)) * rr)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }

    static func line(_ points: [CGPoint]) -> Path {
        var p = Path()
        p.addLines(points)
        return p
    }

    static func draw(_ ctx: inout GraphicsContext, look: MascotLook, mood: MascotMood, blink: Bool, chewOpen: Bool, gaze: CGSize = .zero) {
        let (light, base) = Skin.colors(look.skin)
        let dark = base.darker(0.22)

        // Schatten am Boden
        ctx.fill(Path(ellipseIn: CGRect(x: 46, y: 183, width: 108, height: 13)), with: .color(.black.opacity(0.13)))

        if look.back == "umhang" { drawCape(&ctx) }

        // Körper
        let bodyPath = blob(CGRect(x: 32, y: 64, width: 136, height: 126))
        ctx.fill(bodyPath, with: .linearGradient(Gradient(colors: [light, base]),
                                                 startPoint: CGPoint(x: 72, y: 64),
                                                 endPoint: CGPoint(x: 118, y: 190)))
        var inner = ctx
        inner.clip(to: bodyPath)
        inner.fill(Path(ellipseIn: CGRect(x: 6, y: 158, width: 188, height: 74)), with: .color(dark.opacity(0.35)))
        inner.fill(Path(ellipseIn: CGRect(x: 62, y: 138, width: 76, height: 46)), with: .color(.white.opacity(0.18)))
        if look.skin == "nacht" {
            let dots: [CGPoint] = [CGPoint(x: 58, y: 96), CGPoint(x: 140, y: 88), CGPoint(x: 150, y: 150), CGPoint(x: 52, y: 160), CGPoint(x: 104, y: 78), CGPoint(x: 120, y: 172)]
            for (i, d) in dots.enumerated() {
                inner.fill(star(center: d, radius: i % 2 == 0 ? 4 : 2.6), with: .color(.white.opacity(0.85)))
            }
        }
        if look.skin == "gold" {
            for d in [CGPoint(x: 142, y: 96), CGPoint(x: 56, y: 150), CGPoint(x: 150, y: 160)] {
                inner.fill(star(center: d, radius: 5), with: .color(.white.opacity(0.9)))
            }
        }
        // Tintenflecken, wenn Klecks schmutzig ist
        if look.dirt > 0.01 {
            let smudge = Color(hex: 0x2A2440).opacity(0.18 + 0.4 * look.dirt)
            let spots: [CGRect] = [CGRect(x: 48, y: 150, width: 22, height: 14), CGRect(x: 132, y: 142, width: 16, height: 12),
                                   CGRect(x: 92, y: 168, width: 26, height: 12), CGRect(x: 140, y: 100, width: 12, height: 9),
                                   CGRect(x: 56, y: 104, width: 10, height: 8)]
            let count = Int((look.dirt * Double(spots.count)).rounded(.up))
            for r in spots.prefix(count) {
                inner.fill(Path(ellipseIn: r), with: .color(smudge))
                inner.fill(Path(ellipseIn: CGRect(x: r.maxX - 3, y: r.minY - 4, width: 5, height: 5)), with: .color(smudge))
            }
        }
        // Glanzlicht
        ctx.fill(Path(ellipseIn: CGRect(x: 60, y: 79, width: 26, height: 14)), with: .color(.white.opacity(0.42)))

        drawFace(&ctx, mood: mood, blink: blink, chewOpen: chewOpen, gaze: gaze)

        if let neck = look.neck { drawNeck(&ctx, neck) }
        if let face = look.face, mood != .sleeping { drawFaceAccessory(&ctx, face) }
        if let head = look.head { drawHead(&ctx, head) }
    }

    // MARK: Gesicht

    static func drawFace(_ ctx: inout GraphicsContext, mood: MascotMood, blink: Bool, chewOpen: Bool, gaze: CGSize = .zero) {
        let stroke = StrokeStyle(lineWidth: 4.5, lineCap: .round, lineJoin: .round)
        for e in [CGPoint(x: 78, y: 112), CGPoint(x: 122, y: 112)] {
            switch mood {
            case .sleeping:
                var p = Path()
                p.move(to: CGPoint(x: e.x - 11, y: e.y + 1))
                p.addQuadCurve(to: CGPoint(x: e.x + 11, y: e.y + 1), control: CGPoint(x: e.x, y: e.y + 10))
                ctx.stroke(p, with: .color(ink), style: stroke)
            case .cheering:
                var p = Path()
                p.move(to: CGPoint(x: e.x - 11, y: e.y + 5))
                p.addQuadCurve(to: CGPoint(x: e.x + 11, y: e.y + 5), control: CGPoint(x: e.x, y: e.y - 11))
                ctx.stroke(p, with: .color(ink), style: stroke)
            default:
                if blink {
                    ctx.stroke(line([CGPoint(x: e.x - 11, y: e.y + 2), CGPoint(x: e.x + 11, y: e.y + 2)]), with: .color(ink), style: stroke)
                } else {
                    ctx.fill(Path(ellipseIn: CGRect(x: e.x - 15, y: e.y - 17, width: 30, height: 34)), with: .color(.white))
                    let drop: CGFloat = mood == .sad ? 6 : 3
                    let gx = max(-1, min(1, gaze.width)) * 5
                    let gy = max(-1, min(1, gaze.height)) * 5
                    ctx.fill(Path(ellipseIn: CGRect(x: e.x - 6 + gx, y: e.y - 6 + drop + gy, width: 14, height: 15)), with: .color(ink))
                    ctx.fill(Path(ellipseIn: CGRect(x: e.x + 1.5 + gx, y: e.y - 4 + drop + gy, width: 5, height: 5)), with: .color(.white))
                }
            }
        }
        if mood == .sad {
            ctx.stroke(line([CGPoint(x: 64, y: 92), CGPoint(x: 88, y: 98)]), with: .color(ink), style: stroke)
            ctx.stroke(line([CGPoint(x: 136, y: 92), CGPoint(x: 112, y: 98)]), with: .color(ink), style: stroke)
        }

        // Bäckchen
        let cheek = Color(hex: 0xFF7FA8).opacity(0.45)
        ctx.fill(Path(ellipseIn: CGRect(x: 52, y: 128, width: 20, height: 11)), with: .color(cheek))
        ctx.fill(Path(ellipseIn: CGRect(x: 128, y: 128, width: 20, height: 11)), with: .color(cheek))

        // Mund
        let mouthInk = Color(hex: 0x5A2236)
        switch mood {
        case .happy, .cheering:
            let wide: CGFloat = mood == .cheering ? 18 : 14
            let depth: CGFloat = mood == .cheering ? 166 : 158
            var p = Path()
            p.move(to: CGPoint(x: 100 - wide, y: 137))
            p.addQuadCurve(to: CGPoint(x: 100 + wide, y: 137), control: CGPoint(x: 100, y: depth))
            p.addQuadCurve(to: CGPoint(x: 100 - wide, y: 137), control: CGPoint(x: 100, y: 142))
            p.closeSubpath()
            ctx.fill(p, with: .color(mouthInk))
            var m = ctx
            m.clip(to: p)
            m.fill(Path(ellipseIn: CGRect(x: 92, y: 145, width: 16, height: 12)), with: .color(Color(hex: 0xFF8FA6)))
        case .ok:
            var p = Path()
            p.move(to: CGPoint(x: 90, y: 140))
            p.addQuadCurve(to: CGPoint(x: 110, y: 140), control: CGPoint(x: 100, y: 149))
            ctx.stroke(p, with: .color(mouthInk), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        case .sad:
            var p = Path()
            p.move(to: CGPoint(x: 89, y: 148))
            p.addQuadCurve(to: CGPoint(x: 111, y: 148), control: CGPoint(x: 100, y: 138))
            ctx.stroke(p, with: .color(mouthInk), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        case .eating:
            let h: CGFloat = chewOpen ? 16 : 6
            ctx.fill(Path(ellipseIn: CGRect(x: 91, y: 142 - h / 2, width: 18, height: h)), with: .color(mouthInk))
        case .sleeping:
            ctx.fill(Path(ellipseIn: CGRect(x: 96, y: 138, width: 8, height: 7)), with: .color(mouthInk))
            ctx.draw(Text("z").font(.system(size: 16, weight: .heavy, design: .rounded)).foregroundColor(ink.opacity(0.55)),
                     at: CGPoint(x: 150, y: 72))
            ctx.draw(Text("Z").font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundColor(ink.opacity(0.55)),
                     at: CGPoint(x: 166, y: 50))
        }
    }

    // MARK: Accessoires

    static func drawCape(_ ctx: inout GraphicsContext) {
        var p = Path()
        p.move(to: CGPoint(x: 64, y: 100))
        p.addLine(to: CGPoint(x: 136, y: 100))
        p.addQuadCurve(to: CGPoint(x: 182, y: 194), control: CGPoint(x: 172, y: 130))
        p.addQuadCurve(to: CGPoint(x: 18, y: 194), control: CGPoint(x: 100, y: 204))
        p.addQuadCurve(to: CGPoint(x: 64, y: 100), control: CGPoint(x: 28, y: 130))
        p.closeSubpath()
        ctx.fill(p, with: .linearGradient(Gradient(colors: [Color(hex: 0xD84B5E), Color(hex: 0x9E2440)]),
                                          startPoint: CGPoint(x: 100, y: 100), endPoint: CGPoint(x: 100, y: 196)))
    }

    static func drawNeck(_ ctx: inout GraphicsContext, _ id: String) {
        switch id {
        case "schal":
            let red = Color(hex: 0x2F9E6E)
            var band = Path()
            band.move(to: CGPoint(x: 38, y: 146))
            band.addQuadCurve(to: CGPoint(x: 162, y: 146), control: CGPoint(x: 100, y: 168))
            band.addLine(to: CGPoint(x: 160, y: 162))
            band.addQuadCurve(to: CGPoint(x: 40, y: 162), control: CGPoint(x: 100, y: 186))
            band.closeSubpath()
            ctx.fill(band, with: .color(red))
            var tail = Path(roundedRect: CGRect(x: 124, y: 158, width: 18, height: 34), cornerRadius: 4)
            tail = tail.applying(CGAffineTransform(translationX: 133, y: 158).rotated(by: -0.18).translatedBy(x: -133, y: -158))
            ctx.fill(tail, with: .color(red.darker(0.08)))
            ctx.stroke(line([CGPoint(x: 126, y: 176), CGPoint(x: 143, y: 173)]), with: .color(Color(hex: 0xFFD54A)), lineWidth: 3)
            ctx.stroke(line([CGPoint(x: 127, y: 184), CGPoint(x: 144, y: 181)]), with: .color(Color(hex: 0xFFD54A)), lineWidth: 3)
        case "fliege":
            let c = Color(hex: 0xE0405A)
            var l = Path()
            l.addLines([CGPoint(x: 100, y: 168), CGPoint(x: 80, y: 157), CGPoint(x: 80, y: 179)])
            l.closeSubpath()
            var r = Path()
            r.addLines([CGPoint(x: 100, y: 168), CGPoint(x: 120, y: 157), CGPoint(x: 120, y: 179)])
            r.closeSubpath()
            ctx.fill(l, with: .color(c))
            ctx.fill(r, with: .color(c))
            ctx.fill(Path(roundedRect: CGRect(x: 94, y: 162, width: 12, height: 12), cornerRadius: 3), with: .color(c.darker(0.15)))
        default: break
        }
    }

    static func drawFaceAccessory(_ ctx: inout GraphicsContext, _ id: String) {
        let frame = Color(hex: 0x2B2F45)
        switch id {
        case "brille":
            for e in [CGPoint(x: 78, y: 112), CGPoint(x: 122, y: 112)] {
                ctx.stroke(Path(ellipseIn: CGRect(x: e.x - 19, y: e.y - 19, width: 38, height: 38)), with: .color(frame), lineWidth: 4)
                ctx.fill(Path(ellipseIn: CGRect(x: e.x - 17, y: e.y - 17, width: 34, height: 34)), with: .color(.white.opacity(0.12)))
            }
            var bridge = Path()
            bridge.move(to: CGPoint(x: 97, y: 110))
            bridge.addQuadCurve(to: CGPoint(x: 103, y: 110), control: CGPoint(x: 100, y: 105))
            ctx.stroke(bridge, with: .color(frame), lineWidth: 4)
            ctx.stroke(line([CGPoint(x: 59, y: 108), CGPoint(x: 40, y: 104)]), with: .color(frame), lineWidth: 4)
            ctx.stroke(line([CGPoint(x: 141, y: 108), CGPoint(x: 160, y: 104)]), with: .color(frame), lineWidth: 4)
        case "sonnenbrille":
            for x in [CGFloat(57), CGFloat(102)] {
                ctx.fill(Path(roundedRect: CGRect(x: x, y: 99, width: 41, height: 28), cornerRadius: 11), with: .color(Color(hex: 0x1E2235)))
                ctx.stroke(line([CGPoint(x: x + 8, y: 120), CGPoint(x: x + 18, y: 105)]), with: .color(.white.opacity(0.5)), lineWidth: 3)
            }
            ctx.stroke(line([CGPoint(x: 97, y: 108), CGPoint(x: 103, y: 108)]), with: .color(Color(hex: 0x1E2235)), lineWidth: 4)
            ctx.stroke(line([CGPoint(x: 58, y: 106), CGPoint(x: 40, y: 102)]), with: .color(Color(hex: 0x1E2235)), lineWidth: 4)
            ctx.stroke(line([CGPoint(x: 142, y: 106), CGPoint(x: 160, y: 102)]), with: .color(Color(hex: 0x1E2235)), lineWidth: 4)
        default: break
        }
    }

    static func drawHead(_ ctx: inout GraphicsContext, _ id: String) {
        switch id {
        case "doktorhut":
            ctx.fill(Path(roundedRect: CGRect(x: 72, y: 50, width: 56, height: 22), cornerRadius: 6), with: .color(Color(hex: 0x2B2F45)))
            var board = Path()
            board.addLines([CGPoint(x: 100, y: 28), CGPoint(x: 152, y: 42), CGPoint(x: 100, y: 56), CGPoint(x: 48, y: 42)])
            board.closeSubpath()
            ctx.fill(board, with: .color(Color(hex: 0x3B4060)))
            ctx.stroke(line([CGPoint(x: 100, y: 42), CGPoint(x: 140, y: 48), CGPoint(x: 140, y: 70)]), with: .color(Color(hex: 0xFFC233)),
                       style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            ctx.fill(Path(roundedRect: CGRect(x: 136, y: 66, width: 8, height: 12), cornerRadius: 2), with: .color(Color(hex: 0xFFC233)))
            ctx.fill(Path(ellipseIn: CGRect(x: 96, y: 38, width: 8, height: 8)), with: .color(Color(hex: 0xFFC233)))
        case "krone":
            var crown = Path()
            crown.addLines([CGPoint(x: 66, y: 68), CGPoint(x: 64, y: 38), CGPoint(x: 82, y: 54), CGPoint(x: 100, y: 28),
                            CGPoint(x: 118, y: 54), CGPoint(x: 136, y: 38), CGPoint(x: 134, y: 68)])
            crown.closeSubpath()
            ctx.fill(crown, with: .linearGradient(Gradient(colors: [Color(hex: 0xFFE27A), Color(hex: 0xF2B21F)]),
                                                  startPoint: CGPoint(x: 100, y: 28), endPoint: CGPoint(x: 100, y: 68)))
            ctx.fill(Path(roundedRect: CGRect(x: 65, y: 58, width: 70, height: 11), cornerRadius: 3), with: .color(Color(hex: 0xE09B12)))
            ctx.fill(Path(ellipseIn: CGRect(x: 95, y: 42, width: 10, height: 10)), with: .color(Color(hex: 0xFF4D6D)))
            ctx.fill(Path(ellipseIn: CGRect(x: 77, y: 60, width: 7, height: 7)), with: .color(Color(hex: 0x2BA8F0)))
            ctx.fill(Path(ellipseIn: CGRect(x: 116, y: 60, width: 7, height: 7)), with: .color(Color(hex: 0x3DBE5B)))
        case "partyhut":
            var cone = Path()
            cone.addLines([CGPoint(x: 100, y: 14), CGPoint(x: 120, y: 70), CGPoint(x: 80, y: 70)])
            cone.closeSubpath()
            ctx.fill(cone, with: .color(Color(hex: 0xFF7EB6)))
            var c = ctx
            c.clip(to: cone)
            for y in stride(from: CGFloat(24), through: 70, by: 14) {
                c.stroke(line([CGPoint(x: 70, y: y + 8), CGPoint(x: 130, y: y - 8)]), with: .color(Color(hex: 0xFFE27A)), lineWidth: 5)
            }
            ctx.fill(Path(ellipseIn: CGRect(x: 93, y: 7, width: 14, height: 14)), with: .color(Color(hex: 0x2BA8F0)))
        case "muetze":
            var dome = Path()
            dome.move(to: CGPoint(x: 62, y: 70))
            dome.addQuadCurve(to: CGPoint(x: 138, y: 70), control: CGPoint(x: 100, y: 12))
            dome.closeSubpath()
            ctx.fill(dome, with: .color(Color(hex: 0xE9534F)))
            ctx.fill(Path(roundedRect: CGRect(x: 60, y: 60, width: 80, height: 15), cornerRadius: 7), with: .color(Color(hex: 0xC23A37)))
            ctx.fill(Path(ellipseIn: CGRect(x: 90, y: 22, width: 20, height: 20)), with: .color(.white))
        case "tropenhelm":
            ctx.fill(Path(ellipseIn: CGRect(x: 44, y: 60, width: 112, height: 16)), with: .color(Color(hex: 0xBFA56A)))
            var dome = Path()
            dome.move(to: CGPoint(x: 64, y: 68))
            dome.addQuadCurve(to: CGPoint(x: 136, y: 68), control: CGPoint(x: 100, y: 16))
            dome.closeSubpath()
            ctx.fill(dome, with: .color(Color(hex: 0xDCC58E)))
            ctx.fill(Path(roundedRect: CGRect(x: 66, y: 58, width: 68, height: 7), cornerRadius: 2), with: .color(Color(hex: 0x7A5A33)))
        case "lorbeer":
            let leaf = Color(hex: 0x5DAA3C)
            for side in [-1.0, 1.0] {
                for i in 0..<6 {
                    let t = Double(i) / 5
                    let angle = Double.pi * (1 - 0.47 * t)
                    let a = side < 0 ? angle : Double.pi - angle
                    let c = CGPoint(x: 100 + cos(a) * 44, y: 96 - sin(a) * 36)
                    var l = ctx
                    l.translateBy(x: c.x, y: c.y)
                    l.rotate(by: .radians(side < 0 ? -a + Double.pi / 2 + 0.5 : -a - Double.pi / 2 - 0.5))
                    l.fill(Path(ellipseIn: CGRect(x: -8, y: -4, width: 16, height: 8)), with: .color(i % 2 == 0 ? leaf : leaf.darker(0.1)))
                }
            }
        default: break
        }
    }
}
