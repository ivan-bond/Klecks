import SwiftUI

// MARK: - Fragen

struct Question {
    enum Kind {
        /// Multiple Choice. Die richtige Antwort steht in `options` an Position `answer`.
        case choice(prompt: String, options: [String], answer: Int)
        /// Wahr oder falsch.
        case truth(statement: String, answer: Bool)
        /// Lückentext. `sentence` enthält "___" als Platzhalter.
        case gap(sentence: String, bank: [String], answer: String)
        /// Paare zuordnen.
        case match(prompt: String, pairs: [(String, String)])
        /// In die richtige Reihenfolge bringen. `items` ist bereits korrekt sortiert.
        case order(prompt: String, items: [String])
        /// Land auf der Karte antippen. `answer` ist der ISO-Code (z. B. "FR").
        case mapCountry(prompt: String, region: MapRegion, answer: String)
        /// Stadt auf der Karte antippen. `answer` ist der Name einer der `cities`.
        case mapCity(prompt: String, region: MapRegion, cities: [City], answer: String)
        /// Markiertes Land erkennen. Die richtige Antwort steht in `options` an erster Stelle.
        case mapIdentify(prompt: String, region: MapRegion, country: String, options: [String])
        /// Kurzer Lernparagraph ohne Bewertung.
        case reading(ReadingCard)
    }

    /// Stabile Kennung, z. B. "geschichte.weltkriege.4". Wird vom Thema vergeben.
    var id: String = ""
    let kind: Kind
    let explain: String

    var isMap: Bool {
        switch kind {
        case .mapCountry, .mapCity, .mapIdentify: return true
        default: return false
        }
    }

    var isReading: Bool {
        if case .reading = kind { return true }
        return false
    }

    var correctAnswerText: String {
        switch kind {
        case let .choice(_, options, answer): return options[answer]
        case let .truth(_, answer): return answer ? "Wahr" : "Falsch"
        case let .gap(_, _, answer): return answer
        case let .match(_, pairs): return pairs.map { "\($0.0) – \($0.1)" }.joined(separator: " · ")
        case let .order(_, items): return items.joined(separator: " → ")
        case let .mapCountry(_, _, answer): return WorldMap.name(answer)
        case let .mapCity(_, _, _, answer): return answer
        case let .mapIdentify(_, _, _, options): return options.first ?? ""
        case .reading: return ""
        }
    }
}

func mcQ(_ prompt: String, right: String, wrong: [String], _ explain: String) -> Question {
    Question(kind: .choice(prompt: prompt, options: [right] + wrong, answer: 0), explain: explain)
}

func tfQ(_ statement: String, _ answer: Bool, _ explain: String) -> Question {
    Question(kind: .truth(statement: statement, answer: answer), explain: explain)
}

func gapQ(_ sentence: String, right: String, wrong: [String], _ explain: String) -> Question {
    Question(kind: .gap(sentence: sentence, bank: [right] + wrong, answer: right), explain: explain)
}

func matchQ(_ prompt: String, _ pairs: [(String, String)], _ explain: String) -> Question {
    Question(kind: .match(prompt: prompt, pairs: pairs), explain: explain)
}

func orderQ(_ prompt: String, _ items: [String], _ explain: String) -> Question {
    Question(kind: .order(prompt: prompt, items: items), explain: explain)
}

/// Eine Frage innerhalb einer laufenden Lektion (eigene ID, damit Wiederholungen neu aufgebaut werden).
struct LessonItem: Identifiable {
    let id = UUID()
    let q: Question
}

// MARK: - Fächer, Themen, Lektionen

struct Subject: Identifiable {
    let id: String
    let title: String
    let icon: String
    let color: Color
    let topics: [Topic]
}

/// Ein Unterthema wie „Weltkriege“. Jedes Thema ist sofort wählbar.
struct Topic: Identifiable {
    let id: String
    let subjectID: String
    let title: String
    let subtitle: String
    let icon: String
    let cards: [ReadingCard]
    let questions: [Question]

