import SwiftUI

struct LessonRequest: Identifiable {
    let id = UUID()
    let topic: Topic
    let lesson: LessonRef
    let questions: [Question]

    var subject: Subject { Library.subject(of: topic) }
}

/// Startseite. Ein einziger hervorgehobener Knopf: „Weiterlernen“.
/// Alles andere sind schlichte Listenzeilen.
struct LearnView: View {
    @EnvironmentObject private var store: GameStore
    var openPet: () -> Void = {}

    @State private var path: [String] = []
    @State private var activeLesson: LessonRequest?
    @State private var showChest = false

    private var subject: Subject { Library.subject(store.d.selectedSubject) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    Picker("Fach", selection: Binding(get: { store.d.selectedSubject }, set: { id in
                        Haptics.select()
                        store.selectSubject(id)
                    })) {
                        ForEach(Library.subjects) { s in Text(s.title).tag(s.id) }
                    }
                    .pickerStyle(.segmented)

                    continueCard

                    if !store.d.chests.isEmpty {
                        Button {
                            Haptics.bump()
                            showChest = true
                        } label: {
                            HStack(spacing: 12) {
                                ChestIcon(kind: store.d.chests[0], size: 36)
                                Text(store.d.chests.count == 1 ? "Eine Truhe wartet auf dich" : "\(store.d.chests.count) Truhen warten auf dich")
                                    .font(.klecks(15, .medium))
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Theme.inkSoft)
                            }
                            .padding(12)
                        }
                        .buttonStyle(CardButtonStyle())
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Alle Themen")
                            .font(.display(20))
                            .foregroundStyle(Theme.ink)
                        VStack(spacing: 0) {
                            ForEach(Array(subject.topics.enumerated()), id: \.element.id) { pair in
                                NavigationLink(value: pair.element.id) {
                                    TopicRow(topic: pair.element, color: subject.color)
                                }
                                .buttonStyle(RowButtonStyle())
                                if pair.offset < subject.topics.count - 1 {
                                    Divider().padding(.leading, 64)
                                }
                            }
                        }
                        .paperCard()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
            .background(Theme.bg)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { topicID in
                if let topic = Library.topic(topicID) {
                    TopicDetailView(topic: topic) { lesson in start(lesson, in: topic) }
                }
            }
        }
        .fullScreenCover(item: $activeLesson) { request in
            LessonView(request: request).environmentObject(store)
        }
        .fullScreenCover(isPresented: $showChest) {
            ChestOpeningView().environmentObject(store)
        }
    }

    private func start(_ lesson: LessonRef, in topic: Topic) {
        Haptics.bump()
        SoundFX.shared.play(.pop)
        activeLesson = LessonRequest(topic: topic, lesson: lesson, questions: store.buildLesson(lesson, in: topic))
    }

    // MARK: Kopf – nur Anzeige, nichts zum Antippen

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Lernen")
                .font(.display(34))
                .foregroundStyle(Theme.ink)
            Spacer()
            Label("\(store.streak)", systemImage: "flame.fill")
                .foregroundStyle(store.didLearnToday ? Theme.history : Theme.inkSoft)
                .accessibilityLabel("Serie: \(store.streak) Tage")
                .font(.klecks(15, .semibold))
                .monospacedDigit()
        }
    }

    // MARK: Weiterlernen

    @ViewBuilder
    private var continueCard: some View {
        if let rec = store.recommendedLesson(in: subject) {
            continueContent(topic: rec.0, lesson: rec.1)
        } else {
            HStack(spacing: 14) {
                MascotFigure(look: store.look, mood: .cheering, size: 70)
                Text("Alles in \(subject.title) geschafft! Wähle unten ein Thema zum Wiederholen.")
                    .font(.klecks(15, .medium))
                    .foregroundStyle(Theme.ink)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paperCard()
        }
    }

    private func continueContent(topic: Topic, lesson: LessonRef) -> some View {
        let goal = store.d.dailyGoal
        let xp = store.xpToday
        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Button(action: openPet) {
                    MascotFigure(look: store.look, mood: store.d.sleeping ? .sleeping : .happy, size: 72, growth: 0.95)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Zu \(store.d.mascotName)")
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.progress(of: topic).done == 0 ? "Als Nächstes" : "Weiter mit")
                        .font(.klecks(13, .medium))
                        .foregroundStyle(Theme.inkSoft)
                    Text(topic.title)
                        .font(.display(22))
                        .foregroundStyle(Theme.ink)
                    Text(lesson.title)
                        .font(.klecks(15, .regular))
                        .foregroundStyle(Theme.inkSoft)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 6) {
                InkProgress(value: Double(xp) / Double(max(goal, 1)), color: xp >= goal ? Theme.mint : subject.color, height: 5)
                Text(xp >= goal ? "Tagesziel erreicht – stark!" : "Heute \(min(xp, goal)) von \(goal) Wissenspunkten")
                    .font(.klecks(12, .medium))
                    .foregroundStyle(Theme.inkSoft)
            }
            Button("Weiterlernen") { start(lesson, in: topic) }
                .buttonStyle(PillButtonStyle(color: subject.color))
        }
        .padding(18)
        .paperCard(corner: 24)
    }
}

