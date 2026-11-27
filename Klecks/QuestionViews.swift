import SwiftUI

// MARK: - Gemeinsame Teile

/// Klecks stellt die Frage in einer Sprechblase.
struct QuestionHeader: View {
    @EnvironmentObject private var store: GameStore
    let label: String
    let prompt: String
    var color: Color = Theme.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(label.uppercased())
                .font(.klecks(12, .semibold))
                .kerning(0.6)
                .foregroundStyle(color)
            HStack(alignment: .center, spacing: 14) {
                MascotFigure(look: store.look, mood: .happy, size: 78, animated: true)
                SpeechBubble {
                    Text(prompt)
                        .font(.display(19, .semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

enum TileState { case idle, selected, correct, wrong, dimmed }

extension TileState {
    var stroke: Color {
        switch self {
        case .idle, .dimmed: return Theme.line
        case .selected: return Theme.accent
        case .correct: return Theme.mint
        case .wrong: return Theme.coral
        }
    }

    var tint: Color {
        switch self {
        case .idle, .dimmed: return .clear
        case .selected: return Theme.accent.opacity(0.08)
        case .correct: return Theme.mint.opacity(0.1)
        case .wrong: return Theme.coral.opacity(0.1)
        }
    }

    var text: Color {
        switch self {
        case .idle, .dimmed: return Theme.ink
        case .selected: return Theme.accent
        case .correct: return Theme.greenText
        case .wrong: return Theme.redText
        }
    }
}

struct AnswerTile: View {
    let text: String
    let state: TileState
    var centered = false
    var badge: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let badge {
                    Text(badge)
                        .font(.display(15, .semibold))
                        .foregroundStyle(state == .idle || state == .dimmed ? Theme.inkSoft : .white)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(state == .idle || state == .dimmed ? Theme.card : state.stroke))
                }
                Text(text)
                    .font(.klecks(16, .medium))
                    .foregroundStyle(state.text)
                    .multilineTextAlignment(centered ? .center : .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardButtonStyle(tint: state.tint, stroke: state.stroke))
        .opacity(state == .dimmed ? 0.45 : 1)
        .animation(.easeOut(duration: 0.15), value: state)
    }
}

// MARK: - Multiple Choice

struct ChoiceQuestionView: View {
    let prompt: String
    let options: [String]
    let answer: Int
    let locked: Bool
    @Binding var result: Bool?

    @State private var order: [Int]
    @State private var selected: Int?

    init(prompt: String, options: [String], answer: Int, locked: Bool, result: Binding<Bool?>) {
        self.prompt = prompt
        self.options = options
        self.answer = answer
        self.locked = locked
        _result = result
        _order = State(initialValue: Array(options.indices).shuffled())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            QuestionHeader(label: "Wähle die richtige Antwort", prompt: prompt, color: Theme.accent)
            VStack(spacing: 12) {
                ForEach(Array(order.enumerated()), id: \.element) { pair in
                    let i = pair.element
                    AnswerTile(text: options[i], state: state(for: i), badge: ["A", "B", "C", "D", "E"][min(pair.offset, 4)]) {
                        guard !locked else { return }
                        Haptics.select()
                        SoundFX.shared.play(.tap)
                        selected = i
                        result = i == answer
                    }
                }
            }
        }
    }

    private func state(for i: Int) -> TileState {
        if locked {
            if i == answer { return .correct }
            if i == selected { return .wrong }
            return .dimmed
        }
        return i == selected ? .selected : .idle
    }
}

// MARK: - Wahr / Falsch

struct TruthQuestionView: View {
    let statement: String
    let answer: Bool
    let locked: Bool
    @Binding var result: Bool?
    @State private var selected: Bool?

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            QuestionHeader(label: "Stimmt das?", prompt: statement, color: Theme.geography)
            HStack(spacing: 14) {
                tile(value: true, label: "Wahr", icon: "checkmark")
                tile(value: false, label: "Falsch", icon: "xmark")
            }
        }
    }

