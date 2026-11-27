import SwiftUI

// MARK: - Knöpfe

/// Hauptknopf: Pille, flach, sinkt beim Drücken leicht ein (Skalierung statt 3D-Kante).
struct PillButtonStyle: ButtonStyle {
    var color: Color = Theme.accent
    var textColor: Color = .white
    var outline = false
    var fontSize: CGFloat = 17
    var expand = true
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        PillButtonBody(configuration: configuration, color: color, textColor: textColor, outline: outline,
                       fontSize: fontSize, expand: expand, compact: compact)
    }
}

private struct PillButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let color: Color
    let textColor: Color
    let outline: Bool
    let fontSize: CGFloat
    let expand: Bool
    let compact: Bool
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        let pressed = configuration.isPressed && enabled
        let fill: Color = outline ? .clear : (enabled ? color : Theme.locked)
        let fg: Color = outline ? (enabled ? color : Theme.inkSoft) : (enabled ? textColor : Theme.inkSoft)
        return configuration.label
            .font(.klecks(fontSize, .semibold))
            .foregroundStyle(fg)
            .frame(maxWidth: expand ? .infinity : nil)
            .padding(.vertical, compact ? 9 : 16)
            .padding(.horizontal, compact ? 14 : 22)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(outline ? (enabled ? color : Theme.line) : Color.white.opacity(0.18), lineWidth: outline ? 1.5 : 1))
            .shadow(color: outline || !enabled ? .clear : color.opacity(pressed ? 0.12 : 0.28), radius: pressed ? 3 : 10, y: pressed ? 1 : 5)
            .scaleEffect(pressed ? 0.97 : 1)
            .brightness(pressed ? -0.04 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: pressed)
            .onChange(of: pressed) { _, isDown in
                if isDown { Haptics.press() }
            }
    }
}

/// Karte, die wie ein Knopf reagiert (Antworten, Kacheln).
struct CardButtonStyle: ButtonStyle {
    var tint: Color = .clear
    var stroke: Color = Theme.line
    var corner: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        let p = configuration.isPressed
        return configuration.label
            .background(RoundedRectangle(cornerRadius: corner, style: .continuous).fill(tint))
            .background(RoundedRectangle(cornerRadius: corner, style: .continuous).fill(Theme.surface))
            .overlay(RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(stroke, lineWidth: stroke == Theme.line ? 1 : 2))
            .shadow(color: Theme.shadow, radius: p ? 2 : 8, y: p ? 1 : 4)
            .scaleEffect(p ? 0.98 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: p)
            .onChange(of: p) { _, isDown in
                if isDown { Haptics.press() }
            }
    }
}

extension View {
    /// Flache Papierkarte mit weichem Schatten.
    func paperCard(tint: Color = .clear, stroke: Color = Theme.line, corner: CGFloat = 20) -> some View {
        self
            .background(RoundedRectangle(cornerRadius: corner, style: .continuous).fill(tint))
            .background(RoundedRectangle(cornerRadius: corner, style: .continuous).fill(Theme.surface))
            .overlay(RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(stroke, lineWidth: stroke == Theme.line ? 1 : 2))
            .shadow(color: Theme.shadow, radius: 10, y: 5)
    }
}

// MARK: - Symbole

/// „Taler“: die Spielwährung.
struct CoinIcon: View {
    var size: CGFloat = 20

    var body: some View {
        ZStack {
            Circle().fill(LinearGradient(colors: [Color(hex: 0xFFD978), Theme.mustard], startPoint: .top, endPoint: .bottom))
            Circle().strokeBorder(Theme.mustardDeep.opacity(0.55), lineWidth: max(1, size * 0.07))
            Text("K")
                .font(.system(size: size * 0.55, weight: .bold, design: .serif))
                .foregroundStyle(Theme.mustardDeep)
        }
        .frame(width: size, height: size)
    }
}

struct StatChip<Icon: View>: View {
    let value: String
    let color: Color
    @ViewBuilder var icon: Icon

    var body: some View {
        HStack(spacing: 5) {
            icon
            Text(value)
                .font(.klecks(16, .bold))
                .foregroundStyle(color)
                .monospacedDigit()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Theme.surface))
        .overlay(Capsule().strokeBorder(Theme.line, lineWidth: 1))
    }
}

