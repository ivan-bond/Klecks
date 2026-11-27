import SwiftUI

// MARK: - Kartenausschnitte & Städte

struct MapRegion: Equatable {
    let minLon: Double
    let maxLon: Double
    let minLat: Double
    let maxLat: Double

    static let world = MapRegion(minLon: -180, maxLon: 180, minLat: -56, maxLat: 78)
    static let europe = MapRegion(minLon: -25, maxLon: 45, minLat: 34, maxLat: 71)
    static let centralEurope = MapRegion(minLon: 2, maxLon: 24, minLat: 44, maxLat: 56)
    static let westEurope = MapRegion(minLon: 0, maxLon: 14, minLat: 45.5, maxLat: 54.5)
    static let germany = MapRegion(minLon: 5, maxLon: 16, minLat: 47, maxLat: 55.3)
    static let scandinavia = MapRegion(minLon: 0, maxLon: 32, minLat: 53, maxLat: 71.5)
    static let mediterranean = MapRegion(minLon: -10, maxLon: 40, minLat: 28, maxLat: 48)
    static let africa = MapRegion(minLon: -20, maxLon: 55, minLat: -36, maxLat: 38)
    static let asia = MapRegion(minLon: 25, maxLon: 150, minLat: -12, maxLat: 60)
    static let southeastAsia = MapRegion(minLon: 90, maxLon: 155, minLat: -15, maxLat: 25)
    static let northAmerica = MapRegion(minLon: -170, maxLon: -50, minLat: 10, maxLat: 75)
    static let usaEast = MapRegion(minLon: -100, maxLon: -60, minLat: 24, maxLat: 50)
    static let southAmerica = MapRegion(minLon: -85, maxLon: -30, minLat: -56, maxLat: 14)
    static let australia = MapRegion(minLon: 110, maxLon: 158, minLat: -45, maxLat: -9)
    static let middleEast = MapRegion(minLon: 25, maxLon: 65, minLat: 10, maxLat: 45)
    static let greece = MapRegion(minLon: 19, maxLon: 30, minLat: 34.5, maxLat: 42)
    static let eastAsia = MapRegion(minLon: 100, maxLon: 150, minLat: 15, maxLat: 50)
    static let oceania = MapRegion(minLon: 110, maxLon: 180, minLat: -48, maxLat: 0)
}

struct City: Equatable {
    let name: String
    let lon: Double
    let lat: Double

    init(_ name: String, _ lon: Double, _ lat: Double) {
        self.name = name
        self.lon = lon
        self.lat = lat
    }
}

// MARK: - Länderdaten

/// Ein Land, bereits in Mercator-Koordinaten umgerechnet.
struct CountryShape {
    let id: String
    let name: String
    let path: Path
    let bounds: CGRect
    let labelPoint: CGPoint
    let area: CGFloat
}

private struct RawCountry: Decodable {
    let id: String
    let n: String
    let l: [Double]
    let p: [[Double]]
}

/// Ländergrenzen nach Natural Earth (gemeinfrei), vereinfacht und mit deutschen Namen (world.json).
enum WorldMap {
    static let countries: [CountryShape] = load()
    static let byID: [String: CountryShape] = Dictionary(countries.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })

    static func name(_ id: String) -> String { byID[id]?.name ?? id }

    /// Mercator-Projektion in "Grad-Einheiten": x = Länge, y nach unten wachsend.
    static func project(lon: Double, lat: Double) -> CGPoint {
        let clamped = max(-80, min(84, lat)) * Double.pi / 180
        let y = log(tan(Double.pi / 4 + clamped / 2)) * 180 / Double.pi
        return CGPoint(x: lon, y: -y)
    }

    private static func load() -> [CountryShape] {
        guard let url = Bundle.main.url(forResource: "world", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode([RawCountry].self, from: data) else { return [] }
        return raw.map { c in
            var path = Path()
            for ring in c.p where ring.count >= 6 {
                var first = true
                var i = 0
                while i + 1 < ring.count {
                    let pt = project(lon: ring[i], lat: ring[i + 1])
                    if first {
                        path.move(to: pt)
                        first = false
                    } else {
                        path.addLine(to: pt)
                    }
                    i += 2
                }
                path.closeSubpath()
            }
            let b = path.boundingRect
            let label = c.l.count == 2 ? project(lon: c.l[0], lat: c.l[1]) : CGPoint(x: b.midX, y: b.midY)
            return CountryShape(id: c.id, name: c.n, path: path, bounds: b, labelPoint: label, area: b.width * b.height)
        }
    }

    /// Welches Land liegt an diesem Punkt? Bei Enklaven gewinnt das kleinere Land,
    /// daneben getippte Kleinstaaten werden mit einer Toleranz trotzdem erkannt.
    static func country(at p: CGPoint, tolerance: CGFloat) -> String? {
        let hits = countries.filter { $0.bounds.contains(p) && $0.path.contains(p, eoFill: true) }
        if let best = hits.min(by: { $0.area < $1.area }) { return best.id }
        let near = countries.filter { $0.bounds.insetBy(dx: -tolerance, dy: -tolerance).contains(p) && $0.area < 40 }
        return near.min(by: { distance(p, $0.bounds) < distance(p, $1.bounds) })?.id
    }

    private static func distance(_ p: CGPoint, _ r: CGRect) -> CGFloat {
        let dx = max(r.minX - p.x, 0, p.x - r.maxX)
        let dy = max(r.minY - p.y, 0, p.y - r.maxY)
        return (dx * dx + dy * dy).squareRoot()
    }
}

