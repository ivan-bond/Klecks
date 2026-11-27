import SwiftUI
import Charts

/// Profil: nur Anzeige – Statistik, Woche, Erfolge. Alle Einstellungen liegen gebündelt hinter einer Zeile.
struct ProfileView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showSettings = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                stats
                weekChart
                achievements
                Button {
                    showSettings = true
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "gearshape")
                            .font(.system(size: 17))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 24)
                        Text("Einstellungen")
                            .font(.klecks(16, .regular))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.lockedDark)
                    }
                    .padding(14)
                }
                .buttonStyle(RowButtonStyle())
                .paperCard()
            }
            .padding(18)
            .padding(.bottom, 20)
        }
        .background(Theme.bg)
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            MascotFigure(look: store.look, mood: store.mascotMood, size: 84, growth: Mascot.growth(for: store.stage))
            VStack(alignment: .leading, spacing: 4) {
                Text("Profil")
                    .font(.display(32))
                    .foregroundStyle(Theme.ink)
                Text("Mit \(store.d.mascotName) dabei seit \(store.d.firstDay.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "de_DE"))))")
                    .font(.klecks(13, .regular))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
    }

    private var stats: some View {
        HStack(spacing: 0) {
            stat("\(store.streak)", "Tage Serie", "flame.fill", Theme.history)
            Divider().frame(height: 44)
            stat("\(store.d.xp)", "Wissenspunkte", "bolt.fill", Theme.mustardDeep)
            Divider().frame(height: 44)
            stat("\(store.d.lessonsDone)", "Lektionen", "book.fill", Theme.accent)
        }
        .padding(.vertical, 14)
        .paperCard()
    }

    private func stat(_ value: String, _ label: String, _ icon: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 13)).foregroundStyle(color)
                Text(value)
                    .font(.display(22))
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(label)
                .font(.klecks(12, .regular))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
    }

    private struct DayXP: Identifiable {
        let id: String
        let label: String
        let xp: Int
        let isToday: Bool
    }

    private var week: [DayXP] {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateFormat = "EE"
        return (0..<7).reversed().map { back in
            let date = Calendar.current.date(byAdding: .day, value: -back, to: Date()) ?? Date()
            let key = GameStore.dayKey(date)
            return DayXP(id: key, label: f.string(from: date), xp: store.d.history[key] ?? 0, isToday: back == 0)
        }
    }

    private var weekChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Diese Woche")
                .font(.display(20))
                .foregroundStyle(Theme.ink)
            Chart(week) { day in
                BarMark(x: .value("Tag", day.label), y: .value("Wissenspunkte", day.xp))
                    .foregroundStyle(day.isToday ? Theme.accent : Theme.accent.opacity(0.3))
                    .cornerRadius(5)
            }
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel().font(.klecks(11, .regular))
                }
            }
            .frame(height: 120)
            .padding(14)
            .paperCard()
        }
    }

    private var achievements: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Erfolge")
                    .font(.display(20))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(store.d.achievements.count) von \(Achievement.all.count)")
                    .font(.klecks(13, .regular))
                    .foregroundStyle(Theme.inkSoft)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 10)], spacing: 14) {
                ForEach(Achievement.all) { a in
                    let got = store.d.achievements.contains(a.id)
                    VStack(spacing: 6) {
                        ZStack {
                            Circle().fill(got ? a.color.opacity(0.15) : Theme.card)
                            Image(systemName: got ? a.icon : "lock.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(got ? a.color : Theme.lockedDark)
                        }
                        .frame(width: 52, height: 52)
                        Text(a.title)
                            .font(.klecks(11, .medium))
                            .foregroundStyle(got ? Theme.ink : Theme.inkSoft)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                    .accessibilityHint(a.detail)
                }
            }
            .padding(14)
            .paperCard()
        }
    }
}

/// Alle Einstellungen in einem schlichten System-Formular.
struct SettingsSheet: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var confirmReset = false

    private let goalNames: [Int: String] = [10: "Locker", 20: "Normal", 30: "Ehrgeizig", 50: "Intensiv"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Lernen") {
                    Picker("Tagesziel", selection: Binding(get: { store.d.dailyGoal }, set: { store.setGoal($0) })) {
                        ForEach([10, 20, 30, 50], id: \.self) { g in Text("\(goalNames[g] ?? "") · \(g) WP").tag(g) }
                    }
                    Toggle("Lern-Erinnerung um 18 Uhr", isOn: Binding(get: { store.d.reminderOn }, set: { store.setReminder($0) }))
                }

                Section {
                    TextField("Name", text: $name)
                        .onSubmit { store.rename(name) }
                    Toggle("Mitteilung beim Einschlafen & Aufwachen", isOn: Binding(get: { store.d.petNotifications }, set: { store.setPetNotifications($0) }))
                    Toggle("Nachtruhe", isOn: Binding(get: { store.d.nightMode }, set: { store.setNightMode($0) }))
                    if store.d.nightMode {
                        Picker("Schlafenszeit", selection: Binding(get: { store.d.bedHour }, set: { store.setBedHour($0) })) {
                            ForEach([20, 21, 22, 23, 0], id: \.self) { h in Text("\(h) Uhr").tag(h) }
                        }
                        Picker("Weckzeit", selection: Binding(get: { store.d.wakeHour }, set: { store.setWakeHour($0) })) {
                            ForEach(5..<11, id: \.self) { h in Text("\(h) Uhr").tag(h) }
                        }
                    }
                } header: {
                    Text(store.d.mascotName)
                } footer: {
                    Text("Außerhalb der Nachtruhe schläft \(store.d.mascotName) ein, wenn die Energie aufgebraucht ist, und wacht ausgeschlafen von selbst auf.")
                }

                Section("App") {
                    Toggle("Soundeffekte", isOn: Binding(get: { store.d.soundOn }, set: { store.setSound($0) }))
                    Toggle("Vibration", isOn: Binding(get: { store.d.hapticsOn }, set: { store.setHaptics($0) }))
                }

                Section {
                    Button("Fortschritt zurücksetzen", role: .destructive) { confirmReset = true }
                } footer: {
                    Text("Klecks 2.1 · Kartendaten: Natural Earth · Lerninhalte ohne Gewähr")
                }
            }
            .tint(Theme.accent)
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        store.rename(name)
                        dismiss()
                    }
                }
            }
            .onAppear { name = store.d.mascotName }
            .confirmationDialog("Gesamten Fortschritt löschen?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Alles zurücksetzen", role: .destructive) {
                    store.reset()
                    dismiss()
                }
            } message: {
                Text("Wissenspunkte, Taler, Serie, Truhen und alle Upgrades gehen verloren.")
            }
        }
    }
}