/// Fortschritt als Tintenlinie mit Tropfen am Ende.
struct InkProgress: View {
    var value: Double
    var color: Color = Theme.accent
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { g in
            let v = min(1, max(0, value))
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.line)
                Capsule()
                    .fill(color)
                    .frame(width: max(height, g.size.width * v))
                    .opacity(v > 0 ? 1 : 0)
                Circle()
                    .fill(color)
                    .frame(width: height * 1.9, height: height * 1.9)
                    .overlay(Circle().fill(Color.white.opacity(0.45)).frame(width: height * 0.6, height: height * 0.6).offset(x: -height * 0.25, y: -height * 0.25))
                    .offset(x: max(0, g.size.width * v - height * 0.95))
                    .opacity(v > 0 ? 1 : 0)
            }
            .frame(height: g.size.height)
        }
        .frame(height: height * 1.9)
        .animation(.spring(response: 0.45, dampingFraction: 0.75), value: value)
    }
}

/// Runder Stempel mit gestricheltem Rand – Markenzeichen für Rückmeldungen.
struct StampBadge: View {
    let icon: String
    let color: Color
    var size: CGFloat = 52

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.12))
            Circle().strokeBorder(color, style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                .padding(3)
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundStyle(color)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(-10))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.display(22))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct Triangle: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.minX, y: r.midY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// Sprechblase mit Zipfel nach links.
struct SpeechBubble<Content: View>: View {
    var tail = true
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.surface))
            .overlay(alignment: .leading) {
                if tail {
                    Triangle().fill(Theme.surface).frame(width: 12, height: 16).offset(x: -10)
                }
            }
            .shadow(color: Theme.shadow, radius: 8, y: 4)
    }
}

// MARK: - Fließlayout

struct FlowLayout: Layout {
    var spacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 340
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - Konfetti (Papierschnipsel)

struct ConfettiPiece: Identifiable {
    let id = UUID()
    let x = CGFloat.random(in: 0...1)
    let drift = CGFloat.random(in: -60...60)
    let width = CGFloat.random(in: 7...12)
    let spin = Double.random(in: 360...1080) * (Bool.random() ? 1 : -1)
    let delay = Double.random(in: 0...0.6)
    let duration = Double.random(in: 1.8...3.0)
    let color = [Theme.accent, Theme.coral, Theme.mustard, Theme.mint, Theme.plum, Theme.sky].randomElement() ?? Theme.mustard
}

struct ConfettiView: View {
    @State private var pieces: [ConfettiPiece] = (0..<70).map { _ in ConfettiPiece() }
    @State private var fall = false

    var body: some View {
        GeometryReader { g in
            ZStack {
                ForEach(pieces) { p in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(p.color)
                        .frame(width: p.width, height: p.width * 0.6)
                        .rotationEffect(.degrees(fall ? p.spin : 0))
                        .position(x: p.x * g.size.width + (fall ? p.drift : 0),
                                  y: fall ? g.size.height + 40 : -30 - CGFloat(p.delay) * 160)
                        .animation(.easeIn(duration: p.duration).delay(p.delay), value: fall)
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
        .onAppear { fall = true }
    }
}

// MARK: - Hinweis-Banner

struct ToastView: View {
    let toast: Toast

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(toast.color.opacity(0.15))
                Image(systemName: toast.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(toast.color)
            }
            .frame(width: 42, height: 42)
            VStack(alignment: .leading, spacing: 1) {
                Text(toast.title)
                    .font(.klecks(13, .medium))
                    .foregroundStyle(Theme.inkSoft)
                Text(toast.subtitle)
                    .font(.display(17))
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .paperCard(corner: 22)
        .padding(.horizontal, 16)
    }
}

/// Zeitangabe wie "12:05".
func clockString(_ seconds: TimeInterval) -> String {
    let s = max(0, Int(seconds.rounded(.up)))
    return String(format: "%d:%02d", s / 60, s % 60)
}

/// Dauer wie "2 Std. 10 Min." oder "25 Min.".
func durationString(_ seconds: TimeInterval) -> String {
    let m = max(1, Int((seconds / 60).rounded()))
    if m < 60 { return "\(m) Min." }
    let h = m / 60
    let rest = m % 60
    return rest == 0 ? "\(h) Std." : "\(h) Std. \(rest) Min."
}
