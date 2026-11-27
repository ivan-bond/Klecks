import SwiftUI

struct LessonView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    let request: LessonRequest
    private let total: Int

    @State private var queue: [LessonItem]
    @State private var index = 0
    @State private var correctCount = 0
    @State private var mistakes = 0
    @State private var combo = 0
    @State private var bestCombo = 0
    @State private var result: Bool?
    @State private var checked = false
    @State private var lastCorrect = false
    @State private var praise = ""
    @State private var showQuit = false
    @State private var comboBanner: Int?
    @State private var outcome: LessonOutcome?
    @State private var start = Date()

    private static let praises = ["Richtig!", "Genau!", "Stark!", "Sitzt!", "Prima!", "Bestens!", "Treffer!"]
    private static let comforts = ["Nicht ganz", "Knapp daneben", "Fast!", "Gleich nochmal"]

    init(request: LessonRequest) {
        self.request = request
        let items = request.questions.map { LessonItem(q: $0) }
        _queue = State(initialValue: items)
        total = max(items.filter { !$0.q.isReading }.count, 1)
    }

    private var color: Color { request.subject.color }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if let outcome {
                LessonResultView(outcome: outcome, color: color) { dismiss() }
                    .transition(.opacity)
            } else if queue.isEmpty {
                Text("Keine Fragen gefunden.")
                    .font(.klecks(17))
                    .onTapGesture { dismiss() }
            } else {
                lesson
            }
        }
        .alert("Lektion beenden?", isPresented: $showQuit) {
            Button("Weiterlernen", role: .cancel) {}
            Button("Beenden", role: .destructive) { dismiss() }
        } message: {
            Text("Dein Fortschritt in dieser Lektion geht verloren.")
        }
    }

    private var lesson: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                questionView(queue[index])
                    .id(queue[index].id)
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .scrollBounceBehavior(.basedOnSize)
            bottomBar
        }
        .overlay {
            if let n = comboBanner {
                ComboBanner(count: n)
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            HStack(spacing: 14) {
                Button {
                    showQuit = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Theme.card))
                }
                .accessibilityLabel("Lektion beenden")
                InkProgress(value: Double(correctCount) / Double(total), color: combo >= 3 ? Theme.history : color)
            }
            Text("\(request.topic.title) · \(request.lesson.title)")
                .font(.klecks(12, .medium))
                .foregroundStyle(Theme.inkSoft)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 48)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func questionView(_ item: LessonItem) -> some View {
        switch item.q.kind {
        case let .choice(prompt, options, answer):
            ChoiceQuestionView(prompt: prompt, options: options, answer: answer, locked: checked, result: $result)
        case let .truth(statement, answer):
            TruthQuestionView(statement: statement, answer: answer, locked: checked, result: $result)
        case let .gap(sentence, bank, answer):
            GapQuestionView(sentence: sentence, bank: bank, answer: answer, locked: checked, result: $result)
        case let .match(prompt, pairs):
            MatchQuestionView(prompt: prompt, pairs: pairs, locked: checked, result: $result)
        case let .order(prompt, items):
            OrderQuestionView(prompt: prompt, items: items, locked: checked, result: $result)
        case let .mapCountry(prompt, region, answer):
            MapCountryQuestionView(prompt: prompt, region: region, answer: answer, locked: checked, result: $result)
        case let .mapCity(prompt, region, cities, answer):
            MapCityQuestionView(prompt: prompt, region: region, cities: cities, answer: answer, locked: checked, result: $result)
        case let .mapIdentify(prompt, region, country, options):
            MapIdentifyQuestionView(prompt: prompt, region: region, country: country, options: options, locked: checked, result: $result)
        case let .reading(card):
            ReadingCardView(card: card, color: color)
        }
    }

    private var bottomBar: some View {
        let item = queue[index]
        return VStack(alignment: .leading, spacing: 14) {
            if item.q.isReading {
                Button("Verstanden") {
                    Haptics.bump()
                    SoundFX.shared.play(.pop)
                    advance()
                }
                .buttonStyle(PillButtonStyle(color: color))
            } else {
                if checked {
                    FeedbackPanel(correct: lastCorrect, title: praise, question: item.q)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                Button(checked ? "Weiter" : "Prüfen") {
                    if checked { advance() } else { check() }
                }
                .buttonStyle(PillButtonStyle(color: checked ? (lastCorrect ? Theme.mint : Theme.coral) : Theme.accent))
                .disabled(!checked && result == nil)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                .fill(checked ? (lastCorrect ? Theme.greenSoft : Theme.redSoft) : Theme.surface)
                .shadow(color: Color.black.opacity(0.06), radius: 12, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: checked)
    }

    // MARK: Ablauf

    private func check() {
        guard let r = result else { return }
        let q = queue[index].q
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            checked = true
            lastCorrect = r
        }
        store.record(q, correct: r)
        if r {
            praise = Self.praises.randomElement() ?? "Richtig!"
            correctCount += 1
            combo += 1
            bestCombo = max(bestCombo, combo)
            SoundFX.shared.play(.correct)
            if [3, 5, 8, 12].contains(combo) {
                showCombo(combo)
                Haptics.combo(combo)
            } else {
                Haptics.correct()
            }
        } else {
            praise = Self.comforts.randomElement() ?? "Nicht ganz"
            mistakes += 1
            combo = 0
            queue.append(LessonItem(q: q))
            SoundFX.shared.play(.wrong)
            Haptics.wrong()
        }
    }

    private func advance() {
        if index + 1 < queue.count {
            withAnimation(.easeInOut(duration: 0.28)) {
                index += 1
                result = nil
                checked = false
            }
        } else {
            finish()
        }
    }

    private func finish() {
        let seconds = Int(Date().timeIntervalSince(start))
        let o = store.finishLesson(request.lesson, in: request.topic, mistakes: mistakes,
                                   total: request.questions.filter { !$0.isReading }.count,
                                   seconds: seconds, bestCombo: bestCombo)
        SoundFX.shared.play(.complete)
        withAnimation(.easeInOut(duration: 0.3)) { outcome = o }
    }

    private func showCombo(_ n: Int) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { comboBanner = n }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            withAnimation(.easeOut(duration: 0.25)) {
                if comboBanner == n { comboBanner = nil }
            }
        }
    }
}

// MARK: - Rückmeldung

struct FeedbackPanel: View {
    let correct: Bool
    let title: String
    let question: Question

    var body: some View {
        let tint = correct ? Theme.greenText : Theme.redText
        HStack(alignment: .top, spacing: 14) {
            StampBadge(icon: correct ? "checkmark" : "xmark", color: tint, size: 50)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.display(22))
                    .foregroundStyle(tint)
                if !correct {
                    Text("Richtig: \(question.correctAnswerText)")
                        .font(.klecks(15, .semibold))
                        .foregroundStyle(tint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(question.explain)
                    .font(.klecks(15, .regular))
                    .foregroundStyle(Theme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct ComboBanner: View {
    let count: Int

    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.display(54, .heavy))
            Text("richtig in Folge")
                .font(.klecks(15, .semibold))
        }
        .foregroundStyle(Theme.history)
        .padding(.horizontal, 28)
        .padding(.vertical, 18)
        .background(Circle().fill(Theme.surface).frame(width: 170, height: 170).shadow(color: Theme.history.opacity(0.25), radius: 20))
        .overlay(Circle().strokeBorder(Theme.history, style: StrokeStyle(lineWidth: 3, dash: [6, 5])).frame(width: 158, height: 158))
        .rotationEffect(.degrees(-8))
        .allowsHitTesting(false)
    }
}
