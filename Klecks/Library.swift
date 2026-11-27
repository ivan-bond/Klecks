import SwiftUI

/// Alle Lerninhalte. Die Themen stehen in ContentGeschichte/-Geografie/-Politik.swift.
/// Neue Fragen bitte immer ans Ende eines Themas anhängen – die Kennungen hängen an der Position.
enum Library {
    static let subjects: [Subject] = [
        Subject(id: "geschichte", title: "Geschichte", icon: "building.columns.fill", color: Theme.history, topics: geschichte),
        Subject(id: "geografie", title: "Geografie", icon: "globe.europe.africa.fill", color: Theme.geography, topics: geografie),
        Subject(id: "politik", title: "Politik", icon: "building.2.fill", color: Theme.politics, topics: politik)
    ]

    static let allTopics: [Topic] = subjects.flatMap { $0.topics }

    private static let topicIndex: [String: Topic] = Dictionary(allTopics.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    private static let questionIndex: [String: Question] = Dictionary(
        allTopics.flatMap { $0.questions }.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })

    static func subject(_ id: String) -> Subject {
        subjects.first { $0.id == id } ?? subjects[0]
    }

    static func topic(_ id: String) -> Topic? { topicIndex[id] }

    static func question(_ id: String) -> Question? { questionIndex[id] }

    static func subject(of topic: Topic) -> Subject { subject(topic.subjectID) }

    static var questionCount: Int { questionIndex.count }
    static var lessonCount: Int { allTopics.reduce(0) { $0 + $1.lessons.count } }
}
