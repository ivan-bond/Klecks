import SwiftUI

struct ShopView: View {
    @EnvironmentObject private var store: GameStore
    @State private var message: String?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Laden")
                    .font(.display(30))
                    .foregroundStyle(Theme.ink)
                Spacer()
                HStack(spacing: 6) {
                    CoinIcon(size: 24)
                    Text("\(store.d.coins)")
                        .font(.display(20))
                        .foregroundStyle(Theme.goldDark)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .overlay(alignment: .bottom) { Rectangle().fill(Theme.line).frame(height: 2) }

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let message {
                        Text(message)
                            .font(.klecks(15, .bold))
                            .foregroundStyle(Theme.redText)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.redSoft))
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    SectionTitle(text: "Extras")
                    VStack(spacing: 12) {
                        PowerUpRow(icon: "snowflake", color: Theme.blue, title: "Serien-Schutz",
                                   detail: "Rettet deine Serie, wenn du einen Tag aussetzt. Besitz: \(store.d.streakFreezes)/\(GameStore.maxFreezes)",
                                   price: GameStore.freezeCost, enabled: store.d.streakFreezes < GameStore.maxFreezes) {
                            attempt(store.buyFreeze())
                        }
                    }

                    SectionTitle(text: "Futter")
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Pantry.foods) { food in
                            ShopCard(title: food.name, subtitle: "Vorrat: \(store.d.food[food.id] ?? 0)", price: food.price, owned: false) {
                                Image(systemName: food.icon)
                                    .font(.system(size: 34, weight: .heavy))
                                    .foregroundStyle(food.color)
                            } action: {
                                attempt(store.buyFood(food))
                            }
                        }
                    }

                    itemSection("Kostüme", slots: [.head, .face, .neck])
                    itemSection("Felle", slots: [.skin])
                    itemSection("Zimmer", slots: [.room])

                    Text("Taler verdienst du mit Lektionen, Truhen und dem Blitzquiz. Echtes Geld gibt es hier nicht.")
                        .font(.klecks(13, .medium))
                        .foregroundStyle(Theme.inkSoft)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                }
                .padding(18)
            }
        }
        .background(Theme.bg)
    }

    private func itemSection(_ title: String, slots: [Slot]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: title)
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Catalog.items.filter { $0.price != nil && slots.contains($0.slot) }) { item in
                    let owned = store.has(item)
                    ShopCard(title: item.name,
                             subtitle: owned ? (store.isEquipped(item) ? "Angelegt" : "Tippen zum Anlegen") : item.slot.label,
                             price: item.price ?? 0, owned: owned) {
                        ItemPreview(item: item, size: 76)
                    } action: {
                        if owned {
                            Haptics.tap()
                            store.toggleEquip(item)
                        } else {
                            attempt(store.buy(item))
                        }
                    }
                }
            }
        }
    }

    private func attempt(_ success: Bool) {
        if success {
            Haptics.success()
            withAnimation { message = nil }
        } else {
            Haptics.error()
            withAnimation { message = "Nicht genug Taler – ab in die nächste Lektion!" }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation { message = nil }
            }
        }
    }
}

struct ShopCard<Preview: View>: View {
    let title: String
    let subtitle: String
    let price: Int
    let owned: Bool
    @ViewBuilder var preview: Preview
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                preview
                    .frame(height: 80)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
                Text(title)
                    .font(.klecks(15, .heavy))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(subtitle)
                    .font(.klecks(12, .bold))
                    .foregroundStyle(Theme.inkSoft)
                    .lineLimit(1)
                if owned {
                    Label("Gehört dir", systemImage: "checkmark.circle.fill")
                        .font(.klecks(14, .heavy))
                        .foregroundStyle(Theme.green)
                        .frame(height: 30)
                } else {
                    HStack(spacing: 5) {
                        CoinIcon(size: 18)
                        Text("\(price)")
                            .font(.klecks(15, .heavy))
                            .foregroundStyle(Theme.goldDark)
                    }
                    .frame(height: 30)
                }
            }
            .padding(10)
        }
        .buttonStyle(CardButtonStyle())
    }
}

struct PowerUpRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String
    let price: Int
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .heavy))
                .foregroundStyle(color)
                .frame(width: 48, height: 48)
                .background(Circle().fill(color.opacity(0.14)))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.klecks(17, .heavy))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(.klecks(13, .medium))
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 6)
            Button(action: action) {
                HStack(spacing: 4) {
                    CoinIcon(size: 16)
                    Text("\(price)")
                }
            }
            .buttonStyle(PillButtonStyle(color: Theme.mustardDeep, outline: true, fontSize: 15, expand: false, compact: true))
            .disabled(!enabled)
            .fixedSize()
        }
        .padding(12)
        .paperCard()
    }
}
