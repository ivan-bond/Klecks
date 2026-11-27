import AVFoundation
import CoreHaptics
import UIKit

/// Kleine Soundeffekte, zur Laufzeit synthetisiert – keine Audiodateien nötig.
@MainActor
final class SoundFX {
    static let shared = SoundFX()

    enum Effect: String {
        case correct, wrong, tap, levelUp, coin, chomp, complete, pop
    }

    var enabled = true
    private var cache: [Effect: Data] = [:]
    private var players: [AVAudioPlayer] = []

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
    }

    func play(_ effect: Effect) {
        guard enabled else { return }
        let data: Data
        if let cached = cache[effect] {
            data = cached
        } else {
            data = Self.make(effect)
            cache[effect] = data
        }
        guard let player = try? AVAudioPlayer(data: data) else { return }
        player.volume = 0.45
        player.play()
        players.removeAll { !$0.isPlaying }
        players.append(player)
    }

    private enum Wave { case sine, square }

    private static func make(_ effect: Effect) -> Data {
        switch effect {
        case .correct: return wav([(784, 0.09), (1047, 0.18)])
        case .wrong: return wav([(330, 0.12), (247, 0.22)], wave: .square)
        case .tap: return wav([(1250, 0.035)])
        case .pop: return wav([(660, 0.04), (990, 0.05)])
        case .levelUp: return wav([(523, 0.09), (659, 0.09), (784, 0.09), (1047, 0.28)])
        case .coin: return wav([(988, 0.06), (1319, 0.16)])
        case .chomp: return wav([(190, 0.05), (0, 0.04), (170, 0.06)], wave: .square)
        case .complete: return wav([(659, 0.1), (784, 0.1), (988, 0.1), (1319, 0.34)])
        }
    }

    private static func wav(_ notes: [(Double, Double)], wave: Wave = .sine) -> Data {
        let rate = 44_100.0
        var samples: [Int16] = []
        for (freq, duration) in notes {
            let count = Int(rate * duration)
            for i in 0..<count {
                let t = Double(i) / rate
                let attack = min(1, Double(i) / 250)
                let release = max(0, 1 - Double(i) / Double(count))
                var value = 0.0
                if freq > 0 {
                    let s = sin(2 * Double.pi * freq * t)
                    value = wave == .sine ? s : (s >= 0 ? 0.45 : -0.45)
                }
                let v = max(-1, min(1, value * attack * release * 0.7))
                samples.append(Int16(v * 32_767))
            }
        }
        var data = Data()
        func u32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        let byteCount = UInt32(samples.count * 2)
        data.append(contentsOf: Array("RIFF".utf8)); u32(36 + byteCount)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); u32(16); u16(1); u16(1); u32(44_100); u32(88_200); u16(2); u16(16)
        data.append(contentsOf: Array("data".utf8)); u32(byteCount)
        for s in samples { withUnsafeBytes(of: s.littleEndian) { data.append(contentsOf: $0) } }
        return data
    }
}

// MARK: - Haptik

/// Spielt eigene Core-Haptics-Muster ab. Bewusst nicht an den Main Actor gebunden.
final class HapticEngine {
    static let shared = HapticEngine()

    let supported: Bool
    private var engine: CHHapticEngine?

    private init() {
        supported = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        guard supported else { return }
        let e = try? CHHapticEngine()
        e?.playsHapticsOnly = true
        e?.isAutoShutdownEnabled = true
        e?.resetHandler = { [weak e] in try? e?.start() }
        try? e?.start()
        engine = e
    }

    func play(_ events: [CHHapticEvent], curves: [CHHapticParameterCurve] = []) {
        guard supported, let engine else { return }
        do {
            try engine.start()
            let pattern = try CHHapticPattern(events: events, parameterCurves: curves)
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // Haptik ist Zugabe – Fehler werden still ignoriert.
        }
    }