    private func tile(value: Bool, label: String, icon: String) -> some View {
        let state: TileState = {
            if locked {
                if value == answer { return .correct }
                if value == selected { return .wrong }
                return .dimmed
            }
            return value == selected ? .selected : .idle
        }()
        return Button {
            guard !locked else { return }
            Haptics.select()
            SoundFX.shared.play(.tap)
            selected = value
            result = value == answer
        } label: {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 30, weight: .semibold))
                Text(label)
                    .font(.display(19))
            }
            .foregroundStyle(state == .idle ? (value ? Theme.mint : Theme.coral) : state.text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardButtonStyle(tint: state.tint, stroke: state.stroke))
        .opacity(state == .dimmed ? 0.45 : 1)
    }
}

// MARK: - Lückentext

struct GapQuestionView: View {
    let sentence: String
    let bank: [String]
    let answer: String
    let locked: Bool
    @Binding var result: Bool?

    @State private var words: [String]
    @State private var filled: String?

    init(sentence: String, bank: [String], answer: String, locked: Bool, result: Binding<Bool?>) {
        self.sentence = sentence
        self.bank = bank
        self.answer = answer
        self.locked = locked
        _result = result
        _words = State(initialValue: bank.shuffled())
    }

    private var slotColor: Color {
        guard let filled else { return Theme.inkSoft }
        if locked { return filled == answer ? Theme.greenText : Theme.redText }
        return Theme.accent
    }

    private var sentenceText: Text {
        let parts = sentence.components(separatedBy: "___")
        let before = parts.first ?? ""
        let after = parts.count > 1 ? parts[1] : ""
        let slot = Text(filled.map { " \($0) " } ?? " ________ ")
            .foregroundColor(slotColor)
            .fontWeight(.semibold)
            .underline(true, color: slotColor)
        return Text(before) + slot + Text(after)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("ERGÄNZE DIE LÜCKE")
                .font(.klecks(12, .semibold))
                .kerning(0.6)
                .foregroundStyle(Theme.plum)
            Button {
                guard !locked, filled != nil else { return }
                Haptics.tap()
                filled = nil
                result = nil
            } label: {
                sentenceText
                    .font(.display(22, .medium))
                    .foregroundColor(Theme.ink)
                    .lineSpacing(6)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
            }
            .buttonStyle(.plain)
            .paperCard()

            FlowLayout(spacing: 10) {
                ForEach(words, id: \.self) { word in
                    let used = word == filled
                    Button {
                        guard !locked, !used else { return }
                        Haptics.select()
                        SoundFX.shared.play(.tap)
                        filled = word
                        result = word == answer
                    } label: {
                        Text(word)
                            .font(.klecks(16, .medium))
                            .foregroundStyle(used ? Color.clear : Theme.ink)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(CardButtonStyle(tint: used ? Theme.card : .clear, stroke: Theme.line, corner: 22))
                    .disabled(locked)
                }
            }
            Text("Tippe auf ein Wort. Zum Ändern auf den Satz tippen.")
                .font(.klecks(13, .medium))
                .foregroundStyle(Theme.inkSoft)
        }
    }
}

// MARK: - Paare finden

struct MatchQuestionView: View {
    let prompt: String
    let pairs: [(String, String)]
    let locked: Bool
    @Binding var result: Bool?

    @State private var lefts: [String]
    @State private var rights: [String]
    @State private var selectedLeft: String?
    @State private var selectedRight: String?
    @State private var matchedLeft: Set<String> = []
    @State private var matchedRight: Set<String> = []
    @State private var wrongLeft: String?
    @State private var wrongRight: String?