// MARK: - Kartenansicht

struct MapPin: Identifiable {
    let id: String
    let lon: Double
    let lat: Double
    var color: Color
    var label: String? = nil
    var emphasized = false
}

struct MapTap {
    let country: String?
    let pin: String?
}

/// Interaktive Karte: antippen, mit zwei Fingern zoomen, verschieben.
struct WorldMapView: View {
    let region: MapRegion
    var fills: [String: Color] = [:]
    var labels: [String] = []
    var pins: [MapPin] = []
    var pulse: String? = nil
    var tapEnabled = true
    var onTap: ((MapTap) -> Void)? = nil

    @Environment(\.colorScheme) private var scheme
    @State private var zoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @GestureState private var pinch: CGFloat = 1
    @GestureState private var drag: CGSize = .zero
    @State private var zoomStep = 2
    @State private var ripple: CGPoint?
    @State private var rippleID = UUID()
    @State private var pulseOn = false

    private static let maxZoom: CGFloat = 6

    private var sea: Color { scheme == .dark ? Color(hex: 0x1A2A38) : Color(hex: 0xCFE3EA) }
    private var land: Color { scheme == .dark ? Color(hex: 0x3A3F4A) : Color(hex: 0xF7F0E1) }
    private var border: Color { scheme == .dark ? Color(hex: 0x1A1D24) : Color(hex: 0xC9BFAA) }
    private var grid: Color { scheme == .dark ? Color.white.opacity(0.05) : Color(hex: 0x9FB7C0).opacity(0.35) }

    private var effectiveZoom: CGFloat { min(Self.maxZoom, max(1, zoom * pinch)) }

