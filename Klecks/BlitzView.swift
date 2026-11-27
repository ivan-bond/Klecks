import SwiftUI

struct BlitzCard {
    let question: String?
    let statement: String
    let isTrue: Bool
}

enum BlitzDeck {
    /// Baut aus allen Fragen schnelle Wahr-/Falsch-Karten.
    static func make() -> [BlitzCard] {
        var cards: [BlitzCard] = []
        for subject in Library.subjects {
            for topic in subject.topics {
                for q in topic.questions {
                    switch q.kind {
                    case let .truth(statement, answer):
                        cards.append(BlitzCard(question: nil, statement: statement, isTrue: answer))
                    case let .choice(prompt, options, answer):
                        let honest = Bool.random()
                        let wrong = options.indices.filter { $0 != answer }.randomElement() ?? answer
                        let shown = honest ? options[answer] : options[wrong]
                        cards.append(BlitzCard(question: prompt, statement: shown, isTrue: honest || wrong == answer))
                    case let .gap(sentence, bank, answer):
                        let honest = Bool.random()
                        let word = honest ? answer : (bank.filter { $0 != answer }.randomElement() ?? answer)
                        cards.append(BlitzCard(question: nil, statement: sentence.replacingOccurrences(of: "___", with: word), isTrue: word == answer))
                    case let .match(_, pairs):
                        guard pairs.count > 1 else { continue }
                        let honest = Bool.random()
                        let i = Int.random(in: 0..<pairs.count)
                        let j = honest ? i : (i + 1) % pairs.count
                        cards.append(BlitzCard(question: "Passt das zusammen?", statement: "\(pairs[i].0) – \(pairs[j].1)", isTrue: i == j))
                    default:
                        continue
                    }
                }
            }
        }
        return cards.shuffled()
    }
}

