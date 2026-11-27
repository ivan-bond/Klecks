import SwiftUI

/// Kurzer Lernparagraph, der vor einer Lektion steht. `text` darf **fett** (Markdown) enthalten.
struct ReadingCard {
    let title: String
    let icon: String
    let text: String
    let keyFact: String
}

func rc(_ title: String, _ icon: String, _ text: String, _ keyFact: String) -> ReadingCard {
    ReadingCard(title: title, icon: icon, text: text, keyFact: keyFact)
}

/// Darstellung einer Lernkarte in der Lektion.
struct ReadingCardView: View {
    let card: ReadingCard
    let color: Color
    @State private var revealed = false
    @State private var appear = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("KURZ ERKLÄRT")
                .font(.klecks(12, .semibold))
                .kerning(0.6)
                .foregroundStyle(color)

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(colors: [color, color.darker(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: color.opacity(0.3), radius: 12, y: 6)
                HStack {
                    Text(card.title)
                        .font(.display(26))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 10)
                    Image(systemName: card.icon)
                        .font(.system(size: 46, weight: .heavy))
                        .foregroundStyle(.white.opacity(0.9))
                        .rotationEffect(.degrees(appear ? 0 : -20))
                        .scaleEffect(appear ? 1 : 0.5)
                }
                .padding(20)
            }

            Text(markdown(card.text))
                .font(.system(size: 18, weight: .regular, design: .serif))
                .foregroundStyle(Theme.ink)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { revealed.toggle() }
                if revealed { Haptics.pop() } else { Haptics.tick() }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundStyle(Theme.gold)
                        .symbolEffect(.bounce, value: revealed)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Merke")
                            .font(.display(15))
                            .foregroundStyle(Theme.goldDark)
                        if revealed {
                            Text(card.keyFact)
                                .font(.klecks(16, .bold))
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        } else {
                            Text("Antippen zum Aufdecken")
                                .font(.klecks(15, .semibold))
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(CardButtonStyle(tint: Theme.gold.opacity(0.12), stroke: Theme.gold.opacity(0.7)))
        }
        .onAppear {
            Haptics.pageFlip()
            withAnimation(.spring(response: 0.6, dampingFraction: 0.55).delay(0.1)) { appear = true }
        }
    }

    private func markdown(_ s: String) -> AttributedString {
        (try? AttributedString(markdown: s)) ?? AttributedString(s)
    }
}
