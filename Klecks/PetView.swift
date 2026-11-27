import SwiftUI

private struct MascotFrameKey: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) { value = nextValue() }
}

private struct Floater: Identifiable {
    let id = UUID()
    let text: String?
    let icon: String?
    let color: Color
    let x: CGFloat
    let y: CGFloat
}

private enum PetSheet: String, Identifiable {
    case wardrobe, shop, evolution
    var id: String { rawValue }
}

/// Klecks' Zimmer. Höchstens eine Aktion ist hervorgehoben – die, die Klecks gerade am meisten braucht.
struct PetView: View {
    @EnvironmentObject private var store: GameStore

    @State private var showFood = false
    @State private var sheet: PetSheet?
    @State private var showBlitz = false
    @State private var bathMode = false
    @State private var eating = false
    @State private var jump = false
    @State private var spin = false
    @State private var squish = false
    @State private var bubble: String?
    @State private var floaters: [Floater] = []
    @State private var gaze: CGSize = .zero
    @State private var lastDragPoint: CGPoint?
    @State private var strokeDistance: CGFloat = 0
    @State private var spongePoint: CGPoint?
    @State private var lastTickle = Date.distantPast
    @State private var foodDrag: Food?
    @State private var dragPoint: CGPoint = .zero
    @State private var mascotFrame: CGRect = .zero

    private static let tickleLines = ["Hihi, das kitzelt!", "Noch mal!", "Ich bin ein Klecks mit Köpfchen.", "Lernen macht hungrig!", "Huch!"]
    private let timeFormat = Date.FormatStyle(date: .omitted, time: .shortened).locale(Locale(identifier: "de_DE"))

    private enum Action { case feed, bath, play, sleep }