/// Schlichte Zeile ohne Hervorhebung, nur leichtes Abdunkeln beim Drücken.
struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Theme.card : Color.clear)
            .contentShape(Rectangle())
            .onChange(of: configuration.isPressed) { _, down in
                if down { Haptics.press() }
            }
    }
}

struct TopicRow: View {
    @EnvironmentObject private var store: GameStore
    let topic: Topic
    let color: Color

    var body: some View {
        let p = store.progress(of: topic)
        HStack(spacing: 14) {
            TopicEmblem(icon: topic.icon, color: color, progress: Double(p.done) / Double(max(p.total, 1)), size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(topic.title)
                    .font(.klecks(16, .semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text(topic.subtitle)
                    .font(.klecks(13, .regular))
                    .foregroundStyle(Theme.inkSoft)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if p.done == p.total {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(color)
            } else if p.done > 0 {
                Text("\(p.done)/\(p.total)")
                    .font(.klecks(13, .medium))
                    .foregroundStyle(Theme.inkSoft)
                    .monospacedDigit()
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.lockedDark)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

/// Rundes Siegel mit Fortschrittsring.
struct TopicEmblem: View {
    let icon: String
    let color: Color
    let progress: Double
    var size: CGFloat = 58

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.12))
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: max(2, size * 0.05), lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(1)
            Image(systemName: icon)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(color)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Thema

/// Ein Thema: Überblick, Lektionsliste, ein Startknopf unten.
struct TopicDetailView: View {
    @EnvironmentObject private var store: GameStore
    let topic: Topic
    let onStart: (LessonRef) -> Void

    private var subject: Subject { Library.subject(of: topic) }

    private var primaryLesson: LessonRef {
        store.nextLesson(in: topic) ?? topic.lessons.first { $0.kind == .mix } ?? topic.lessons[0]
    }

    var body: some View {
        let p = store.progress(of: topic)
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 16) {
                    TopicEmblem(icon: topic.icon, color: subject.color, progress: Double(p.done) / Double(max(p.total, 1)), size: 68)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(topic.title)
                            .font(.display(26))
                            .foregroundStyle(Theme.ink)
                        Text(topic.subtitle)
                            .font(.klecks(15, .regular))
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
                VStack(spacing: 0) {
                    ForEach(Array(topic.lessons.enumerated()), id: \.element.id) { pair in
                        Button { onStart(pair.element) } label: {
                            LessonRow(lesson: pair.element, index: pair.offset + 1, color: subject.color,
                                      isNext: pair.element.id == primaryLesson.id && p.done < p.total)
                        }
                        .buttonStyle(RowButtonStyle())
                        if pair.offset < topic.lessons.count - 1 {
                            Divider().padding(.leading, 62)
                        }
                    }
                }
                .paperCard()
                Text(p.done == p.total
                     ? "Alles geschafft. Wiederholen lohnt sich – die App fragt vor allem, was noch nicht sitzt."
                     : "Du kannst jede Lektion direkt antippen. Der Knopf unten startet die nächste.")
                    .font(.klecks(13, .regular))
                    .foregroundStyle(Theme.inkSoft)
            }
            .padding(18)
        }
        .background(Theme.bg)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button(p.done == p.total ? "Wiederholen" : "\(primaryLesson.title) starten") { onStart(primaryLesson) }
                .buttonStyle(PillButtonStyle(color: subject.color))
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Theme.bg.opacity(0.95))
        }
    }
}

struct LessonRow: View {
    @EnvironmentObject private var store: GameStore
    let lesson: LessonRef
    let index: Int
    let color: Color
    var isNext = false

    private var detail: String {
        switch lesson.kind {
        case .learn: return "Lernkarte und 5 Fragen"
        case .mix: return "6 Fragen aus dem ganzen Thema"
        case .test: return "8 Fragen · bringt eine Truhe"
        }
    }

    var body: some View {
        let done = store.isDone(lesson)
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(done ? color : (isNext ? color.opacity(0.15) : Theme.card))
                if done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Text("\(index)")
                        .font(.display(15, .semibold))
                        .foregroundStyle(isNext ? color : Theme.inkSoft)
                }
            }
            .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title)
                    .font(.klecks(16, isNext ? .semibold : .regular))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text(detail)
                    .font(.klecks(12, .regular))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}
