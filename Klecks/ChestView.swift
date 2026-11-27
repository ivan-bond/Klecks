import SwiftUI

// MARK: - Truhe zeichnen (200 × 200-Raster, Scharnier bei y = 95)

enum ChestPart { case body, lid }

struct ChestShapeView: View {
    let kind: ChestKind
    let part: ChestPart
    var glow: Double = 0

    var body: some View {
        Canvas { ctx, sz in
            ctx.scaleBy(x: sz.width / 200, y: sz.height / 200)
            ChestPainter.draw(&ctx, kind: kind, part: part, glow: glow)
        }
    }
}

enum ChestPainter {
    static func draw(_ ctx: inout GraphicsContext, kind: ChestKind, part: ChestPart, glow: Double) {
        let (wood, metal) = kind.colors
        let woodDark = wood.darker(0.18)
        let metalDark = metal.darker(0.25)
        switch part {
        case .body:
            ctx.fill(Path(ellipseIn: CGRect(x: 26, y: 168, width: 148, height: 16)), with: .color(.black.opacity(0.18)))
            let box = Path(roundedRect: CGRect(x: 30, y: 95, width: 140, height: 80), cornerRadius: 10)
            ctx.fill(box, with: .linearGradient(Gradient(colors: [wood, woodDark]), startPoint: CGPoint(x: 100, y: 95), endPoint: CGPoint(x: 100, y: 175)))
            var planks = ctx
            planks.clip(to: box)
            for y in [CGFloat(120), 145] {
                planks.fill(Path(CGRect(x: 30, y: y, width: 140, height: 2)), with: .color(.black.opacity(0.15)))
            }
            // Beschläge
            for x in [CGFloat(46), 142] {
                ctx.fill(Path(roundedRect: CGRect(x: x, y: 95, width: 12, height: 80), cornerRadius: 3),
                         with: .linearGradient(Gradient(colors: [metal, metalDark]), startPoint: CGPoint(x: x, y: 95), endPoint: CGPoint(x: x + 12, y: 175)))
                for y in [CGFloat(104), 166] {
                    ctx.fill(Path(ellipseIn: CGRect(x: x + 3.5, y: y, width: 5, height: 5)), with: .color(metalDark))
                }
            }
            ctx.fill(Path(roundedRect: CGRect(x: 30, y: 165, width: 140, height: 10), cornerRadius: 4), with: .color(metalDark.opacity(0.8)))
            // Schloss
            ctx.fill(Path(roundedRect: CGRect(x: 86, y: 96, width: 28, height: 32), cornerRadius: 6),
                     with: .linearGradient(Gradient(colors: [metal, metalDark]), startPoint: CGPoint(x: 86, y: 96), endPoint: CGPoint(x: 114, y: 128)))
            ctx.fill(Path(ellipseIn: CGRect(x: 96, y: 104, width: 8, height: 8)), with: .color(Color(hex: 0x2A2233)))
            ctx.fill(Path(CGRect(x: 98.5, y: 110, width: 3, height: 9)), with: .color(Color(hex: 0x2A2233)))
            if glow > 0 {
                ctx.fill(Path(roundedRect: CGRect(x: 32, y: 93, width: 136, height: 6), cornerRadius: 3),
                         with: .color(Color(hex: 0xFFF2B0).opacity(min(1, glow))))
            }
        case .lid:
            var lid = Path()
            lid.move(to: CGPoint(x: 28, y: 97))
            lid.addLine(to: CGPoint(x: 28, y: 74))
            lid.addQuadCurve(to: CGPoint(x: 172, y: 74), control: CGPoint(x: 100, y: 22))
            lid.addLine(to: CGPoint(x: 172, y: 97))
            lid.closeSubpath()
            ctx.fill(lid, with: .linearGradient(Gradient(colors: [wood.darker(-0.08), wood]), startPoint: CGPoint(x: 100, y: 40), endPoint: CGPoint(x: 100, y: 97)))
            var bands = ctx
            bands.clip(to: lid)
            for x in [CGFloat(46), 142] {
                bands.fill(Path(CGRect(x: x, y: 20, width: 12, height: 80)),
                           with: .linearGradient(Gradient(colors: [metal, metalDark]), startPoint: CGPoint(x: x, y: 40), endPoint: CGPoint(x: x + 12, y: 97)))
            }
            bands.fill(Path(CGRect(x: 28, y: 90, width: 144, height: 7)), with: .color(metalDark.opacity(0.85)))
            bands.fill(Path(ellipseIn: CGRect(x: 60, y: 44, width: 40, height: 10)), with: .color(.white.opacity(0.22)))
            if kind == .gold {
                ctx.fill(MascotPainter.star(center: CGPoint(x: 100, y: 64), radius: 11), with: .color(metal))
            } else if kind == .silver {
                ctx.fill(Path(ellipseIn: CGRect(x: 92, y: 56, width: 16, height: 16)), with: .color(metal))
            }
        }
    }
}