    init(_ slug: String, subject: String, title: String, subtitle: String, icon: String,
         cards: [ReadingCard], questions: [Question], maps: [Question] = [], advanced: [Question] = []) {
        let topicID = "\(subject).\(slug)"
        self.id = topicID
        self.subjectID = subject
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.cards = cards
        // Reihenfolge nicht ändern: Die IDs hängen an der Position. `advanced` steht deshalb hinten.
        self.questions = (questions + maps + advanced).enumerated().map { pair in
            var q = pair.element
            q.id = "\(topicID).\(pair.offset)"
            return q
        }
    }

    /// Pro Lernkarte eine Lektion, dann eine gemischte Übung und der Thementest.
    var lessons: [LessonRef] {
        var list = cards.indices.map { LessonRef(topicID: id, kind: .learn($0), title: cards[$0].title) }
        list.append(LessonRef(topicID: id, kind: .mix, title: "Gemischte Übung"))
        list.append(LessonRef(topicID: id, kind: .test, title: "Thementest"))
        return list
    }

    var practiceLessons: [LessonRef] { lessons.filter { $0.kind != .test } }
}

enum LessonKind: Equatable {
    case learn(Int)
    case mix
    case test

    var questionCount: Int {
        switch self {
        case .learn: return 5
        case .mix: return 6
        case .test: return 8
        }
    }

    var mapCount: Int {
        switch self {
        case .learn: return 1
        case .mix: return 2
        case .test: return 3
        }
    }
}

struct LessonRef: Identifiable, Equatable {
    let topicID: String
    let kind: LessonKind
    let title: String

    var id: String {
        switch kind {
        case .learn(let n): return "\(topicID).learn\(n)"
        case .mix: return "\(topicID).mix"
        case .test: return "\(topicID).test"
        }
    }

    var icon: String {
        switch kind {
        case .learn: return "book.pages.fill"
        case .mix: return "shuffle"
        case .test: return "rosette"
        }
    }
}

// MARK: - Truhen

enum ChestKind: String, Codable, CaseIterable {
    case wood, silver, gold

    var name: String {
        switch self {
        case .wood: return "Holztruhe"
        case .silver: return "Silbertruhe"
        case .gold: return "Goldtruhe"
        }
    }

    /// (Holz/Grundton, Beschläge)
    var colors: (Color, Color) {
        switch self {
        case .wood: return (Color(hex: 0xA0663A), Color(hex: 0x8C93A3))
        case .silver: return (Color(hex: 0x6D7A93), Color(hex: 0xDDE3EE))
        case .gold: return (Color(hex: 0x7A3E9A), Color(hex: 0xF5C443))
        }
    }

    var taps: Int {
        switch self {
        case .wood: return 2
        case .silver: return 3
        case .gold: return 4
        }
    }
}

enum ChestReward: Identifiable {
    case coins(Int)
    case food(String, Int)
    case item(String)

    var id: String {
        switch self {
        case .coins(let n): return "coins\(n)"
        case .food(let f, let n): return "food\(f)\(n)"
        case .item(let i): return "item\(i)"
        }
    }
}

// MARK: - Maskottchen

struct MascotStage: Identifiable, Equatable {
    let id: Int
    let name: String
    let at: Int
}

enum Mascot {
    static let stages: [MascotStage] = [
        MascotStage(id: 0, name: "Klecks-Baby", at: 0),
        MascotStage(id: 1, name: "Neugieriger Klecks", at: 3),
        MascotStage(id: 2, name: "Bücherwurm", at: 8),
        MascotStage(id: 3, name: "Entdecker", at: 15),
        MascotStage(id: 4, name: "Weltenbummler", at: 25),
        MascotStage(id: 5, name: "Professor", at: 40),
        MascotStage(id: 6, name: "Weiser Klecks", at: 60),
        MascotStage(id: 7, name: "Kosmischer Klecks", at: 90)
    ]

    static func stage(for lessons: Int) -> MascotStage {
        stages.last { lessons >= $0.at } ?? stages[0]
    }

    static func next(after stage: MascotStage) -> MascotStage? {
        stages.first { $0.id == stage.id + 1 }
    }

    static func growth(for stage: MascotStage) -> CGFloat {
        0.8 + CGFloat(stage.id) * 0.03
    }
}