    /// Die eine Aktion, die gerade hervorgehoben wird (oder keine).
    private var suggested: Action? {
        if store.d.sleeping { return nil }
        let needs: [(Action, Double)] = [(.feed, store.d.hunger), (.bath, store.d.clean), (.sleep, store.d.energy), (.play, store.d.fun)]
        guard let lowest = needs.min(by: { $0.1 < $1.1 }), lowest.1 < 45 else { return nil }
        return lowest.0
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    room
                    statusLine
                    needs
                    actions
                    if showFood {
                        FoodTray(onFeed: { feed($0) }, onDragChanged: { food, point in
                            if foodDrag == nil { Haptics.pop() }
                            foodDrag = food
                            dragPoint = point
                            updateGazeToward(point)
                        }, onDragEnded: { food, point in
                            drop(food, at: point)
                        })
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    moreList
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
            .scrollDisabled(foodDrag != nil)

            if let food = foodDrag {
                Image(systemName: food.icon)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(food.color)
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 6)
                    .position(dragPoint)
                    .allowsHitTesting(false)
            }
        }
        .coordinateSpace(name: "pet")
        .onPreferenceChange(MascotFrameKey.self) { mascotFrame = $0 }
        .background(Theme.bg)
        .sheet(item: $sheet) { which in
            switch which {
            case .wardrobe:
                WardrobeSheet()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            case .shop:
                ShopView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            case .evolution:
                ScrollView { EvolutionList().padding(18) }
                    .background(Theme.bg)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
        .fullScreenCover(isPresented: $showBlitz) {
            BlitzView().environmentObject(store)
        }
    }

    // MARK: Kopf

    private var header: some View {
        let stage = store.stage
        return HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.d.mascotName)
                    .font(.display(32))
                    .foregroundStyle(Theme.ink)
                Text("Stufe \(stage.id + 1) · \(stage.name)")
                    .font(.klecks(14, .regular))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            HStack(spacing: 5) {
                CoinIcon(size: 17)
                Text("\(store.d.coins)")
                    .font(.klecks(15, .semibold))
                    .foregroundStyle(Theme.mustardDeep)
                    .monospacedDigit()
            }
            .accessibilityLabel("\(store.d.coins) Taler")
        }
    }

    // MARK: Zimmer

    private var currentMood: MascotMood {
        if store.d.sleeping { return .sleeping }
        if eating { return .eating }
        if jump || spin || squish { return .cheering }
        if foodDrag != nil, mascotFrame.insetBy(dx: -90, dy: -90).contains(dragPoint) { return .eating }
        return store.mascotMood
    }

    private var defaultLine: String {
        if store.d.sleeping { return "Zzz …" }
        if store.d.clean < 35 { return "Ich bin ganz voller Tintenflecken!" }
        if store.d.hunger < 30 { return "Mein Bauch knurrt …" }
        if store.d.energy < 25 { return "Ich bin sooo müde." }
        if store.d.fun < 30 { return "Mir ist langweilig. Spielen wir?" }
        if !store.didLearnToday { return "Heute schon gelernt? Ich will wachsen!" }
        return "Ich fühl mich richtig schlau!"
    }

    private var room: some View {
        ZStack {
            MascotRoom(items: store.visibleRoom, night: store.d.sleeping)
            GeometryReader { g in
                let s = g.size.width * 0.5
                let center = CGPoint(x: g.size.width / 2, y: g.size.height * 0.62)
                MascotFigure(look: store.look, mood: currentMood, size: s, growth: Mascot.growth(for: store.stage), gaze: gaze)
                    .scaleEffect(x: squish ? 1.14 : 1, y: squish ? 0.86 : 1, anchor: .bottom)
                    .rotationEffect(.degrees(spin ? 360 : 0))
                    .offset(y: jump ? -30 : 0)
                    .background(GeometryReader { mg in
                        Color.clear.preference(key: MascotFrameKey.self, value: mg.frame(in: .named("pet")))
                    })
                    .contentShape(Rectangle())
                    .gesture(petGesture(boxSize: s))
                    .simultaneousGesture(
                        TapGesture(count: 2).onEnded { doubleTap() }
                            .exclusively(before: TapGesture().onEnded { tickle() })
                    )
                    .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in hug() })
                    .overlay {
                        if bathMode, let p = spongePoint {
                            Image(systemName: "sparkles.rectangle.stack.fill")
                                .font(.system(size: 30, weight: .semibold))
                                .foregroundStyle(Color(hex: 0xF2C94C))
                                .position(p)
                                .allowsHitTesting(false)
                        }
                    }
                    .position(center)

                speech
                    .frame(maxWidth: g.size.width * 0.64)
                    .fixedSize(horizontal: false, vertical: true)
                    .position(x: g.size.width / 2, y: g.size.height * 0.14)

                ForEach(floaters) { f in
                    FloaterView(floater: f)
                        .position(x: f.x * g.size.width, y: f.y * g.size.height)
                }
            }
        }
        .aspectRatio(400.0 / 360.0, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: Theme.shadow, radius: 12, y: 6)
    }

    private var speech: some View {
        Text(bubble ?? defaultLine)
            .font(.klecks(14, .medium))
            .foregroundStyle(Color(hex: 0x1F2233))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white.opacity(0.96)))
            .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
            .animation(.easeInOut(duration: 0.2), value: bubble)
    }

    /// Eine Zeile unter dem Zimmer: Schlafstatus, Bade-Hinweis oder Gesten-Tipp.
    private var statusLine: some View {
        let text: String
        let icon: String
        if store.d.sleeping, let until = store.d.sleepUntil {
            text = "Schläft bis \(until.formatted(timeFormat)) Uhr"
            icon = "moon.zzz.fill"
        } else if bathMode {
            text = "Wische mit dem Finger über \(store.d.mascotName)"
            icon = "bubbles.and.sparkles.fill"
        } else if showFood {
            text = "Futter antippen oder auf \(store.d.mascotName) ziehen"
            icon = "hand.draw"
        } else {
            text = "Antippen, gedrückt halten oder streicheln"
            icon = "hand.tap"
        }
        return Label(text, systemImage: icon)
            .font(.klecks(13, .regular))
            .foregroundStyle(Theme.inkSoft)
            .frame(maxWidth: .infinity)
    }

    // MARK: Bedürfnisse & Aktionen

    private var needs: some View {
        HStack(spacing: 14) {
            MiniNeed(icon: "fork.knife", value: store.d.hunger, color: Theme.history, label: "Hunger")
            MiniNeed(icon: "face.smiling", value: store.d.fun, color: Theme.rose, label: "Laune")
            MiniNeed(icon: "bolt.fill", value: store.d.energy, color: Theme.mustardDeep, label: "Energie")
            MiniNeed(icon: "bubbles.and.sparkles", value: store.d.clean, color: Theme.sky, label: "Sauberkeit")
        }
        .padding(14)
        .paperCard()
    }

    private var actions: some View {
        HStack(spacing: 10) {
            ActionCircle(title: "Füttern", icon: "fork.knife", highlighted: suggested == .feed, active: showFood) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    showFood.toggle()
                    bathMode = false
                }
            }
            ActionCircle(title: "Baden", icon: "bubbles.and.sparkles.fill", highlighted: suggested == .bath, active: bathMode) {
                if store.d.sleeping { say("Psst … ich schlafe."); return }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    bathMode.toggle()
                    showFood = false
                }
                if bathMode { say(store.d.clean >= 99 ? "Ich bin doch schon sauber!" : "Schrubb mich!") }
            }
            ActionCircle(title: "Spielen", icon: "bolt.circle.fill", highlighted: suggested == .play, active: false) {
                if store.d.sleeping {
                    say("Psst … ich schlafe.")
                } else if store.d.energy < 10 {
                    say("Zu müde zum Spielen.")
                } else {
                    showBlitz = true
                }
            }
            ActionCircle(title: store.d.sleeping ? "Wecken" : "Schlafen", icon: store.d.sleeping ? "sun.max.fill" : "moon.zzz.fill",
                         highlighted: suggested == .sleep, active: false) {
                withAnimation(.easeInOut(duration: 0.5)) { store.toggleSleep() }
                bathMode = false
                showFood = false
                if store.d.sleeping {
                    Haptics.sleepy()
                    bubble = nil
                } else {
                    Haptics.bump()
                    say("Gähn … guten Morgen!")
                }
            }
        }
    }

    private var moreList: some View {
        VStack(spacing: 0) {
            moreRow("Garderobe", icon: "tshirt", sheet: .wardrobe)
            Divider().padding(.leading, 52)
            moreRow("Laden", icon: "bag", sheet: .shop)
            Divider().padding(.leading, 52)
            moreRow("Entwicklung", icon: "sparkles", sheet: .evolution)
        }
        .paperCard()
    }

    private func moreRow(_ title: String, icon: String, sheet target: PetSheet) -> some View {
        Button {
            sheet = target
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 24)
                Text(title)
                    .font(.klecks(16, .regular))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.lockedDark)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .buttonStyle(RowButtonStyle())
    }

    // MARK: Gesten

    private func petGesture(boxSize s: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 3)
            .onChanged { v in
                let c = CGPoint(x: s / 2, y: s / 2)
                withAnimation(.easeOut(duration: 0.08)) {
                    gaze = CGSize(width: (v.location.x - c.x) / (s / 2), height: (v.location.y - c.y) / (s / 2))
                }
                if let last = lastDragPoint {
                    strokeDistance += hypot(v.location.x - last.x, v.location.y - last.y)
                }
                lastDragPoint = v.location
                guard !store.d.sleeping else { return }
                if bathMode {
                    spongePoint = v.location
                    if strokeDistance > 22 {
                        strokeDistance = 0
                        Haptics.bubble()
                        addFloater(icon: "circle", color: Theme.sky, x: CGFloat.random(in: 0.3...0.7), y: CGFloat.random(in: 0.45...0.8))
                        if store.scrub(2.2) {
                            bathMode = false
                            spongePoint = nil
                            Haptics.celebrate()
                            SoundFX.shared.play(.complete)
                            say("Blitzblank! Danke!")
                        }
                    }
                } else if strokeDistance > 90 {
                    strokeDistance = 0
                    Haptics.stroke()
                    store.pet()
                    addFloater(icon: "heart.fill", color: Theme.rose, x: CGFloat.random(in: 0.35...0.65), y: 0.42)
                }
            }
            .onEnded { _ in
                lastDragPoint = nil
                strokeDistance = 0
                spongePoint = nil
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { gaze = .zero }
            }
    }

    private func updateGazeToward(_ point: CGPoint) {
        guard mascotFrame != .zero else { return }
        let dx = (point.x - mascotFrame.midX) / max(mascotFrame.width, 1) * 2
        let dy = (point.y - mascotFrame.midY) / max(mascotFrame.height, 1) * 2
        gaze = CGSize(width: max(-1, min(1, dx)), height: max(-1, min(1, dy)))
    }

    // MARK: Interaktion

    private func say(_ text: String, duration: Double = 2.6) {
        bubble = text
        let current = text
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            if bubble == current { bubble = nil }
        }
    }

    private func addFloater(text: String? = nil, icon: String? = nil, color: Color, x: CGFloat, y: CGFloat) {
        let f = Floater(text: text, icon: icon, color: color, x: x, y: y)
        floaters.append(f)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            floaters.removeAll { $0.id == f.id }
        }
    }

    private func tickle() {
        guard !store.d.sleeping else {
            Haptics.tap()
            say("Zzz … lass mich schlafen.")
            return
        }
        SoundFX.shared.play(.pop)
        Haptics.purr()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.45)) { jump = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { jump = false }
        }
        if Date().timeIntervalSince(lastTickle) > 3 {
            store.tickle()
            lastTickle = Date()
        }
        if Int.random(in: 0..<3) == 0 {
            Haptics.pageFlip()
            say("Wusstest du? " + store.randomFact(), duration: 6)
        } else {
            say(Self.tickleLines.randomElement() ?? "Hihi!")
        }
    }

    private func doubleTap() {
        guard !store.d.sleeping else { return }
        Haptics.combo(4)
        SoundFX.shared.play(.levelUp)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { jump = true }
        withAnimation(.easeInOut(duration: 0.6)) { spin = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            spin = false
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { jump = false }
        }
        store.tickle()
        say("Salto!")
    }

    private func hug() {
        guard !store.d.sleeping else { return }
        Haptics.purr()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { squish = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) { squish = false }
        }
        store.hug()
        for i in 0..<3 {
            addFloater(icon: "heart.fill", color: Theme.rose, x: 0.38 + CGFloat(i) * 0.12, y: 0.4)
        }
        say("Hab dich lieb!")
    }

    private func drop(_ food: Food, at point: CGPoint) {
        foodDrag = nil
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { gaze = .zero }
        if mascotFrame.insetBy(dx: -30, dy: -30).contains(point) {
            feed(food)
        } else {
            Haptics.miss()
        }
    }

    private func feed(_ food: Food) {
        if (store.d.food[food.id] ?? 0) == 0 {
            if store.buyFood(food) {
                addFloater(text: "+1 \(food.name)", color: Theme.mint, x: 0.7, y: 0.4)
            } else {
                Haptics.error()
                say("Dafür reichen die Taler nicht.")
            }
            return
        }
        switch store.feed(food) {
        case .fed:
            eating = true
            for i in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.35) {
                    SoundFX.shared.play(.chomp)
                    Haptics.chomp()
                }
            }
            addFloater(text: "+\(Int(food.hunger))", color: Theme.mint, x: 0.72, y: 0.4)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                eating = false
                say(["Mmmh, lecker!", "Danke!", "Mampf mampf!"].randomElement() ?? "Lecker!")
            }
        case .full:
            say("Ich bin pappsatt!")
        case .asleep:
            say("Zzz … erst aufwecken.")
        case .empty:
            break
        }
    }
}