    init(prompt: String, pairs: [(String, String)], locked: Bool, result: Binding<Bool?>) {
        self.prompt = prompt
        self.pairs = pairs
        self.locked = locked
        _result = result
        _lefts = State(initialValue: pairs.map { $0.0 }.shuffled())
        _rights = State(initialValue: pairs.map { $0.1 }.shuffled())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("FINDE DIE PAARE")
                .font(.klecks(12, .semibold))
                .kerning(0.6)
                .foregroundStyle(Theme.history)
            Text(prompt)
                .font(.display(24))
                .foregroundStyle(Theme.ink)
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 12) {
                    ForEach(lefts, id: \.self) { l in
                        AnswerTile(text: l, state: leftState(l), centered: true) { tapLeft(l) }
                    }
                }
                VStack(spacing: 12) {
                    ForEach(rights, id: \.self) { r in
                        AnswerTile(text: r, state: rightState(r), centered: true) { tapRight(r) }
                    }
                }
            }
        }
    }

    private func leftState(_ l: String) -> TileState {
        if matchedLeft.contains(l) { return .correct }
        if wrongLeft == l { return .wrong }
        return selectedLeft == l ? .selected : .idle
    }

    private func rightState(_ r: String) -> TileState {
        if matchedRight.contains(r) { return .correct }
        if wrongRight == r { return .wrong }
        return selectedRight == r ? .selected : .idle
    }

    private func tapLeft(_ l: String) {
        guard !locked, !matchedLeft.contains(l) else { return }
        Haptics.tap()
        selectedLeft = selectedLeft == l ? nil : l
        tryMatch()
    }

    private func tapRight(_ r: String) {
        guard !locked, !matchedRight.contains(r) else { return }
        Haptics.tap()
        selectedRight = selectedRight == r ? nil : r
        tryMatch()
    }

    private func tryMatch() {
        guard let l = selectedLeft, let r = selectedRight else { return }
        if pairs.contains(where: { $0.0 == l && $0.1 == r }) {
            SoundFX.shared.play(.pop)
            Haptics.pair()
            matchedLeft.insert(l)
            matchedRight.insert(r)
            if matchedLeft.count == pairs.count { result = true }
        } else {
            Haptics.wrong()
            wrongLeft = l
            wrongRight = r
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                wrongLeft = nil
                wrongRight = nil
            }
        }
        selectedLeft = nil
        selectedRight = nil
    }
}

// MARK: - Reihenfolge

struct OrderQuestionView: View {
    let prompt: String
    let items: [String]
    let locked: Bool
    @Binding var result: Bool?

    @State private var pool: [String]
    @State private var placed: [String] = []

    init(prompt: String, items: [String], locked: Bool, result: Binding<Bool?>) {
        self.prompt = prompt
        self.items = items
        self.locked = locked
        _result = result
        var shuffled = items.shuffled()
        if shuffled == items && items.count > 1 { shuffled.swapAt(0, 1) }
        _pool = State(initialValue: shuffled)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("BRING ES IN DIE RICHTIGE REIHENFOLGE")
                .font(.klecks(12, .semibold))
                .kerning(0.6)
                .foregroundStyle(Theme.rose)
            Text(prompt)
                .font(.display(22))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(0..<items.count, id: \.self) { i in
                    if i < placed.count {
                        let word = placed[i]
                        AnswerTile(text: word, state: placedState(i), badge: "\(i + 1)") {
                            guard !locked else { return }
                            Haptics.tick()
                            placed.remove(at: i)
                            update()
                        }
                    } else {
                        HStack(spacing: 12) {
                            Text("\(i + 1)")
                                .font(.display(15, .semibold))
                                .foregroundStyle(Theme.inkSoft)
                                .frame(width: 30, height: 30)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Theme.lockedDark, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                        )
                    }
                }
            }

            if !pool.filter({ !placed.contains($0) }).isEmpty {
                Text("Antippen zum Einordnen")
                    .font(.klecks(13, .bold))
                    .foregroundStyle(Theme.inkSoft)
                VStack(spacing: 10) {
                    ForEach(pool.filter { !placed.contains($0) }, id: \.self) { word in
                        AnswerTile(text: word, state: .idle) {
                            guard !locked else { return }
                            Haptics.tick()
                            SoundFX.shared.play(.tap)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { placed.append(word) }
                            update()
                        }
                    }
                }
            }
        }
    }

    private func placedState(_ i: Int) -> TileState {
        guard locked else { return .selected }
        return placed[i] == items[i] ? .correct : .wrong
    }

    private func update() {
        result = placed.count == items.count ? (placed == items) : nil
    }
}
