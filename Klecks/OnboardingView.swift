import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: GameStore
    @State private var step = 0
    @State private var name = "Klecks"
    @State private var goal = 20
    @State private var hop = false
    @FocusState private var nameFocused: Bool

    private let goals: [(value: Int, label: String, detail: String)] = [
        (10, "Locker", "ca. 1 Lektion am Tag"),
        (20, "Normal", "ca. 2 Lektionen am Tag"),
        (30, "Ehrgeizig", "ca. 3 Lektionen am Tag"),
        (50, "Intensiv", "für echte Wissensdurstige")
    ]

    var body: some View {
        VStack(spacing: 22) {
            InkProgress(value: Double(step + 1) / 3, color: Theme.accent, height: 6)
                .padding(.top, 8)
            Spacer(minLength: 0)
            MascotFigure(look: MascotLook(), mood: step == 2 ? .cheering : .happy, size: step == 1 ? 130 : 180, growth: 0.85)
                .offset(y: hop ? -12 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: step)
            content
            Spacer(minLength: 0)
            Button(step == 2 ? "Los geht's!" : "Weiter") { advance() }
                .buttonStyle(PillButtonStyle(color: Theme.accent))
                .disabled(step == 1 && name.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(24)
        .background(Theme.bg.ignoresSafeArea())
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { hop = true }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case 0:
            VStack(spacing: 12) {
                Text("Hallo! Ich bin ein Klecks.")
                    .font(.display(30))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("Gemeinsam erkunden wir Geschichte, Geografie und Politik – Thema für Thema, in kleinen Häppchen. Mit jeder Lektion wachse ich und bekomme neue Sachen.")
                    .font(.klecks(17, .medium))
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
            }
        case 1:
            VStack(spacing: 14) {
                Text("Wie soll ich heißen?")
                    .font(.display(28))
                    .foregroundStyle(Theme.ink)
                TextField("Name", text: $name)
                    .font(.display(22))
                    .multilineTextAlignment(.center)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($nameFocused)
                    .submitLabel(.done)
                    .padding(16)
                    .paperCard(stroke: nameFocused ? Theme.blue : Theme.line)
            }
        default:
            VStack(spacing: 12) {
                Text("Dein Tagesziel")
                    .font(.display(28))
                    .foregroundStyle(Theme.ink)
                ForEach(goals.indices, id: \.self) { i in
                    let g = goals[i]
                    Button {
                        Haptics.tap()
                        goal = g.value
                    } label: {
                        HStack {
                            Text(g.label).font(.klecks(18, .heavy))
                            Spacer()
                            Text(g.detail).font(.klecks(14, .semibold)).foregroundStyle(Theme.inkSoft)
                        }
                        .foregroundStyle(goal == g.value ? Theme.green : Theme.ink)
                        .padding(16)
                    }
                    .buttonStyle(CardButtonStyle(tint: goal == g.value ? Theme.green.opacity(0.12) : .clear,
                                                 stroke: goal == g.value ? Theme.green : Theme.line))
                }
            }
        }
    }

    private func advance() {
        Haptics.bump()
        SoundFX.shared.play(.pop)
        nameFocused = false
        if step < 2 {
            withAnimation(.easeInOut(duration: 0.25)) { step += 1 }
        } else {
            store.completeOnboarding(name: name, goal: goal)
        }
    }
}