/// Kleine Truhe als Symbol.
struct ChestIcon: View {
    let kind: ChestKind
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            ChestShapeView(kind: kind, part: .body)
            ChestShapeView(kind: kind, part: .lid)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Öffnungs-Animation

private struct ShakeValues {
    var angle: Double = 0
    var scaleX: CGFloat = 1
    var scaleY: CGFloat = 1
}

/// Truhe öffnen: fällt herab → antippen lässt sie rütteln → Deckel fliegt weg → Karten einzeln aufdecken.
/// Jede Phase lässt nur die Eingaben zu, die zu ihr passen; `busy` sperrt Taps während Animationen.
struct ChestOpeningView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    private enum Phase { case drop, ready, opening, cards, summary }

    @State private var started = false
    @State private var kind: ChestKind = .wood
    @State private var rewards: [ChestReward] = []
    @State private var phase: Phase = .drop
    @State private var busy = true
    @State private var landed = false
    @State private var taps = 0
    @State private var shakeTrigger = 0
    @State private var glow: Double = 0
    @State private var lidGone = false
    @State private var flash: Double = 0
    @State private var particles = false
    @State private var spin = false
    @State private var cardIndex = 0
    @State private var faceUp = false
    @State private var flipScale: CGFloat = 1
    @State private var cardVisible = false

    var body: some View {
        ZStack {
            background
            VStack(spacing: 16) {
                Text(kind.name)
                    .font(.display(24))
                    .foregroundStyle(.white)
                    .padding(.top, 12)
                Spacer(minLength: 0)
                stage
                Spacer(minLength: 0)
                bottom
                    .frame(minHeight: 70)
            }
            .padding(24)
            Color.white.opacity(flash).ignoresSafeArea().allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .onTapGesture { handleTap() }
        .onAppear(perform: begin)
        .statusBarHidden()
    }

    // MARK: Ablauf

    private func begin() {
        guard !started else { return }      // onAppear kann mehrfach feuern – nur einmal öffnen
        started = true
        guard let opened = store.openNextChest() else {
            dismiss()
            return
        }
        kind = opened.0
        rewards = opened.1
        withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) { spin = true }
        withAnimation(.interpolatingSpring(stiffness: 120, damping: 12).delay(0.1)) { landed = true }
        after(0.5) {
            Haptics.chomp()
            SoundFX.shared.play(.chomp)
            phase = .ready
            busy = false
        }
    }

    private func handleTap() {
        guard !busy else { return }
        switch phase {
        case .ready:
            taps += 1
            shakeTrigger += 1
            Haptics.chestTap(taps)
            SoundFX.shared.play(.pop)
            withAnimation(.easeOut(duration: 0.2)) { glow = Double(taps) / Double(kind.taps) }
            if taps >= kind.taps {
                busy = true
                phase = .opening
                after(0.35) { burst() }
            }
        case .cards:
            if !faceUp {
                flipCard()
            } else if cardIndex + 1 < rewards.count {
                nextCard()
            } else {
                Haptics.success()
                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { phase = .summary }
            }
        case .drop, .opening, .summary:
            break
        }
    }

    private func burst() {
        Haptics.chestBurst()
        SoundFX.shared.play(.levelUp)
        withAnimation(.easeOut(duration: 0.55)) { lidGone = true }
        withAnimation(.easeOut(duration: 0.08)) { flash = 0.8 }
        withAnimation(.easeOut(duration: 0.6).delay(0.1)) { flash = 0 }
        particles = true
        after(0.9) {
            phase = .cards
            showCard()
        }
    }

