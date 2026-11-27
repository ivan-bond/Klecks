import SwiftUI

struct LessonResultView: View {
    @EnvironmentObject private var store: GameStore
    let outcome: LessonOutcome
    let color: Color
    let onDone: () -> Void

    @State private var showEvolution: Bool
    @State private var appear = false
    @State private var rays = false
    @State private var openChest = false
    @State private var chestOpened = false

    init(outcome: LessonOutcome, color: Color, onDone: @escaping () -> Void) {
        self.outcome = outcome
        self.color = color
        self.onDone = onDone
        _showEvolution = State(initialValue: outcome.newStage != nil || !outcome.unlocked.isEmpty)
    }

    var body: some View {
        ZStack {
            if showEvolution {
                evolution.transition(.opacity)
            } else {
                summary.transition(.opacity)
            }
            ConfettiView()
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.1)) { appear = true }
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) { rays = true }
            if showEvolution {
                SoundFX.shared.play(.levelUp)
                Haptics.levelUp()
            } else {
                Haptics.celebrate()
            }
        }
        .fullScreenCover(isPresented: $openChest, onDismiss: { chestOpened = true }) {
            ChestOpeningView().environmentObject(store)
        }
    }

    // MARK: Zusammenfassung

    private var summary: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 10)
            MascotFigure(look: store.look, mood: .cheering, size: 180, growth: Mascot.growth(for: store.stage))
                .offset(y: appear ? 0 : 40)
                .scaleEffect(appear ? 1 : 0.6)
            VStack(spacing: 6) {
                Text(outcome.perfect ? "Fehlerfrei!" : "Lektion geschafft")
                    .font(.display(32))
                    .foregroundStyle(Theme.ink)
                if let next = store.nextStage {
                    let left = next.at - store.d.lessonsDone
                    Text("Noch \(left) \(left == 1 ? "Lektion" : "Lektionen") bis „\(next.name)“")
                        .font(.klecks(14, .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            HStack(spacing: 10) {
                ResultTile(title: "Wissenspunkte", value: "+\(outcome.xp)", icon: "bolt.fill", color: Theme.mustardDeep)
                ResultTile(title: "Treffer", value: "\(outcome.accuracy) %", icon: "target", color: Theme.mint)
                ResultTile(title: "Zeit", value: clockString(TimeInterval(outcome.seconds)), icon: "stopwatch", color: Theme.accent)
            }
            .opacity(appear ? 1 : 0)
            HStack(spacing: 8) {
                CoinIcon(size: 24)
                Text("+\(outcome.coins) Taler")
                    .font(.klecks(17, .semibold))
                    .foregroundStyle(Theme.mustardDeep)
            }
            if let chest = outcome.chest, !chestOpened {
                HStack(spacing: 10) {
                    ChestIcon(kind: chest, size: 40)
                    Text("Du hast eine \(chest.name) verdient!")
                        .font(.klecks(15, .medium))
                        .foregroundStyle(Theme.ink)
                }
            }
            Spacer()
            if outcome.chest != nil && !chestOpened {
                Button("Truhe öffnen") {
                    Haptics.bump()
                    openChest = true
                }
                .buttonStyle(PillButtonStyle(color: Theme.mustardDeep))
                Button("Später", action: onDone)
                    .font(.klecks(15, .medium))
                    .foregroundStyle(Theme.inkSoft)
            } else {
                Button("Weiter", action: onDone)
                    .buttonStyle(PillButtonStyle(color: color))
            }
        }
        .padding(24)
    }

    // MARK: Entwicklung

    private var evolution: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 10)
            Text(outcome.newStage != nil ? "\(store.d.mascotName) entwickelt sich!" : "Neues Upgrade!")
                .font(.display(30))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            ZStack {
                Rays(color: Theme.mustard)
                    .frame(width: 300, height: 300)
                    .rotationEffect(.degrees(rays ? 360 : 0))
                MascotFigure(look: store.look, mood: .cheering, size: 200, growth: Mascot.growth(for: store.stage))
                    .scaleEffect(appear ? 1 : 0.4)
            }
            .frame(height: 280)
            if let stage = outcome.newStage {
                Text("Stufe \(stage.id + 1): \(stage.name)")
                    .font(.display(20))
                    .foregroundStyle(Theme.mustardDeep)
            }
            if !outcome.unlocked.isEmpty {
                VStack(spacing: 10) {
                    Text("Freigeschaltet")
                        .font(.klecks(13, .medium))
                        .foregroundStyle(Theme.inkSoft)
                    HStack(spacing: 12) {
                        ForEach(outcome.unlocked) { item in
                            VStack(spacing: 6) {
                                ItemPreview(item: item, size: 64)
                                Text(item.name)
                                    .font(.klecks(13, .semibold))
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(width: 96)
                            .padding(.vertical, 10)
                            .paperCard(tint: Theme.mustard.opacity(0.1), stroke: Theme.mustard)
                        }
                    }
                }
            }
            Spacer()
            Button("Super!") {
                withAnimation(.easeInOut(duration: 0.3)) { showEvolution = false }
                Haptics.celebrate()
            }
            .buttonStyle(PillButtonStyle(color: Theme.mustardDeep))
        }
        .padding(24)
    }
}

struct ResultTile: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
            Text(value)
                .font(.display(20))
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.klecks(11, .medium))
                .foregroundStyle(Theme.inkSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .paperCard(corner: 18)
    }
}

struct Rays: View {
    let color: Color

    var body: some View {
        Canvas { ctx, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let r = min(size.width, size.height) / 2
            for i in 0..<12 {
                let a = Double(i) / 12 * Double.pi * 2
                var p = Path()
                p.move(to: c)
                p.addLine(to: CGPoint(x: c.x + CGFloat(cos(a - 0.13)) * r, y: c.y + CGFloat(sin(a - 0.13)) * r))
                p.addLine(to: CGPoint(x: c.x + CGFloat(cos(a + 0.13)) * r, y: c.y + CGFloat(sin(a + 0.13)) * r))
                p.closeSubpath()
                ctx.fill(p, with: .color(color.opacity(0.22)))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - r * 0.5, y: c.y - r * 0.5, width: r, height: r)),
                     with: .radialGradient(Gradient(colors: [color.opacity(0.45), color.opacity(0)]),
                                           center: c, startRadius: 0, endRadius: r * 0.5))
        }
        .allowsHitTesting(false)
    }
}

/// Vorschau eines Artikels: Klecks mit genau diesem Teil – oder das Möbelstück.
struct ItemPreview: View {
    let item: Item
    var size: CGFloat = 70

    var body: some View {
        if item.slot == .room {
            Image(systemName: item.icon)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(Theme.history)
                .frame(width: size, height: size)
        } else {
            MascotFigure(look: MascotLook.only(item), mood: .happy, size: size, animated: false)
        }
    }
}
