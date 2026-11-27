import SwiftUI
import UserNotifications

/// Lernkartei-Eintrag pro Frage.
struct QStat: Codable {
    var box = 0            // 0 = falsch/neu, 1…5 = immer seltener wiederholen
    var seen = Date()
    var correct = 0
    var wrong = 0
}

/// Alles, was gespeichert wird. Liegt als JSON in den UserDefaults.
struct SaveData: Codable {
    var onboarded = false
    var xp = 0
    var coins = 60
    var streak = 0
    var bestStreak = 0
    var lastActiveDay: String? = nil
    var streakFreezes = 0
    var xpToday = 0
    var xpDay: String? = nil
    var dailyGoal = 20
    var goalChestDay: String? = nil
    var history: [String: Int] = [:]
    var completed: Set<String> = []
    var lessonsDone = 0
    var perfectLessons = 0
    var selectedSubject = "geschichte"
    var firstDay = Date()
    var qStats: [String: QStat] = [:]

    // Truhen
    var chests: [ChestKind] = []
    var chestsAwarded: Set<String> = []
    var chestsOpened = 0

    // Maskottchen
    var mascotName = "Klecks"
    var hunger = 80.0
    var fun = 80.0
    var energy = 85.0
    var clean = 90.0
    var needsUpdated = Date()
    var sleeping = false
    var sleepUntil: Date? = nil
    var sleepReason: String? = nil       // "manual", "tired", "night"
    var nightMode = true
    var bedHour = 22
    var wakeHour = 7
    var nightOverrideUntil: Date? = nil
    var food: [String: Int] = ["karotte": 2, "kakao": 1]
    var owned: Set<String> = []
    var equipped: [String: String] = [:]
    var roomHidden: Set<String> = []
    var timesFed = 0
    var timesBathed = 0
    var blitzBest = 0
    var achievements: Set<String> = []

    // Einstellungen
    var soundOn = true
    var hapticsOn = true
    var reminderOn = false
    var petNotifications = false
}

extension SaveData {
    /// Tolerantes Laden: Felder, die in alten Spielständen fehlen, bekommen ihren Standardwert.
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func v<T: Decodable>(_ key: CodingKeys, _ fallback: T) -> T {
            (try? c.decodeIfPresent(T.self, forKey: key)) ?? fallback
        }
        onboarded = v(.onboarded, onboarded); xp = v(.xp, xp); coins = v(.coins, coins)
        streak = v(.streak, streak); bestStreak = v(.bestStreak, bestStreak)
        lastActiveDay = v(.lastActiveDay, lastActiveDay); streakFreezes = v(.streakFreezes, streakFreezes)
        xpToday = v(.xpToday, xpToday); xpDay = v(.xpDay, xpDay); dailyGoal = v(.dailyGoal, dailyGoal)
        goalChestDay = v(.goalChestDay, goalChestDay); history = v(.history, history)
        completed = v(.completed, completed); lessonsDone = v(.lessonsDone, lessonsDone)
        perfectLessons = v(.perfectLessons, perfectLessons); selectedSubject = v(.selectedSubject, selectedSubject)
        firstDay = v(.firstDay, firstDay); qStats = v(.qStats, qStats)
        chests = v(.chests, chests); chestsAwarded = v(.chestsAwarded, chestsAwarded); chestsOpened = v(.chestsOpened, chestsOpened)
        mascotName = v(.mascotName, mascotName); hunger = v(.hunger, hunger); fun = v(.fun, fun)
        energy = v(.energy, energy); clean = v(.clean, clean); needsUpdated = v(.needsUpdated, needsUpdated)
        sleeping = v(.sleeping, sleeping); sleepUntil = v(.sleepUntil, sleepUntil); sleepReason = v(.sleepReason, sleepReason)
        nightMode = v(.nightMode, nightMode); bedHour = v(.bedHour, bedHour); wakeHour = v(.wakeHour, wakeHour)
        nightOverrideUntil = v(.nightOverrideUntil, nightOverrideUntil)
        food = v(.food, food); owned = v(.owned, owned); equipped = v(.equipped, equipped); roomHidden = v(.roomHidden, roomHidden)
        timesFed = v(.timesFed, timesFed); timesBathed = v(.timesBathed, timesBathed); blitzBest = v(.blitzBest, blitzBest)
        achievements = v(.achievements, achievements)
        soundOn = v(.soundOn, soundOn); hapticsOn = v(.hapticsOn, hapticsOn)
        reminderOn = v(.reminderOn, reminderOn); petNotifications = v(.petNotifications, petNotifications)
    }
}

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
}