    private func showCard() {
        faceUp = false
        flipScale = 1
        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) { cardVisible = true }
        Haptics.pop()
        after(0.4) { busy = false }
    }

    private func flipCard() {
        busy = true
        withAnimation(.easeIn(duration: 0.13)) { flipScale = 0.02 }
        after(0.13) {
            faceUp = true
            Haptics.cardFlip()
            SoundFX.shared.play(.coin)
            withAnimation(.easeOut(duration: 0.2)) { flipScale = 1 }
            after(0.22) { busy = false }
        }
    }

    private func nextCard() {
        busy = true
        Haptics.tap()
        withAnimation(.easeIn(duration: 0.18)) { cardVisible = false }
        after(0.2) {
            cardIndex += 1
            showCard()
        }
    }

    private func after(_ seconds: Double, _ action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: action)
    }

    // MARK: Darstellung

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1D2350), Color(hex: 0x2E2A5E), Color(hex: 0x14162E)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            Rays(color: kind.colors.1)
                .frame(width: 520, height: 520)
                .rotationEffect(.degrees(spin ? 360 : 0))
                .opacity(0.25 + glow * 0.35)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var stage: some View {
        if phase == .summary {
            summaryGrid
        } else {
            ZStack {
                chest
                    .scaleEffect(phase == .cards ? 0.6 : 1)
                    .opacity(phase == .cards ? 0.4 : 1)
                    .offset(y: phase == .cards ? 190 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: phase == .cards)
                if particles {
                    BurstParticles(color: kind.colors.1)
                }
                if phase == .cards, rewards.indices.contains(cardIndex) {
                    RewardCard(reward: rewards[cardIndex], flipped: faceUp, kind: kind)
                        .scaleEffect(x: flipScale, y: 1)
                        .scaleEffect(cardVisible ? 1 : 0.3)
                        .offset(y: cardVisible ? -10 : 140)
                        .opacity(cardVisible ? 1 : 0)
                }
            }
            .frame(height: 400)
        }
    }

    private var shakeAmp: Double { 5 + Double(taps) * 3 }

    private var chest: some View {
        ZStack {
            if lidGone {
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: 0xFFF3B8).opacity(0.9), .clear], center: .center, startRadius: 0, endRadius: 110))
                    .frame(width: 220, height: 220)
                    .offset(y: -40)
                    .transition(.opacity)
            }
            ChestShapeView(kind: kind, part: .body, glow: glow)
            ChestShapeView(kind: kind, part: .lid)
                .offset(y: lidGone ? -260 : 0)
                .rotationEffect(.degrees(lidGone ? -35 : 0))
                .opacity(lidGone ? 0 : 1)
        }
        .frame(width: 260, height: 260)
        .keyframeAnimator(initialValue: ShakeValues(), trigger: shakeTrigger) { content, v in
            content
                .rotationEffect(.degrees(v.angle), anchor: .bottom)
                .scaleEffect(x: v.scaleX, y: v.scaleY, anchor: .bottom)
        } keyframes: { _ in
            KeyframeTrack(\.angle) {
                LinearKeyframe(-shakeAmp, duration: 0.05)
                LinearKeyframe(shakeAmp, duration: 0.08)
                LinearKeyframe(-shakeAmp * 0.6, duration: 0.08)
                SpringKeyframe(0, duration: 0.25)
            }
            KeyframeTrack(\.scaleY) {
                LinearKeyframe(0.9, duration: 0.06)
                SpringKeyframe(1, duration: 0.3)
            }
            KeyframeTrack(\.scaleX) {
                LinearKeyframe(1.08, duration: 0.06)
                SpringKeyframe(1, duration: 0.3)
            }
        }
        .shadow(color: kind.colors.1.opacity(0.2 + glow * 0.5), radius: 20 + glow * 25)
        .offset(y: landed ? 0 : -700)
    }

    @ViewBuilder
    private var bottom: some View {
        switch phase {
        case .drop, .opening:
            EmptyView()
        case .ready:
            VStack(spacing: 8) {
                Text("Tippe auf die Truhe")
                    .font(.display(20))
                    .foregroundStyle(.white)
                HStack(spacing: 6) {
                    ForEach(0..<kind.taps, id: \.self) { i in
                        Circle().fill(i < taps ? kind.colors.1 : Color.white.opacity(0.25)).frame(width: 9, height: 9)
                    }
                }
            }
        case .cards:
            VStack(spacing: 4) {
                Text(faceUp ? "Tippen für die nächste Karte" : "Tippen zum Aufdecken")
                    .font(.klecks(15, .medium))
                    .foregroundStyle(.white.opacity(0.85))
                Text("Karte \(cardIndex + 1) von \(rewards.count)")
                    .font(.klecks(12, .regular))
                    .foregroundStyle(.white.opacity(0.6))
            }
        case .summary:
            Button("Einsammeln") {
                Haptics.coin()
                dismiss()
            }
            .buttonStyle(PillButtonStyle(color: kind.colors.1, textColor: Color(hex: 0x1D2350)))
        }
    }

    private var summaryGrid: some View {
        VStack(spacing: 16) {
            Text("Deine Beute")
                .font(.display(28))
                .foregroundStyle(.white)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                ForEach(Array(rewards.enumerated()), id: \.offset) { pair in
                    RewardCard(reward: pair.element, flipped: true, kind: kind, compact: true)
                }
            }
        }
    }
}