struct BlitzView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    private static let duration: Double = 45

    @State private var cards: [BlitzCard] = BlitzDeck.make()
    @State private var index = 0
    @State private var score = 0
    @State private var streak = 0
    @State private var playing = false
    @State private var startDate = Date()
    @State private var remaining = BlitzView.duration
    @State private var reward: Int?
    @State private var flash: Bool?
    @State private var cardOffset: CGFloat = 0

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if let reward {
                results(reward)
            } else if playing {
                game
            } else {
                intro
            }
        }
        .onReceive(timer) { _ in
            guard playing else { return }
            let before = Int(remaining.rounded(.up))
            remaining = max(0, Self.duration - Date().timeIntervalSince(startDate))
            let after = Int(remaining.rounded(.up))
            if after != before && after <= 5 && after > 0 {
                Haptics.countdown()
                SoundFX.shared.play(.tap)
            }
            if remaining <= 0 { finish() }
        }
    }

    // MARK: Start

    private var intro: some View {
        VStack(spacing: 20) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer()
            }
            Spacer()
            MascotFigure(look: store.look, mood: .cheering, size: 170, growth: Mascot.growth(for: store.stage))
            Text("Blitzquiz")
                .font(.display(36))
                .foregroundStyle(Theme.ink)
            Text("45 Sekunden, so viele Aussagen wie möglich: wahr oder falsch? Jeder Treffer bringt einen Taler.")
                .font(.klecks(17, .medium))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            if store.d.blitzBest > 0 {
                Label("Rekord: \(store.d.blitzBest)", systemImage: "trophy.fill")
                    .font(.klecks(16, .heavy))
                    .foregroundStyle(Theme.goldDark)
            }
            Spacer()
            Button("Start") {
                Haptics.bump()
                SoundFX.shared.play(.pop)
                startDate = Date()
                remaining = Self.duration
                playing = true
            }
            .buttonStyle(PillButtonStyle(color: Theme.blue))
        }
        .padding(24)
    }

    // MARK: Spiel

    private var game: some View {
        let card = cards[index % cards.count]
        return VStack(spacing: 20) {
            HStack(spacing: 14) {
                Image(systemName: "timer")
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(remaining < 10 ? Theme.red : Theme.blue)
                InkProgress(value: remaining / Self.duration, color: remaining < 10 ? Theme.red : Theme.blue)
                Text("\(score)")
                    .font(.display(24))
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .frame(minWidth: 36, alignment: .trailing)
            }
            if streak >= 3 {
                Label("\(streak) in Folge", systemImage: "flame.fill")
                    .font(.klecks(15, .heavy))
                    .foregroundStyle(Theme.orange)
                    .transition(.scale.combined(with: .opacity))
            }
            Spacer()
            VStack(spacing: 14) {
                if let q = card.question {
                    Text(q)
                        .font(.klecks(17, .bold))
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                }
                Text(card.statement)
                    .font(.display(26))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
            }
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 220)
            .paperCard(tint: flash == nil ? .clear : (flash == true ? Theme.green.opacity(0.15) : Theme.red.opacity(0.15)),
                        stroke: flash == nil ? Theme.line : (flash == true ? Theme.green : Theme.red),
                        corner: 26)
            .offset(x: cardOffset)
            Spacer()
            HStack(spacing: 14) {
                blitzButton(false)
                blitzButton(true)
            }
        }
        .padding(24)
    }

    /// Neutrale Antwortkarten – kein Knopf ist hervorgehoben.
    private func blitzButton(_ value: Bool) -> some View {
        Button {
            answer(value)
        } label: {
            VStack(spacing: 6) {
                Image(systemName: value ? "checkmark" : "xmark")
                    .font(.system(size: 24, weight: .semibold))
                Text(value ? "Wahr" : "Falsch")
                    .font(.display(18))
            }
            .foregroundStyle(value ? Theme.greenText : Theme.redText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
        }
        .buttonStyle(CardButtonStyle())
    }

    private func answer(_ value: Bool) {
        let card = cards[index % cards.count]
        let right = value == card.isTrue
        if right {
            score += 1
            withAnimation(.spring(response: 0.3)) { streak += 1 }
            SoundFX.shared.play(.correct)
            if streak > 0 && streak % 5 == 0 { Haptics.combo(streak) } else { Haptics.pop() }
        } else {
            withAnimation { streak = 0 }
            SoundFX.shared.play(.wrong)
            Haptics.wrong()
            withAnimation(.spring(response: 0.12, dampingFraction: 0.2)) { cardOffset = 12 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) { cardOffset = 0 }
            }
        }
        flash = right
        index += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { flash = nil }
    }

    private func finish() {
        playing = false
        SoundFX.shared.play(.complete)
        Haptics.celebrate()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            reward = store.finishBlitz(score: score)
        }
    }

    // MARK: Ergebnis

    private func results(_ coins: Int) -> some View {
        VStack(spacing: 20) {
            Spacer()
            MascotFigure(look: store.look, mood: score >= 10 ? .cheering : .happy, size: 170, growth: Mascot.growth(for: store.stage))
            Text("\(score) Punkte")
                .font(.display(40))
                .foregroundStyle(Theme.ink)
            if score >= store.d.blitzBest && score > 0 {
                Label("Neuer Rekord!", systemImage: "trophy.fill")
                    .font(.klecks(18, .heavy))
                    .foregroundStyle(Theme.goldDark)
            }
            HStack(spacing: 18) {
                HStack(spacing: 6) {
                    CoinIcon(size: 26)
                    Text("+\(coins)")
                        .font(.display(22))
                        .foregroundStyle(Theme.goldDark)
                }
            }
            Text("\(store.d.mascotName) hatte richtig Spaß!")
                .font(.klecks(16, .semibold))
                .foregroundStyle(Theme.inkSoft)
            Spacer()
            Button("Fertig") { dismiss() }
                .buttonStyle(PillButtonStyle(color: Theme.blue))
        }
        .padding(24)
        .overlay { if score >= 10 { ConfettiView() } }
    }
}