// MARK: - Bausteine

private struct FloaterView: View {
    let floater: Floater
    @State private var rise = false

    var body: some View {
        Group {
            if let text = floater.text {
                Text(text).font(.display(22))
            } else if let icon = floater.icon {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold))
            }
        }
        .foregroundStyle(floater.color)
        .offset(y: rise ? -60 : 0)
        .opacity(rise ? 0 : 1)
        .scaleEffect(rise ? 1.2 : 0.6)
        .allowsHitTesting(false)
        .onAppear { withAnimation(.easeOut(duration: 1.1)) { rise = true } }
    }
}

/// Futterleiste: antippen füttert, gedrückt halten und auf Klecks ziehen geht auch.
struct FoodTray: View {
    @EnvironmentObject private var store: GameStore
    let onFeed: (Food) -> Void
    let onDragChanged: (Food, CGPoint) -> Void
    let onDragEnded: (Food, CGPoint) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Antippen oder auf \(store.d.mascotName) ziehen – ohne Vorrat wird gekauft")
                .font(.klecks(12, .medium))
                .foregroundStyle(Theme.inkSoft)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Pantry.foods) { food in
                        foodTile(food)
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 2)
            }
        }
    }

    private func foodTile(_ food: Food) -> some View {
        let count = store.d.food[food.id] ?? 0
        return VStack(spacing: 6) {
            Image(systemName: food.icon)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(food.color)
                .frame(height: 34)
            Text(food.name)
                .font(.klecks(12, .semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
            if count > 0 {
                Text("× \(count)")
                    .font(.klecks(12, .semibold))
                    .foregroundStyle(Theme.mint)
            } else {
                HStack(spacing: 3) {
                    CoinIcon(size: 13)
                    Text("\(food.price)")
                        .font(.klecks(12, .semibold))
                        .foregroundStyle(Theme.mustardDeep)
                }
            }
        }
        .frame(width: 88)
        .padding(.vertical, 12)
        .paperCard(corner: 16)
        .contentShape(Rectangle())
        .gesture(
            LongPressGesture(minimumDuration: 0.15)
                .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .named("pet")))
                .onChanged { value in
                    if case .second(true, let drag?) = value, count > 0 {
                        onDragChanged(food, drag.location)
                    }
                }
                .onEnded { value in
                    if case .second(true, let drag?) = value, count > 0 {
                        onDragEnded(food, drag.location)
                    }
                }
        )
        .simultaneousGesture(TapGesture().onEnded { onFeed(food) })
    }
}