// MARK: - Belohnungskarte

struct RewardCard: View {
    let reward: ChestReward
    let flipped: Bool
    let kind: ChestKind
    var compact = false

    var body: some View {
        // Kein 3D-Trick mehr: Die Drehung entsteht von außen über eine Skalierung,
        // hier wird nur die passende Seite gezeigt.
        Group {
            if flipped { front } else { back }
        }
        .frame(width: compact ? 150 : 210, height: compact ? 150 : 280)
    }

    private var back: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(LinearGradient(colors: [kind.colors.0, kind.colors.0.darker(0.15)], startPoint: .top, endPoint: .bottom))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(kind.colors.1, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                    .padding(10)
            )
            .overlay(
                Text("K")
                    .font(.system(size: 70, weight: .bold, design: .serif))
                    .foregroundStyle(kind.colors.1)
            )
            .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
    }

    private var front: some View {
        VStack(spacing: compact ? 8 : 16) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: 0xFAF6EE)))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(kind.colors.1, lineWidth: 3))
        .shadow(color: kind.colors.1.opacity(0.5), radius: 18)
        .environment(\.colorScheme, .light)
    }

    @ViewBuilder
    private var content: some View {
        switch reward {
        case .coins(let n):
            CoinIcon(size: compact ? 50 : 90)
            Text("+\(n) Taler")
                .font(.display(compact ? 18 : 26))
                .foregroundStyle(Color(hex: 0x1F2233))
        case .food(let id, let n):
            if let food = Pantry.food(id) {
                Image(systemName: food.icon)
                    .font(.system(size: compact ? 40 : 76, weight: .semibold))
                    .foregroundStyle(food.color)
                Text("\(n)× \(food.name)")
                    .font(.display(compact ? 17 : 24))
                    .foregroundStyle(Color(hex: 0x1F2233))
                    .multilineTextAlignment(.center)
            }
        case .item(let id):
            if let item = Catalog.item(id) {
                ItemPreview(item: item, size: compact ? 70 : 130)
                Text(item.name)
                    .font(.display(compact ? 16 : 22))
                    .foregroundStyle(Color(hex: 0x1F2233))
                    .multilineTextAlignment(.center)
                Text("Neu im Kleiderschrank")
                    .font(.klecks(12, .semibold))
                    .foregroundStyle(Theme.mustardDeep)
            }
        }
    }
}

/// Funken, die aus der Truhe fliegen.
struct BurstParticles: View {
    let color: Color
    @State private var go = false
    @State private var angles: [Double] = (0..<22).map { _ in Double.random(in: 0..<(2 * Double.pi)) }
    @State private var distances: [CGFloat] = (0..<22).map { _ in CGFloat.random(in: 120...240) }

    var body: some View {
        ZStack {
            ForEach(0..<22, id: \.self) { i in
                Image(systemName: i % 3 == 0 ? "star.fill" : "circle.fill")
                    .font(.system(size: i % 3 == 0 ? 16 : 8))
                    .foregroundStyle(i % 2 == 0 ? color : Color.white)
                    .offset(x: go ? CGFloat(cos(angles[i])) * distances[i] : 0,
                            y: go ? CGFloat(sin(angles[i])) * distances[i] - 40 : -20)
                    .opacity(go ? 0 : 1)
                    .scaleEffect(go ? 0.4 : 1.2)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) { go = true }
        }
    }
}