enum Slot: String, CaseIterable, Identifiable {
    case head, face, neck, back, aura, skin, room
    var id: String { rawValue }

    var label: String {
        switch self {
        case .head: return "Kopf"
        case .face: return "Gesicht"
        case .neck: return "Hals"
        case .back: return "Rücken"
        case .aura: return "Aura"
        case .skin: return "Fell"
        case .room: return "Zimmer"
        }
    }
}

struct Item: Identifiable, Equatable {
    let id: String
    let name: String
    let slot: Slot
    var price: Int? = nil
    var unlockAt: Int? = nil
    var icon: String = "sparkles"

    var isUpgrade: Bool { unlockAt != nil }
}

enum Catalog {
    static let items: [Item] = [
        // Upgrades durch Lektionen
        Item(id: "brille", name: "Lesebrille", slot: .face, unlockAt: 3),
        Item(id: "globus", name: "Globus", slot: .room, unlockAt: 5, icon: "globe.europe.africa.fill"),
        Item(id: "schal", name: "Gelehrtenschal", slot: .neck, unlockAt: 8),
        Item(id: "regal", name: "Bücherregal", slot: .room, unlockAt: 12, icon: "books.vertical.fill"),
        Item(id: "doktorhut", name: "Doktorhut", slot: .head, unlockAt: 15),
        Item(id: "karte", name: "Weltkarte", slot: .room, unlockAt: 20, icon: "map.fill"),
        Item(id: "umhang", name: "Umhang", slot: .back, unlockAt: 25),
        Item(id: "krone", name: "Wissenskrone", slot: .head, unlockAt: 40),
        Item(id: "teleskop", name: "Teleskop", slot: .room, unlockAt: 50, icon: "binoculars.fill"),
        Item(id: "aura", name: "Sternen-Aura", slot: .aura, unlockAt: 60),
        Item(id: "gold", name: "Goldfell", slot: .skin, unlockAt: 90),
        // Shop
        Item(id: "partyhut", name: "Partyhut", slot: .head, price: 60),
        Item(id: "muetze", name: "Bommelmütze", slot: .head, price: 80),
        Item(id: "tropenhelm", name: "Tropenhelm", slot: .head, price: 100),
        Item(id: "lorbeer", name: "Lorbeerkranz", slot: .head, price: 120),
        Item(id: "sonnenbrille", name: "Sonnenbrille", slot: .face, price: 70),
        Item(id: "fliege", name: "Fliege", slot: .neck, price: 50),
        Item(id: "mint", name: "Minzfell", slot: .skin, price: 90),
        Item(id: "koralle", name: "Korallenfell", slot: .skin, price: 90),
        Item(id: "lavendel", name: "Lavendelfell", slot: .skin, price: 90),
        Item(id: "kirsche", name: "Kirschfell", slot: .skin, price: 90),
        Item(id: "nacht", name: "Sternennacht", slot: .skin, price: 150),
        Item(id: "pflanze", name: "Zimmerpflanze", slot: .room, price: 40, icon: "leaf.fill"),
        Item(id: "wimpel", name: "Wimpelkette", slot: .room, price: 50, icon: "flag.2.crossed.fill"),
        Item(id: "teppich", name: "Teppich", slot: .room, price: 60, icon: "circle.hexagongrid.fill"),
        Item(id: "pokal", name: "Pokal", slot: .room, price: 120, icon: "trophy.fill")
    ]

    static func item(_ id: String) -> Item? { items.first { $0.id == id } }

    static func upgrades(from: Int, to: Int) -> [Item] {
        items.filter { item in
            guard let u = item.unlockAt else { return false }
            return u >= from && u < to
        }
    }
}

struct Food: Identifiable {
    let id: String
    let name: String
    let icon: String
    let color: Color
    let price: Int
    let hunger: Double
    let fun: Double
    let energy: Double
}