struct EvolutionList: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "Entwicklung")
            Text("Jede abgeschlossene Lektion lässt \(store.d.mascotName) wachsen und schaltet neue Teile frei.")
                .font(.klecks(14, .regular))
                .foregroundStyle(Theme.inkSoft)
            VStack(spacing: 0) {
                ForEach(Mascot.stages) { stage in
                    EvolutionRow(stage: stage)
                    if stage.id < Mascot.stages.count - 1 { Divider().padding(.leading, 62) }
                }
            }
            .padding(.vertical, 4)
            .paperCard()
        }
    }
}

struct EvolutionRow: View {
    @EnvironmentObject private var store: GameStore
    let stage: MascotStage

    var body: some View {
        let reached = store.d.lessonsDone >= stage.at
        let isCurrent = store.stage.id == stage.id
        let nextAt = Mascot.next(after: stage)?.at ?? Int.max
        let items = Catalog.upgrades(from: stage.at, to: nextAt)
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle().fill(reached ? Theme.accent : Theme.card)
                Image(systemName: reached ? (isCurrent ? "star.fill" : "checkmark") : "lock.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(reached ? Color.white : Theme.inkSoft)
            }
            .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(stage.name)
                        .font(.display(16))
                        .foregroundStyle(reached ? Theme.ink : Theme.inkSoft)
                    Spacer()
                    Text(stage.at == 0 ? "Start" : "ab \(stage.at)")
                        .font(.klecks(12, .medium))
                        .foregroundStyle(isCurrent ? Theme.accent : Theme.inkSoft)
                }
                if !items.isEmpty {
                    Text(items.map { (item: Item) -> String in
                        store.has(item) ? item.name : "\(item.name) (\(item.unlockAt ?? 0))"
                    }.joined(separator: " · "))
                        .font(.klecks(12, .regular))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(isCurrent ? Theme.accent.opacity(0.06) : Color.clear)
    }
}