    private func transform(for size: CGSize) -> CGAffineTransform {
        let a = WorldMap.project(lon: region.minLon, lat: region.maxLat)
        let b = WorldMap.project(lon: region.maxLon, lat: region.minLat)
        let base = min(size.width / max(b.x - a.x, 0.001), size.height / max(b.y - a.y, 0.001))
        let s = base * effectiveZoom
        let cx = (a.x + b.x) / 2
        let cy = (a.y + b.y) / 2
        let tx = size.width / 2 + pan.width + drag.width - cx * s
        let ty = size.height / 2 + pan.height + drag.height - cy * s
        return CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: tx, ty: ty)
    }

    var body: some View {
        GeometryReader { g in
            let size = g.size
            let t = transform(for: size)
            ZStack(alignment: .topTrailing) {
                Canvas { ctx, sz in
                    draw(&ctx, size: sz, t: t)
                }
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { v in handleTap(v.location, size: size) },
                         including: tapEnabled ? .all : .none)
                .simultaneousGesture(magnify)
                .gesture(panGesture(size: size), including: zoom > 1.01 ? .all : .none)

                if let ripple {
                    TapRipple()
                        .id(rippleID)
                        .position(ripple)
                        .allowsHitTesting(false)
                }

                zoomControls
                    .padding(8)
            }
            .onChange(of: effectiveZoom) { _, z in
                let step = Int((z * 2).rounded(.down))
                if step != zoomStep {
                    zoomStep = step
                    Haptics.tick()
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
        .onAppear {
            guard pulse != nil else { return }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { pulseOn = true }
        }
        .accessibilityLabel("Interaktive Karte")
    }

    // MARK: Zeichnen

    private func draw(_ ctx: inout GraphicsContext, size: CGSize, t: CGAffineTransform) {
        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(sea))

        // Gradnetz alle 10°
        var gridPath = Path()
        for lon in stride(from: -180.0, through: 180.0, by: 10) {
            gridPath.move(to: WorldMap.project(lon: lon, lat: -80).applying(t))
            gridPath.addLine(to: WorldMap.project(lon: lon, lat: 84).applying(t))
        }
        for lat in stride(from: -80.0, through: 80.0, by: 10) {
            gridPath.move(to: WorldMap.project(lon: -180, lat: lat).applying(t))
            gridPath.addLine(to: WorldMap.project(lon: 180, lat: lat).applying(t))
        }
        ctx.stroke(gridPath, with: .color(grid), lineWidth: 1)

        let visible = CGRect(origin: .zero, size: size).applying(t.inverted())
        let lineWidth = 0.8 / t.a
        var m = ctx
        m.concatenate(t)
        for c in WorldMap.countries where c.bounds.intersects(visible) {
            var fill = fills[c.id] ?? land
            if c.id == pulse, let f = fills[c.id] { fill = pulseOn ? f : f.opacity(0.65) }
            m.fill(c.path, with: .color(fill), style: FillStyle(eoFill: true))
            m.stroke(c.path, with: .color(border), lineWidth: lineWidth)
        }
        // Winzige markierte Länder zusätzlich einkreisen, damit man sie sieht.
        for (id, color) in fills {
            guard let c = WorldMap.byID[id] else { continue }
            let r = c.bounds.applying(t)
            if r.width < 14 && r.height < 14 {
                let ring = CGRect(x: r.midX - 12, y: r.midY - 12, width: 24, height: 24)
                ctx.stroke(Path(ellipseIn: ring), with: .color(color), lineWidth: 3)
            }
        }

        for id in labels {
            guard let c = WorldMap.byID[id] else { continue }
            drawLabel(&ctx, c.name, at: c.labelPoint.applying(t))
        }

        for pin in pins {
            let p = WorldMap.project(lon: pin.lon, lat: pin.lat).applying(t)
            let r: CGFloat = pin.emphasized ? 11 : 8
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - r - 3, y: p.y - r - 3, width: 2 * r + 6, height: 2 * r + 6)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)), with: .color(pin.color))
            if let label = pin.label {
                drawLabel(&ctx, label, at: CGPoint(x: p.x, y: p.y - r - 16))
            }
        }
    }

    private func drawLabel(_ ctx: inout GraphicsContext, _ text: String, at p: CGPoint) {
        let resolved = ctx.resolve(Text(text).font(.klecks(13, .heavy)).foregroundColor(Color(hex: 0x2B2F45)))
        let s = resolved.measure(in: CGSize(width: 220, height: 40))
        let box = CGRect(x: p.x - s.width / 2 - 8, y: p.y - s.height / 2 - 4, width: s.width + 16, height: s.height + 8)
        ctx.fill(Path(roundedRect: box, cornerRadius: 8), with: .color(.white.opacity(0.94)))
        ctx.stroke(Path(roundedRect: box, cornerRadius: 8), with: .color(Color.black.opacity(0.08)), lineWidth: 1)
        ctx.draw(resolved, at: p)
    }

    // MARK: Gesten

    private var magnify: some Gesture {
        MagnifyGesture()
            .updating($pinch) { value, state, _ in state = value.magnification }
            .onEnded { value in
                zoom = min(Self.maxZoom, max(1, zoom * value.magnification))
                if zoom <= 1.01 { withAnimation(.spring(response: 0.35)) { pan = .zero } }
            }
    }

    private func panGesture(size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 6)
            .updating($drag) { value, state, _ in state = value.translation }
            .onEnded { value in
                pan = clamped(CGSize(width: pan.width + value.translation.width,
                                     height: pan.height + value.translation.height), size: size)
            }
    }

    private func clamped(_ p: CGSize, size: CGSize) -> CGSize {
        let mx = size.width * (zoom - 1) / 2 + 40
        let my = size.height * (zoom - 1) / 2 + 40
        return CGSize(width: min(mx, max(-mx, p.width)), height: min(my, max(-my, p.height)))
    }

    private func handleTap(_ location: CGPoint, size: CGSize) {
        let t = transform(for: size)
        // Nächste Stecknadel innerhalb von 30 pt
        var pinHit: String?
        var best: CGFloat = 30
        for pin in pins {
            let p = WorldMap.project(lon: pin.lon, lat: pin.lat).applying(t)
            let d = hypot(p.x - location.x, p.y - location.y)
            if d < best {
                best = d
                pinHit = pin.id
            }
        }
        let mapPoint = location.applying(t.inverted())
        let country = WorldMap.country(at: mapPoint, tolerance: 16 / t.a)

        ripple = location
        rippleID = UUID()

        onTap?(MapTap(country: country, pin: pinHit))
    }

    private var zoomControls: some View {
        VStack(spacing: 6) {
            zoomButton("plus") { zoom = min(Self.maxZoom, zoom * 1.6) }
            zoomButton("minus") {
                zoom = max(1, zoom / 1.6)
                pan = clamped(pan, size: .zero)
                if zoom <= 1.01 { pan = .zero }
            }
            if zoom > 1.01 {
                zoomButton("arrow.counterclockwise") {
                    zoom = 1
                    pan = .zero
                }
            }
        }
    }

    private func zoomButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .heavy))
                .foregroundStyle(Color(hex: 0x2B2F45))
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color.white.opacity(0.95)))
                .overlay(Circle().strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(icon == "plus" ? "Hineinzoomen" : icon == "minus" ? "Herauszoomen" : "Zoom zurücksetzen")
    }
}

/// Kurzer Kreis, der sich an der getippten Stelle ausbreitet.
private struct TapRipple: View {
    @State private var grow = false

    var body: some View {
        Circle()
            .stroke(Theme.accent, lineWidth: 3)
            .frame(width: grow ? 56 : 8, height: grow ? 56 : 8)
            .opacity(grow ? 0 : 0.9)
            .onAppear {
                withAnimation(.easeOut(duration: 0.45)) { grow = true }
            }
    }
}