enum Pantry {
    static let foods: [Food] = [
        Food(id: "karotte", name: "Karotte", icon: "carrot.fill", color: Theme.history, price: 5, hunger: 12, fun: 0, energy: 2),
        Food(id: "kakao", name: "Kakao", icon: "cup.and.saucer.fill", color: Color(hex: 0x9A643C), price: 8, hunger: 8, fun: 6, energy: 12),
        Food(id: "fisch", name: "Fischbrötchen", icon: "fish.fill", color: Theme.sky, price: 15, hunger: 30, fun: 2, energy: 4),
        Food(id: "menue", name: "Menü", icon: "takeoutbag.and.cup.and.straw.fill", color: Theme.coral, price: 25, hunger: 50, fun: 6, energy: 6),
        Food(id: "torte", name: "Torte", icon: "birthday.cake.fill", color: Theme.rose, price: 40, hunger: 60, fun: 18, energy: 8)
    ]

    static func food(_ id: String) -> Food? { foods.first { $0.id == id } }
}

// MARK: - Erfolge

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let color: Color
    let check: (SaveData) -> Bool

    static let all: [Achievement] = [
        Achievement(id: "erste", title: "Erster Schritt", detail: "Schließe deine erste Lektion ab", icon: "flag.fill", color: Theme.mint) { $0.lessonsDone >= 1 },
        Achievement(id: "perfekt", title: "Fehlerfrei", detail: "Eine Lektion ohne Fehler", icon: "star.fill", color: Theme.mustard) { $0.perfectLessons >= 1 },
        Achievement(id: "zehn", title: "Fleißig", detail: "10 Lektionen geschafft", icon: "books.vertical.fill", color: Theme.accent) { $0.lessonsDone >= 10 },
        Achievement(id: "streak3", title: "Dranbleiber", detail: "3 Tage in Folge gelernt", icon: "flame.fill", color: Theme.history) { $0.bestStreak >= 3 },
        Achievement(id: "streak7", title: "Wochenheld", detail: "7 Tage in Folge gelernt", icon: "calendar", color: Theme.coral) { $0.bestStreak >= 7 },
        Achievement(id: "xp500", title: "Wissensdurst", detail: "Sammle 500 Wissenspunkte", icon: "bolt.fill", color: Theme.mustard) { $0.xp >= 500 },
        Achievement(id: "fuettern", title: "Gute Pflege", detail: "Füttere Klecks 10-mal", icon: "fork.knife", color: Theme.rose) { $0.timesFed >= 10 },
        Achievement(id: "baden", title: "Blitzblank", detail: "Bade Klecks 5-mal", icon: "bubbles.and.sparkles.fill", color: Theme.sky) { $0.timesBathed >= 5 },
        Achievement(id: "blitz", title: "Blitzmerker", detail: "15 Punkte im Blitzquiz", icon: "bolt.circle.fill", color: Theme.accent) { $0.blitzBest >= 15 },
        Achievement(id: "mode", title: "Modebewusst", detail: "Besitze 5 Shop-Artikel", icon: "bag.fill", color: Theme.plum) { $0.owned.count >= 5 },
        Achievement(id: "truhe", title: "Schatzjäger", detail: "Öffne 10 Truhen", icon: "shippingbox.fill", color: Theme.mustardDeep) { $0.chestsOpened >= 10 },
        Achievement(id: "thema", title: "Themenkenner", detail: "Bestehe einen Thementest", icon: "rosette", color: Theme.geography) { save in
            save.completed.contains { $0.hasSuffix(".test") }
        },
        Achievement(id: "fach", title: "Fachexperte", detail: "Alle Thementests eines Fachs", icon: "crown.fill", color: Theme.mustardDeep) { save in
            Library.subjects.contains { subject in subject.topics.allSatisfy { save.completed.contains("\($0.id).test") } }
        },
        Achievement(id: "hundert", title: "Hundert Fragen", detail: "100 verschiedene Fragen richtig", icon: "checkmark.seal.fill", color: Theme.mint) { save in
            save.qStats.values.filter { $0.correct > 0 }.count >= 100
        },
        Achievement(id: "kosmos", title: "Kosmisch", detail: "Klecks erreicht die letzte Stufe", icon: "sparkles", color: Theme.plum) { $0.lessonsDone >= 90 }
    ]
}