// MARK: - Garderobe

struct WardrobeSheet: View {
    @EnvironmentObject private var store: GameStore
    @State private var slot: Slot = .head

    var body: some View {
        VStack(spacing: 14) {
            Text("Garderobe")
                .font(.display(26))
                .foregroundStyle(Theme.ink)
                .padding(.top, 24)
            ZStack {
                if slot == .room {
                    MascotRoom(items: store.visibleRoom, night: false)
                        .aspectRatio(400.0 / 360.0, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .frame(height: 160)
                } else {
                    MascotFigure(look: store.look, mood: .happy, size: 160, growth: Mascot.growth(for: store.stage))
                }
            }
            .frame(height: 170)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Slot.allCases) { s in
                        Button(s.label) {
                            Haptics.select()
                            withAnimation(.easeInOut(duration: 0.2)) { slot = s }
                        }
                        .font(.klecks(14, .semibold))
                        .foregroundStyle(slot == s ? Color.white : Theme.ink)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(slot == s ? Theme.accent : Theme.card))
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 12)], spacing: 12) {
                    ForEach(Catalog.items.filter { $0.slot == slot }) { item in
                        WardrobeCell(item: item)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
        }
        .background(Theme.bg)
    }
}

struct WardrobeCell: View {
    @EnvironmentObject private var store: GameStore
    let item: Item