    static func tap(_ time: TimeInterval, _ intensity: Float, _ sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient,
                      parameters: [CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                                   CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)],
                      relativeTime: time)
    }

    static func hum(_ time: TimeInterval, _ duration: TimeInterval, _ intensity: Float, _ sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticContinuous,
                      parameters: [CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                                   CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)],
                      relativeTime: time,
                      duration: duration)
    }

    static func curve(_ points: [(TimeInterval, Float)]) -> CHHapticParameterCurve {
        CHHapticParameterCurve(parameterID: .hapticIntensityControl,
                               controlPoints: points.map { CHHapticParameterCurve.ControlPoint(relativeTime: $0.0, value: $0.1) },
                               relativeTime: 0)
    }
}

/// Alle Haptik-Momente der App an einer Stelle.
@MainActor
enum Haptics {
    static var enabled = true

    private typealias E = HapticEngine

    private static func pattern(_ events: [CHHapticEvent], curves: [CHHapticParameterCurve] = [], fallback: () -> Void) {
        guard enabled else { return }
        if E.shared.supported {
            E.shared.play(events, curves: curves)
        } else {
            fallback()
        }
    }

    private static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle, _ intensity: CGFloat = 1) {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred(intensity: intensity)
    }

    // Einfache Rückmeldungen
    /// Beim Herunterdrücken jedes Knopfes.
    static func press() { impact(.soft, 0.75) }
    static func tap() { impact(.light) }
    static func bump() { impact(.medium) }
    static func tick() { impact(.rigid, 0.45) }

    static func select() {
        guard enabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func error() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    // Muster
    /// Richtige Antwort: leises „ta“, kräftiges „DING“.
    static func correct() {
        pattern([E.tap(0, 0.55, 0.4), E.tap(0.09, 1.0, 0.9)], fallback: success)
    }

    /// Falsche Antwort: dumpfes Brummen mit zwei Stößen.
    static func wrong() {
        pattern([E.hum(0, 0.22, 0.85, 0.12), E.tap(0, 1.0, 0.3), E.tap(0.15, 0.85, 0.2)], fallback: error)
    }

    /// Combo: so viele schnelle, ansteigende Klopfer wie die Serie lang ist (max. 8).
    static func combo(_ n: Int) {
        let count = min(max(n, 2), 8)
        var events = (0..<count).map { k in
            E.tap(Double(k) * 0.055, 0.35 + Float(k) * 0.08, 0.4 + Float(k) * 0.07)
        }
        events.append(E.tap(Double(count) * 0.055 + 0.04, 1.0, 1.0))
        pattern(events, fallback: success)
    }

    /// Lektion geschafft: Trommelwirbel, Anschwellen, Funkeln.
    static func celebrate() {
        var events: [CHHapticEvent] = (0..<6).map { k in E.tap(Double(k) * 0.07, 0.4 + Float(k) * 0.1, 0.5) }
        events.append(E.hum(0.45, 0.45, 1.0, 0.4))
        events.append(E.tap(0.45, 1.0, 1.0))
        for k in 0..<8 {
            events.append(E.tap(1.0 + Double(k) * 0.09 + Double.random(in: 0...0.03), Float.random(in: 0.25...0.55), 1.0))
        }
        pattern(events, curves: [E.curve([(0.45, 0.4), (0.7, 1.0), (0.9, 0.2)])], fallback: success)
    }

    /// Klecks entwickelt sich: langes Anschwellen mit Paukenschlägen.
    static func levelUp() {
        let events: [CHHapticEvent] = [
            E.hum(0, 1.1, 1.0, 0.3),
            E.tap(0.25, 0.6, 0.5), E.tap(0.5, 0.75, 0.6), E.tap(0.75, 0.9, 0.7),
            E.tap(1.05, 1.0, 1.0), E.tap(1.2, 0.8, 1.0)
        ]
        pattern(events, curves: [E.curve([(0, 0.1), (0.9, 0.9), (1.1, 0)])], fallback: success)
    }

    /// Schatztruhe: Rütteln, dann Knall.
    static func chest() {
        var events: [CHHapticEvent] = (0..<8).map { k in E.tap(Double(k) * 0.07, k % 2 == 0 ? 0.5 : 0.8, 0.3) }
        events.append(E.hum(0.62, 0.25, 1.0, 0.7))
        events.append(E.tap(0.62, 1.0, 1.0))
        events.append(E.tap(0.95, 0.5, 1.0))
        events.append(E.tap(1.05, 0.4, 1.0))
        pattern(events, fallback: success)
    }

    static func coin() { pattern([E.tap(0, 0.7, 1.0), E.tap(0.07, 1.0, 1.0)], fallback: success) }
    static func chomp() { pattern([E.tap(0, 0.9, 0.1)], fallback: { impact(.heavy, 0.7) }) }
    static func pop() { pattern([E.tap(0, 0.75, 0.7)], fallback: tap) }
    static func pair() { pattern([E.tap(0, 0.6, 0.5), E.tap(0.06, 0.95, 0.8)], fallback: success) }
    static func miss() { pattern([E.tap(0, 0.3, 0.15)], fallback: { impact(.soft, 0.4) }) }
    static func countdown() { pattern([E.tap(0, 0.85, 0.95)], fallback: { impact(.rigid) }) }

    /// Kitzeln: wohliges Schnurren.
    static func purr() {
        pattern([E.hum(0, 0.55, 0.6, 0.05)],
                curves: [E.curve([(0, 0.3), (0.1, 0.9), (0.2, 0.35), (0.3, 0.9), (0.4, 0.35), (0.55, 0)])],
                fallback: bump)
    }

    /// Einschlafen: langsam abklingendes Brummen.
    static func sleepy() {
        pattern([E.hum(0, 0.9, 0.55, 0.0)], curves: [E.curve([(0, 1), (0.9, 0)])], fallback: { impact(.soft, 0.5) })
    }

    /// Lernkarte erscheint: wie ein umgeblättertes Blatt.
    static func pageFlip() {
        pattern([E.tap(0, 0.3, 0.3), E.hum(0.02, 0.14, 0.25, 0.2)], fallback: { impact(.soft, 0.5) })
    }

    /// Streicheln: weiche, warme Welle.
    static func stroke() {
        pattern([E.hum(0, 0.18, 0.35, 0.05)], curves: [E.curve([(0, 0.2), (0.09, 0.8), (0.18, 0.1)])], fallback: { impact(.soft, 0.4) })
    }

    /// Schwamm-Blubbern beim Baden.
    static func bubble() {
        pattern([E.tap(0, 0.35, 0.95), E.tap(0.05, 0.25, 1.0)], fallback: { impact(.light, 0.4) })
    }

    /// Antippen der Truhe – je näher am Öffnen, desto heftiger.
    static func chestTap(_ level: Int) {
        let l = Float(min(max(level, 1), 4))
        var events: [CHHapticEvent] = (0..<(3 + level)).map { k in
            E.tap(Double(k) * 0.045, min(1, 0.35 + 0.15 * l + Float(k % 2) * 0.1), 0.25 + 0.1 * l)
        }
        events.append(E.hum(0, 0.12 + 0.05 * Double(l), 0.4 + 0.12 * l, 0.2))
        pattern(events, fallback: bump)
    }

    /// Truhe springt auf.
    static func chestBurst() {
        var events: [CHHapticEvent] = [E.tap(0, 1.0, 1.0), E.hum(0, 0.5, 1.0, 0.5)]
        for k in 0..<10 {
            events.append(E.tap(0.45 + Double(k) * 0.07, Float.random(in: 0.3...0.6), 1.0))
        }
        pattern(events, curves: [E.curve([(0, 1), (0.5, 0)])], fallback: success)
    }

    /// Belohnungskarte dreht sich um.
    static func cardFlip() { pattern([E.tap(0, 0.45, 0.6), E.tap(0.12, 0.9, 0.9)], fallback: tap) }

    /// Land oder Stadt auf der Karte ausgewählt.
    static func mapSelect() { pattern([E.tap(0, 0.7, 0.55), E.tap(0.05, 0.4, 0.9)], fallback: select) }
}