struct LessonOutcome {
    let xp: Int
    let coins: Int
    let accuracy: Int
    let perfect: Bool
    let seconds: Int
    let newStage: MascotStage?
    let unlocked: [Item]
    let chest: ChestKind?
}

enum FeedResult { case fed, full, empty, asleep }

@MainActor
final class GameStore: ObservableObject {
    @Published private(set) var d: SaveData
    @Published var toast: Toast?

    static let saveKey = "klecks.save.v1"
    static let freezeCost = 150
    static let maxFreezes = 2
    /// Wiederholungsabstände der Lernkartei in Tagen (Index = Fach).
    static let boxDays: [Double] = [0, 1, 3, 7, 16, 40]

    // Bedürfnisse pro Stunde
    static let energyDrain = 2.5
    static let energyGain = 25.0
    static let tiredLevel = 8.0

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.saveKey),
           let saved = try? JSONDecoder().decode(SaveData.self, from: data) {
            d = saved
        } else {
            d = SaveData()
        }
        SoundFX.shared.enabled = d.soundOn
        Haptics.enabled = d.hapticsOn
        tick()
        Task.detached(priority: .utility) { _ = WorldMap.countries.count }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(d) {
            UserDefaults.standard.set(data, forKey: Self.saveKey)
        }
    }

    private func update(_ change: (inout SaveData) -> Void) {
        var copy = d
        change(&copy)
        d = copy
        save()
    }

    // MARK: Datum

    static func dayKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    static func dayKey(daysAgo n: Int) -> String {
        dayKey(Calendar.current.date(byAdding: .day, value: -n, to: Date()) ?? Date())
    }

    var today: String { Self.dayKey(Date()) }

    // MARK: Abgeleitete Werte

    var stage: MascotStage { Mascot.stage(for: d.lessonsDone) }
    var nextStage: MascotStage? { Mascot.next(after: stage) }
    var xpToday: Int { d.xpDay == today ? d.xpToday : 0 }
    var didLearnToday: Bool { d.lastActiveDay == today }

    var streak: Int {
        guard let last = d.lastActiveDay else { return 0 }
        if last == today || last == Self.dayKey(daysAgo: 1) { return d.streak }
        if d.streakFreezes > 0 && last == Self.dayKey(daysAgo: 2) { return d.streak }
        return 0
    }

    var mood: Double { (d.hunger + d.fun + d.energy + d.clean) / 4 }

    var mascotMood: MascotMood {
        if d.sleeping { return .sleeping }
        if mood >= 60 { return .happy }
        if mood >= 30 { return .ok }
        return .sad
    }

    var needsAttention: Bool { !d.sleeping && min(d.hunger, d.fun, d.energy, d.clean) < 30 }

    var look: MascotLook {
        MascotLook(skin: d.equipped[Slot.skin.rawValue],
                   head: d.equipped[Slot.head.rawValue],
                   face: d.equipped[Slot.face.rawValue],
                   neck: d.equipped[Slot.neck.rawValue],
                   back: d.equipped[Slot.back.rawValue],
                   aura: d.equipped[Slot.aura.rawValue],
                   dirt: max(0, (55 - d.clean) / 55))
    }

    var visibleRoom: Set<String> {
        Set(Catalog.items.filter { $0.slot == .room && has($0) && !d.roomHidden.contains($0.id) }.map(\.id))
    }

    func has(_ item: Item) -> Bool {
        if let u = item.unlockAt { return d.lessonsDone >= u }
        return d.owned.contains(item.id)
    }

    func isEquipped(_ item: Item) -> Bool {
        if item.slot == .room { return has(item) && !d.roomHidden.contains(item.id) }
        return d.equipped[item.slot.rawValue] == item.id
    }

    // MARK: Themen & Fortschritt

    func isDone(_ lesson: LessonRef) -> Bool { d.completed.contains(lesson.id) }

    func progress(of topic: Topic) -> (done: Int, total: Int) {
        let lessons = topic.lessons
        return (lessons.filter { d.completed.contains($0.id) }.count, lessons.count)
    }

    func progress(of subject: Subject) -> (done: Int, total: Int) {
        subject.topics.reduce((0, 0)) { acc, t in
            let p = progress(of: t)
            return (acc.0 + p.done, acc.1 + p.total)
        }
    }

    /// Wie gut sitzt das Wissen eines Themas? 0…1 nach Lernkartei-Fächern.
    func mastery(of topic: Topic) -> Double {
        let qs = topic.questions
        guard !qs.isEmpty else { return 0 }
        let sum = qs.reduce(0.0) { acc, q in acc + Double(min(d.qStats[q.id]?.box ?? 0, 4)) / 4 }
        return sum / Double(qs.count)
    }

    func nextLesson(in topic: Topic) -> LessonRef? {
        topic.lessons.first { !d.completed.contains($0.id) }
    }

    /// Empfehlung: das erste angefangene, sonst das erste offene Thema im gewählten Fach.
    func recommendedLesson(in subject: Subject) -> (Topic, LessonRef)? {
        let started = subject.topics.first { t in
            let p = progress(of: t)
            return p.done > 0 && p.done < p.total
        }
        let topic = started ?? subject.topics.first { progress(of: $0).done < $0.lessons.count }
        guard let topic, let lesson = nextLesson(in: topic) else { return nil }
        return (topic, lesson)
    }

    // MARK: Lernkartei

    private func priority(_ q: Question, now: Date) -> Double {
        let jitter = Double.random(in: 0..<1)
        guard let s = d.qStats[q.id] else { return 1_000 + jitter }          // neu
        if s.box == 0 { return 3_000 + jitter }                              // zuletzt falsch
        let due = s.seen.addingTimeInterval(Self.boxDays[min(s.box, 5)] * 86_400)
        if due <= now { return 2_000 + now.timeIntervalSince(due) / 86_400 + jitter } // fällig
        return -due.timeIntervalSince(now) / 3_600 + jitter                  // noch nicht fällig
    }

    /// Stellt eine Lektion zusammen. Fällige und falsch beantwortete Fragen kommen zuerst,
    /// sicher gewusste erst nach Tagen bis Wochen wieder.
    func buildLesson(_ lesson: LessonRef, in topic: Topic) -> [Question] {
        let now = Date()
        let total = lesson.kind.questionCount
        let ranked = { (qs: [Question]) -> [Question] in
            qs.map { ($0, self.priority($0, now: now)) }.sorted { $0.1 > $1.1 }.map { $0.0 }
        }
        let maps = ranked(topic.questions.filter { $0.isMap })
        let others = ranked(topic.questions.filter { !$0.isMap })
        let mapCount = min(maps.count, lesson.kind.mapCount)
        var picked = Array(maps.prefix(mapCount)) + Array(others.prefix(total - mapCount))
        if picked.count < total { picked += maps.dropFirst(mapCount).prefix(total - picked.count) }
        picked.shuffle()
        if case .learn(let n) = lesson.kind, topic.cards.indices.contains(n) {
            picked.insert(Question(kind: .reading(topic.cards[n]), explain: ""), at: 0)
        }
        return picked
    }

    func record(_ q: Question, correct: Bool) {
        guard !q.id.isEmpty else { return }
        update { s in
            var st = s.qStats[q.id] ?? QStat()
            if correct {
                st.box = min(5, st.box + 1)
                st.correct += 1
            } else {
                st.box = 0
                st.wrong += 1
            }
            st.seen = Date()
            s.qStats[q.id] = st
        }
    }

    /// Wie viele Fragen eines Themas sind gerade fällig oder neu?
    func dueCount(in topic: Topic) -> Int {
        let now = Date()
        return topic.questions.filter { priority($0, now: now) >= 1_000 }.count
    }

    // MARK: Zeit

    static func clamp(_ v: Double) -> Double { min(100, max(0, v)) }

    private func isNight(_ date: Date, bed: Int, wake: Int) -> Bool {
        let h = Calendar.current.component(.hour, from: date)
        return bed > wake ? (h >= bed || h < wake) : (h >= bed && h < wake)
    }

    private func next(hour: Int, after date: Date) -> Date {
        var comps = DateComponents()
        comps.hour = hour
        comps.minute = 0
        return Calendar.current.nextDate(after: date, matching: comps, matchingPolicy: .nextTime) ?? date.addingTimeInterval(8 * 3600)
    }

    /// Bedürfnisse ändern sich, Klecks schläft ein oder wacht auf.
    func tick() {
        let now = Date()
        var woke = false
        var fellAsleep = false
        update { s in
            let hours = now.timeIntervalSince(s.needsUpdated) / 3600
            if hours > 0 {
                s.hunger = Self.clamp(s.hunger - (s.sleeping ? 1.5 : 4) * hours)
                s.fun = Self.clamp(s.fun - (s.sleeping ? 0.5 : 3) * hours)
                s.clean = Self.clamp(s.clean - (s.sleeping ? 1 : 3) * hours)
                s.energy = Self.clamp(s.sleeping ? s.energy + Self.energyGain * hours : s.energy - Self.energyDrain * hours)
                s.needsUpdated = now
            }
            // Aufwachen
            if s.sleeping, let until = s.sleepUntil, now >= until {
                s.sleeping = false
                s.sleepUntil = nil
                s.sleepReason = nil
                woke = true
            }
            // Nachtruhe
            if s.nightMode, !s.sleeping, isNight(now, bed: s.bedHour, wake: s.wakeHour),
               (s.nightOverrideUntil ?? .distantPast) < now {
                s.sleeping = true
                s.sleepReason = "night"
                s.sleepUntil = next(hour: s.wakeHour, after: now)
                fellAsleep = true
            }
            // Vor Müdigkeit eingeschlafen
            if !s.sleeping && s.energy <= Self.tiredLevel {
                s.sleeping = true
                s.sleepReason = "tired"
                s.sleepUntil = now.addingTimeInterval((100 - s.energy) / Self.energyGain * 3600)
                fellAsleep = true
            }
        }
        if woke && !fellAsleep {
            showToast(Toast(icon: "sun.max.fill", title: "Guten Morgen", subtitle: "\(d.mascotName) ist aufgewacht", color: Theme.mustard))
        }
        if woke || fellAsleep { syncPetNotifications() }
    }

    // MARK: Lernen

    func selectSubject(_ id: String) { update { $0.selectedSubject = id } }

    func finishLesson(_ lesson: LessonRef, in topic: Topic, mistakes: Int, total: Int, seconds: Int, bestCombo: Int) -> LessonOutcome {
        let before = stage
        let beforeCount = d.lessonsDone
        let perfect = mistakes == 0
        let isTest = lesson.kind == .test
        let xp = (isTest ? 20 : 10) + (perfect ? 5 : 0) + min(bestCombo / 3, 5)
        let coins = (isTest ? 15 : 5) + (perfect ? 5 : 0)
        let accuracy = total == 0 ? 100 : Int((Double(total) / Double(total + mistakes) * 100).rounded())
        let todayKey = today
        let yesterday = Self.dayKey(daysAgo: 1)
        let twoAgo = Self.dayKey(daysAgo: 2)
        let practiceIDs = topic.practiceLessons.map(\.id)
        var chest: ChestKind?

        update { s in
            s.lessonsDone += 1
            if perfect { s.perfectLessons += 1 }
            s.completed.insert(lesson.id)
            s.coins += coins

            if s.xpDay != todayKey { s.xpDay = todayKey; s.xpToday = 0 }
            s.xp += xp
            s.xpToday += xp
            s.history[todayKey, default: 0] += xp

            if s.lastActiveDay != todayKey {
                if s.lastActiveDay == yesterday {
                    s.streak += 1
                } else if s.lastActiveDay == twoAgo && s.streakFreezes > 0 {
                    s.streakFreezes -= 1
                    s.streak += 1
                } else {
                    s.streak = 1
                }
                s.lastActiveDay = todayKey
            }
            s.bestStreak = max(s.bestStreak, s.streak)

            s.fun = Self.clamp(s.fun + 15)
            s.energy = Self.clamp(s.energy - 6)

            // Truhen: Thema durchgeübt → Holz, Test bestanden → Silber, fehlerfrei → Gold, Tagesziel → Holz
            if isTest {
                let key = "\(topic.id).test"
                if !s.chestsAwarded.contains(key) {
                    s.chestsAwarded.insert(key)
                    chest = perfect ? .gold : .silver
                }
            } else if practiceIDs.allSatisfy({ s.completed.contains($0) }) {
                let key = "\(topic.id).practice"
                if !s.chestsAwarded.contains(key) {
                    s.chestsAwarded.insert(key)
                    chest = .wood
                }
            }
            if chest == nil, s.xpToday >= s.dailyGoal, s.goalChestDay != todayKey {
                s.goalChestDay = todayKey
                chest = .wood
            }
            if let chest { s.chests.append(chest) }

            for item in Catalog.items {
                if let u = item.unlockAt, u > beforeCount, u <= s.lessonsDone, item.slot != .room {
                    s.equipped[item.slot.rawValue] = item.id
                }
            }
        }

        let after = stage
        let unlocked = Catalog.items.filter { item in
            guard let u = item.unlockAt else { return false }
            return u > beforeCount && u <= d.lessonsDone
        }
        checkAchievements()
        syncPetNotifications()
        return LessonOutcome(xp: xp, coins: coins, accuracy: accuracy, perfect: perfect, seconds: seconds,
                             newStage: after.id > before.id ? after : nil, unlocked: unlocked, chest: chest)
    }

    // MARK: Truhen

    /// Öffnet die erste Truhe und schreibt die Belohnungen gut.
    func openNextChest() -> (ChestKind, [ChestReward])? {
        guard let kind = d.chests.first else { return nil }
        var rewards: [ChestReward] = []
        let coinRange: ClosedRange<Int>
        let foodCount: Int
        let itemChance: Double
        switch kind {
        case .wood: coinRange = 20...40; foodCount = 1; itemChance = 0
        case .silver: coinRange = 50...90; foodCount = 2; itemChance = 0.3
        case .gold: coinRange = 120...200; foodCount = 3; itemChance = 1
        }
        rewards.append(.coins(Int.random(in: coinRange)))
        for f in Pantry.foods.shuffled().prefix(foodCount) {
            rewards.append(.food(f.id, Int.random(in: 1...3)))
        }
        if Double.random(in: 0..<1) < itemChance {
            let candidates = Catalog.items.filter { $0.price != nil && !d.owned.contains($0.id) }
            if let item = candidates.randomElement() {
                rewards.append(.item(item.id))
            } else {
                rewards.append(.coins(100))
            }
        }
        update { s in
            s.chests.removeFirst()
            s.chestsOpened += 1
            for r in rewards {
                switch r {
                case .coins(let n): s.coins += n
                case .food(let id, let n): s.food[id, default: 0] += n
                case .item(let id): s.owned.insert(id)
                }
            }
        }
        checkAchievements()
        return (kind, rewards)
    }

    // MARK: Maskottchen

    func feed(_ food: Food) -> FeedResult {
        if d.sleeping { return .asleep }
        guard (d.food[food.id] ?? 0) > 0 else { return .empty }
        if d.hunger >= 98 { return .full }
        update { s in
            s.food[food.id, default: 0] -= 1
            s.hunger = Self.clamp(s.hunger + food.hunger)
            s.fun = Self.clamp(s.fun + food.fun)
            s.energy = Self.clamp(s.energy + food.energy)
            s.timesFed += 1
        }
        checkAchievements()
        syncPetNotifications()
        return .fed
    }

    @discardableResult
    func buyFood(_ food: Food) -> Bool {
        guard d.coins >= food.price else { return false }
        update { s in
            s.coins -= food.price
            s.food[food.id, default: 0] += 1
        }
        SoundFX.shared.play(.coin)
        Haptics.coin()
        return true
    }

    @discardableResult
    func buy(_ item: Item) -> Bool {
        guard let price = item.price, d.coins >= price, !d.owned.contains(item.id) else { return false }
        update { s in
            s.coins -= price
            s.owned.insert(item.id)
            if item.slot != .room { s.equipped[item.slot.rawValue] = item.id }
        }
        SoundFX.shared.play(.coin)
        Haptics.coin()
        checkAchievements()
        return true
    }

    @discardableResult
    func buyFreeze() -> Bool {
        guard d.coins >= Self.freezeCost, d.streakFreezes < Self.maxFreezes else { return false }
        update { s in
            s.coins -= Self.freezeCost
            s.streakFreezes += 1
        }
        SoundFX.shared.play(.coin)
        Haptics.coin()
        return true
    }

    func toggleEquip(_ item: Item) {
        guard has(item) else { return }
        update { s in
            if item.slot == .room {
                if s.roomHidden.contains(item.id) { s.roomHidden.remove(item.id) } else { s.roomHidden.insert(item.id) }
            } else {
                let key = item.slot.rawValue
                s.equipped[key] = s.equipped[key] == item.id ? nil : item.id
            }
        }
    }

    /// Schlafen legen bzw. wecken.
    func toggleSleep() {
        let now = Date()
        update { s in
            if s.sleeping {
                s.sleeping = false
                s.sleepUntil = nil
                s.sleepReason = nil
                if s.nightMode && isNight(now, bed: s.bedHour, wake: s.wakeHour) {
                    s.nightOverrideUntil = next(hour: s.wakeHour, after: now)
                }
            } else {
                s.sleeping = true
                s.sleepReason = "manual"
                let full = now.addingTimeInterval(max(20 * 60, (100 - s.energy) / Self.energyGain * 3600))
                s.sleepUntil = full
            }
        }
        syncPetNotifications()
    }

    var wakesIn: TimeInterval? {
        guard d.sleeping, let until = d.sleepUntil else { return nil }
        return max(0, until.timeIntervalSinceNow)
    }

    /// Wann schläft Klecks voraussichtlich ein (Müdigkeit oder Nachtruhe)?
    var nextSleep: Date? {
        guard !d.sleeping else { return nil }
        let now = Date()
        let tired = now.addingTimeInterval(max(0, d.energy - Self.tiredLevel) / Self.energyDrain * 3600)
        guard d.nightMode else { return tired }
        let bed = next(hour: d.bedHour, after: max(now, d.nightOverrideUntil ?? now))
        return min(tired, bed)
    }

    func tickle() { update { $0.fun = Self.clamp($0.fun + 2) } }
    func pet() { update { $0.fun = Self.clamp($0.fun + 1.5) } }
    func hug() { update { $0.fun = Self.clamp($0.fun + 4) } }

    func scrub(_ amount: Double) -> Bool {
        let wasDirty = d.clean < 100
        update { s in s.clean = Self.clamp(s.clean + amount) }
        if wasDirty && d.clean >= 100 {
            update { $0.timesBathed += 1 }
            checkAchievements()
            return true
        }
        return false
    }

    /// Gibt die verdienten Taler zurück.
    func finishBlitz(score: Int) -> Int {
        update { s in
            s.coins += score
            s.fun = Self.clamp(s.fun + 20)
            s.energy = Self.clamp(s.energy - 5)
            s.blitzBest = max(s.blitzBest, score)
        }
        checkAchievements()
        syncPetNotifications()
        return score
    }

    /// Ein Fakt aus schon gesehenen Fragen – Klecks erzählt, was ihr gemeinsam gelernt habt.
    func randomFact() -> String {
        let seen = d.qStats.keys.compactMap { Library.question($0) }.filter { !$0.explain.isEmpty }
        if let q = seen.randomElement() { return q.explain }
        let any = Library.allTopics.flatMap { $0.questions }.filter { !$0.explain.isEmpty }
        return any.randomElement()?.explain ?? "Wissen ist das Einzige, das mehr wird, wenn man es teilt."
    }

    // MARK: Profil & Einstellungen

    func rename(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        update { $0.mascotName = String(trimmed.prefix(16)) }
    }

    func setGoal(_ goal: Int) { update { $0.dailyGoal = goal } }

    func setSound(_ on: Bool) {
        update { $0.soundOn = on }
        SoundFX.shared.enabled = on
    }

    func setHaptics(_ on: Bool) {
        update { $0.hapticsOn = on }
        Haptics.enabled = on
    }

    func setNightMode(_ on: Bool) {
        update { $0.nightMode = on }
        tick()
        syncPetNotifications()
    }

    func setBedHour(_ h: Int) {
        update { $0.bedHour = h }
        syncPetNotifications()
    }

    func setWakeHour(_ h: Int) {
        update { $0.wakeHour = h }
        syncPetNotifications()
    }

    func completeOnboarding(name: String, goal: Int) {
        rename(name)
        update { s in
            s.dailyGoal = goal
            s.onboarded = true
            s.firstDay = Date()
        }
        setPetNotifications(true)
    }

    // MARK: Benachrichtigungen

    func setReminder(_ on: Bool) {
        let center = UNUserNotificationCenter.current()
        guard on else {
            center.removePendingNotificationRequests(withIdentifiers: ["daily"])
            update { $0.reminderOn = false }
            return
        }
        let name = d.mascotName
        Task {
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
            update { $0.reminderOn = granted }
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "\(name) wartet auf dich"
            content.body = "Eine kurze Lektion hält deine Serie am Leben – und \(name) bei Laune."
            content.sound = .default
            var time = DateComponents()
            time.hour = 18
            time.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "daily", content: content, trigger: trigger))
        }
    }

    func setPetNotifications(_ on: Bool) {
        guard on else {
            update { $0.petNotifications = false }
            syncPetNotifications()
            return
        }
        Task {
            let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
            update { $0.petNotifications = granted }
            syncPetNotifications()
        }
    }

    private static let petIDs = ["klecks.wake", "klecks.sleep", "klecks.wake2", "klecks.bed.daily", "klecks.morning.daily"]

    /// Plant die Benachrichtigungen fürs Einschlafen und Aufwachen neu.
    func syncPetNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: Self.petIDs)
        guard d.petNotifications else { return }
        let name = d.mascotName
        let now = Date()
        let timeFormat = Date.FormatStyle(date: .omitted, time: .shortened).locale(Locale(identifier: "de_DE"))

        func schedule(_ id: String, at date: Date, title: String, body: String) {
            guard date > now.addingTimeInterval(30) else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: date.timeIntervalSince(now), repeats: false)
            center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }

        func daily(_ id: String, hour: Int, title: String, body: String) {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            var comps = DateComponents()
            comps.hour = hour
            comps.minute = 0
            center.add(UNNotificationRequest(identifier: id, content: content,
                                             trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)))
        }

        if d.nightMode {
            daily("klecks.bed.daily", hour: d.bedHour, title: "\(name) schläft jetzt",
                  body: "Gute Nacht! Um \(d.wakeHour) Uhr ist \(name) wieder wach.")
            daily("klecks.morning.daily", hour: d.wakeHour, title: "\(name) ist aufgewacht",
                  body: "Ausgeschlafen und bereit für neues Wissen.")
        }

        if d.sleeping, let until = d.sleepUntil, d.sleepReason != "night" {
            schedule("klecks.wake", at: until, title: "\(name) ist aufgewacht",
                     body: "Ausgeschlafen und voller Energie. Lust auf eine Lektion?")
        } else if !d.sleeping, let sleepAt = nextSleep {
            let isBedtime = d.nightMode && Calendar.current.component(.hour, from: sleepAt) == d.bedHour
                && Calendar.current.component(.minute, from: sleepAt) == 0
            if !isBedtime {
                let wake = sleepAt.addingTimeInterval((100 - Self.tiredLevel) / Self.energyGain * 3600)
                schedule("klecks.sleep", at: sleepAt, title: "\(name) ist eingeschlafen",
                         body: "Vor lauter Müdigkeit … Gegen \(wake.formatted(timeFormat)) Uhr ist \(name) wieder wach.")
                schedule("klecks.wake2", at: wake, title: "\(name) ist aufgewacht",
                         body: "Ausgeschlafen und bereit für neues Wissen.")
            }
        }
    }

    func reset() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        d = SaveData()
        save()
        SoundFX.shared.enabled = true
        Haptics.enabled = true
    }

    // MARK: Erfolge & Hinweise

    func checkAchievements() {
        for a in Achievement.all where !d.achievements.contains(a.id) && a.check(d) {
            update { $0.achievements.insert(a.id) }
            showToast(Toast(icon: a.icon, title: "Erfolg freigeschaltet", subtitle: a.title, color: a.color))
        }
    }

    func showToast(_ t: Toast) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { toast = t }
        Haptics.success()
        let id = t.id
        Task {
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            if toast?.id == id {
                withAnimation(.easeOut(duration: 0.25)) { toast = nil }
            }
        }
    }
}