    var body: some View {
        let owned = store.has(item)
        let on = store.isEquipped(item)
        Button {
            guard owned else {
                Haptics.error()
                return
            }
            Haptics.pop()
            SoundFX.shared.play(.pop)
            store.toggleEquip(item)
        } label: {
            VStack(spacing: 6) {
                ItemPreview(item: item, size: 64)
                    .opacity(owned ? 1 : 0.35)
                Text(item.name)
                    .font(.klecks(12, .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Group {
                    if on {
                        Text("Angelegt").foregroundStyle(Theme.mint)
                    } else if owned {
                        Text("Anlegen").foregroundStyle(Theme.accent)
                    } else if let u = item.unlockAt {
                        Label("ab \(u) Lekt.", systemImage: "lock.fill").foregroundStyle(Theme.inkSoft)
                    } else {
                        Label("Im Laden", systemImage: "bag.fill").foregroundStyle(Theme.inkSoft)
                    }
                }
                .font(.klecks(11, .semibold))
                .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
        .buttonStyle(CardButtonStyle(tint: on ? Theme.mint.opacity(0.08) : .clear, stroke: on ? Theme.mint : Theme.line))
    }
}

/// Kleine Bedürfnis-Anzeige: Symbol über einem kurzen Balken.
struct MiniNeed: View {
    let icon: String
    let value: Double
    let color: Color
    let label: String

    var body: some View {
        let low = value < 30
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(low ? Theme.coral : color)
            InkProgress(value: value / 100, color: low ? Theme.coral : color, height: 4)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(Int(value)) Prozent")
    }
}

/// Runder Aktionsknopf. Nur der hervorgehobene ist gefüllt.
struct ActionCircle: View {
    let title: String
    let icon: String
    let highlighted: Bool
    let active: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            SoundFX.shared.play(.tap)
            action()
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(highlighted ? Theme.accent : (active ? Theme.accent.opacity(0.12) : Theme.surface))
                        .shadow(color: highlighted ? Theme.accent.opacity(0.3) : Theme.shadow, radius: 8, y: 4)
                    Circle()
                        .strokeBorder(active && !highlighted ? Theme.accent : Theme.line, lineWidth: active && !highlighted ? 1.5 : 1)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(highlighted ? Color.white : Theme.accent)
                }
                .frame(width: 58, height: 58)
                Text(title)
                    .font(.klecks(12, highlighted ? .semibold : .regular))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
