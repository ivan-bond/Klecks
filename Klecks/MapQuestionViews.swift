import SwiftUI

/// Kopfzeile für Kartenfragen: kleiner Klecks, Aufgabe groß daneben.
struct MapQuestionHeader: View {
    @EnvironmentObject private var store: GameStore
    let label: String
    let prompt: String
    var hint: String = "Zwei Finger zum Zoomen"

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "map.fill")
                Text(label.uppercased())
                    .kerning(0.6)
            }
            .font(.klecks(12, .semibold))
            .foregroundStyle(Theme.geography)
            HStack(alignment: .center, spacing: 12) {
                MascotFigure(look: store.look, mood: .happy, size: 64)
                SpeechBubble {
                    Text(prompt)
                        .font(.display(18, .semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            Label(hint, systemImage: "hand.pinch.fill")
                .font(.klecks(12, .bold))
                .foregroundStyle(Theme.inkSoft)
        }
    }
}

// MARK: - Land antippen

struct MapCountryQuestionView: View {
    let prompt: String
    let region: MapRegion
    let answer: String
    let locked: Bool
    @Binding var result: Bool?
    @State private var selected: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            MapQuestionHeader(label: "Tippe auf der Karte", prompt: prompt)
            WorldMapView(region: region, fills: fills, labels: labels, tapEnabled: !locked) { tap in
                guard !locked else { return }
                guard let country = tap.country else {
                    Haptics.miss()
                    return
                }
                Haptics.mapSelect()
                SoundFX.shared.play(.tap)
                selected = country
                result = country == answer
            }
            .frame(height: 330)
            selectionHint
        }
    }

    private var fills: [String: Color] {
        var f: [String: Color] = [:]
        if locked {
            if let selected, selected != answer { f[selected] = Theme.red }
            f[answer] = Theme.green
        } else if let selected {
            f[selected] = Theme.accent
        }
        return f
    }

    private var labels: [String] {
        guard locked else { return [] }
        var l = [answer]
        if let selected, selected != answer { l.append(selected) }
        return l
    }

    @ViewBuilder
    private var selectionHint: some View {
        if !locked {
            HStack(spacing: 8) {
                Image(systemName: selected == nil ? "hand.tap.fill" : "checkmark.circle.fill")
                Text(selected == nil ? "Tippe auf ein Land" : "Land ausgewählt – tippe woanders, um zu ändern")
            }
            .font(.klecks(14, .bold))
            .foregroundStyle(selected == nil ? Theme.inkSoft : Theme.accent)
        }
    }
}

// MARK: - Stadt antippen

struct MapCityQuestionView: View {
    let prompt: String
    let region: MapRegion
    let cities: [City]
    let answer: String
    let locked: Bool
    @Binding var result: Bool?
    @State private var selected: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            MapQuestionHeader(label: "Finde die Stadt", prompt: prompt)
            WorldMapView(region: region, labels: [], pins: pins, tapEnabled: !locked) { tap in
                guard !locked else { return }
                guard let pin = tap.pin else {
                    Haptics.miss()
                    return
                }
                Haptics.mapSelect()
                SoundFX.shared.play(.tap)
                selected = pin
                result = pin == answer
            }
            .frame(height: 330)
            if !locked {
                HStack(spacing: 8) {
                    Image(systemName: selected == nil ? "mappin.and.ellipse" : "checkmark.circle.fill")
                    Text(selected == nil ? "Tippe auf einen der Punkte" : "Punkt ausgewählt")
                }
                .font(.klecks(14, .bold))
                .foregroundStyle(selected == nil ? Theme.inkSoft : Theme.accent)
            }
        }
    }

    private var pins: [MapPin] {
        cities.map { city in
            var color = Theme.plum
            var label: String? = nil
            var emphasized = false
            if locked {
                label = city.name
                if city.name == answer {
                    color = Theme.green
                    emphasized = true
                } else if city.name == selected {
                    color = Theme.red
                    emphasized = true
                } else {
                    color = Color(hex: 0x9AA4AE)
                }
            } else if city.name == selected {
                color = Theme.accent
                emphasized = true
            }
            return MapPin(id: city.name, lon: city.lon, lat: city.lat, color: color, label: label, emphasized: emphasized)
        }
    }
}

// MARK: - Markiertes Land erkennen

struct MapIdentifyQuestionView: View {
    let prompt: String
    let region: MapRegion
    let country: String
    let options: [String]
    let locked: Bool
    @Binding var result: Bool?

    @State private var order: [Int]
    @State private var selected: Int?

    init(prompt: String, region: MapRegion, country: String, options: [String], locked: Bool, result: Binding<Bool?>) {
        self.prompt = prompt
        self.region = region
        self.country = country
        self.options = options
        self.locked = locked
        _result = result
        _order = State(initialValue: Array(options.indices).shuffled())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            MapQuestionHeader(label: "Welches Land ist markiert?", prompt: prompt, hint: "Zum Zoomen zwei Finger nutzen")
            WorldMapView(region: region, fills: [country: locked ? Theme.green : Theme.history],
                         labels: locked ? [country] : [], pulse: locked ? nil : country, tapEnabled: false)
                .frame(height: 260)
            VStack(spacing: 10) {
                ForEach(order, id: \.self) { i in
                    AnswerTile(text: options[i], state: state(for: i)) {
                        guard !locked else { return }
                        Haptics.select()
                        SoundFX.shared.play(.tap)
                        selected = i
                        result = i == 0
                    }
                }
            }
        }
    }

    private func state(for i: Int) -> TileState {
        if locked {
            if i == 0 { return .correct }
            if i == selected { return .wrong }
            return .dimmed
        }
        return i == selected ? .selected : .idle
    }
}
