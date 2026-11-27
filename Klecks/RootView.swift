import SwiftUI

enum AppTab: CaseIterable {
    case learn, pet, profile

    var label: String {
        switch self {
        case .learn: return "Lernen"
        case .pet: return "Klecks"
        case .profile: return "Profil"
        }
    }

    var icon: String {
        switch self {
        case .learn: return "book.pages"
        case .pet: return "drop"
        case .profile: return "person"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab: AppTab = .learn
    private let ticker = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch tab {
                case .learn: LearnView(openPet: { tab = .pet })
                case .pet: PetView()
                case .profile: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                TabBar(tab: $tab, petBadge: store.needsAttention)
            }

            if let toast = store.toast {
                ToastView(toast: toast)
                    .padding(.top, 6)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .onReceive(ticker) { _ in store.tick() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.tick()
                store.syncPetNotifications()
            }
        }
    }
}

/// Schwebende Leiste mit Tintenpunkt unter dem aktiven Reiter.
struct TabBar: View {
    @Binding var tab: AppTab
    var petBadge: Bool
    @Namespace private var dot

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { t in
                let selected = tab == t
                Button {
                    if tab != t {
                        Haptics.select()
                        SoundFX.shared.play(.tap)
                    }
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { tab = t }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: selected ? t.icon + ".fill" : t.icon)
                            .font(.system(size: 20, weight: .medium))
                            .overlay(alignment: .topTrailing) {
                                if t == .pet && petBadge {
                                    Circle().fill(Theme.coral)
                                        .frame(width: 9, height: 9)
                                        .offset(x: 5, y: -2)
                                }
                            }
                        Text(t.label)
                            .font(.klecks(11, selected ? .semibold : .medium))
                        ZStack {
                            if selected {
                                Capsule().fill(Theme.accent)
                                    .frame(width: 16, height: 3)
                                    .matchedGeometryEffect(id: "dot", in: dot)
                            }
                        }
                        .frame(height: 3)
                    }
                    .foregroundStyle(selected ? Theme.accent : Theme.inkSoft)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(t.label)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Theme.surface)
                .shadow(color: Color.black.opacity(0.1), radius: 16, y: 6)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }
}
