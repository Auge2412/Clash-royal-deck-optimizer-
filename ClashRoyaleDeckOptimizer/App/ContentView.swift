import SwiftUI

private enum RoyaleStyle {
    static let midnight = Color(red: 0.035, green: 0.075, blue: 0.17)
    static let navy = Color(red: 0.055, green: 0.13, blue: 0.28)
    static let blue = Color(red: 0.12, green: 0.42, blue: 0.82)
    static let gold = Color(red: 1.0, green: 0.76, blue: 0.22)
    static let cream = Color(red: 1.0, green: 0.94, blue: 0.72)
}

struct ContentView: View {
    @State private var playerTag = ""
    @State private var selectedStyle: PlayStyle = .defensive
    @State private var showTagMessage = false

    var body: some View {
        TabView {
            NavigationStack {
                ZStack {
                    LinearGradient(colors: [RoyaleStyle.midnight, RoyaleStyle.navy, Color(red: 0.08, green: 0.20, blue: 0.39)], startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            heroHeader
                            arenaBanner
                            playerPanel
                            playStylePanel
                            deckPreview
                            analysisPanel
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                        .padding(.bottom, 28)
                    }
                }
                .toolbar(.hidden, for: .navigationBar)
                .alert("Spieler-Tag übernommen", isPresented: $showTagMessage) {
                    Button("Weiter", role: .cancel) { }
                } message: {
                    Text("Der Tag #\(playerTag) wurde geprüft. Die Live-Spielerdaten werden im nächsten Integrationsschritt über dein Backend geladen.")
                }
            }
            .tabItem { Label("Start", systemImage: "house.fill") }

            NavigationStack {
                ZStack {
                    RoyaleStyle.midnight.ignoresSafeArea()
                    ContentUnavailableView("Noch keine Decks", systemImage: "rectangle.stack.fill", description: Text("Sobald dein Spielerprofil mit dem Backend verbunden ist, erscheinen hier deine optimierten Decks."))
                        .foregroundStyle(.white)
                }
                .navigationTitle("Meine Decks")
                .toolbarColorScheme(.dark, for: .navigationBar)
            }
            .tabItem { Label("Decks", systemImage: "rectangle.stack.fill") }

            NavigationStack {
                SettingsView()
                    .scrollContentBackground(.hidden)
                    .background(RoyaleStyle.midnight)
                    .navigationTitle("Profil")
                    .toolbarColorScheme(.dark, for: .navigationBar)
            }
            .tabItem { Label("Profil", systemImage: "person.crop.circle.fill") }
        }
        .tint(RoyaleStyle.gold)
    }

    private var heroHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(LinearGradient(colors: [RoyaleStyle.gold, Color(red: 0.83, green: 0.43, blue: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 54, height: 54)
                Image(systemName: "crown.fill")
                    .font(.system(size: 27, weight: .black))
                    .foregroundStyle(RoyaleStyle.midnight)
                    .shadow(color: .black.opacity(0.25), radius: 2, y: 2)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("ROYAL DECK")
                    .font(.system(size: 21, weight: .black, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white)
                Text("DECK OPTIMIZER")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(2.4)
                    .foregroundStyle(RoyaleStyle.gold)
            }
            Spacer()
            Image(systemName: "bolt.shield.fill")
                .font(.system(size: 25))
                .foregroundStyle(RoyaleStyle.cream)
        }
        .padding(.vertical, 8)
    }

    private var arenaBanner: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(.white.opacity(0.13)).frame(width: 48, height: 48)
                Image(systemName: "trophy.fill").font(.system(size: 23)).foregroundStyle(RoyaleStyle.gold)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("BEREIT FÜR DIE ARENA?")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .tracking(0.7)
                    .foregroundStyle(RoyaleStyle.cream)
                Text("Finde ein Deck, das zu dir passt.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .black))
                .foregroundStyle(RoyaleStyle.gold)
        }
        .padding(14)
        .background(LinearGradient(colors: [Color(red: 0.13, green: 0.34, blue: 0.62), Color(red: 0.10, green: 0.20, blue: 0.39)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(RoyaleStyle.gold.opacity(0.55), lineWidth: 1.5))
        .shadow(color: .black.opacity(0.25), radius: 8, y: 5)
    }

    private var playerPanel: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle("SPIELERPROFIL", subtitle: "Dein Account. Deine Karten. Dein Deck.")

            HStack(spacing: 10) {
                Image(systemName: "number")
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(RoyaleStyle.gold)
                    .frame(width: 40, height: 44)
                    .background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 10))

                TextField("#DEIN SPIELER-TAG", text: $playerTag)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .foregroundStyle(.white)
                    .tint(RoyaleStyle.gold)
                    .onChange(of: playerTag) { _, value in
                        playerTag = value.uppercased().filter { $0.isLetter || $0.isNumber || $0 == "#" }
                    }
            }
            .padding(8)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(.white.opacity(0.12), lineWidth: 1))

            Button {
                playerTag = PlayerTag.normalize(playerTag)
                showTagMessage = true
            } label: {
                HStack {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                    Text("SPIELER PROFIL LADEN")
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 13, weight: .black, design: .rounded))
                .tracking(0.5)
                .foregroundStyle(Color(red: 0.20, green: 0.12, blue: 0.02))
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: 47)
                .background(LinearGradient(colors: [RoyaleStyle.gold, Color(red: 1.0, green: 0.57, blue: 0.12)], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(RoyaleStyle.cream.opacity(0.8), lineWidth: 1))
            }
            .disabled(!PlayerTag.isValid(playerTag))
            .opacity(PlayerTag.isValid(playerTag) ? 1 : 0.48)

            Text("Jeder Spieler kann seinen eigenen Tag verwenden.")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
        }
        .padding(16)
        .royalePanel()
    }

    private var playStylePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("DEIN SPIELSTIL", subtitle: "Wie möchtest du Trophäen gewinnen?")
            HStack(spacing: 8) {
                styleButton(.defensive, icon: "shield.fill")
                styleButton(.balanced, icon: "scale.3d")
                styleButton(.aggressive, icon: "flame.fill")
            }
        }
        .padding(16)
        .royalePanel()
    }

    private func styleButton(_ style: PlayStyle, icon: String) -> some View {
        let isSelected = selectedStyle == style
        return Button {
            selectedStyle = style
        } label: {
            VStack(spacing: 7) {
                Image(systemName: icon).font(.system(size: 19, weight: .black))
                Text(style.title.uppercased())
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(isSelected ? RoyaleStyle.midnight : .white.opacity(0.82))
            .frame(maxWidth: .infinity, minHeight: 66)
            .background(isSelected ? RoyaleStyle.gold : .white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? RoyaleStyle.cream : .white.opacity(0.12), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var deckPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("DEIN NÄCHSTES DECK", subtitle: "8 Karten. Eine Strategie.")
                Spacer()
                Text("VORSCHAU")
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .foregroundStyle(RoyaleStyle.gold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(RoyaleStyle.gold.opacity(0.13), in: Capsule())
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 9), count: 4), spacing: 10) {
                previewCard(symbol: "flame.fill", name: "ANGRIFF", color: Color(red: 0.73, green: 0.25, blue: 0.20))
                previewCard(symbol: "shield.fill", name: "DEFENSE", color: Color(red: 0.18, green: 0.42, blue: 0.76))
                previewCard(symbol: "bolt.fill", name: "ZAUBER", color: Color(red: 0.43, green: 0.27, blue: 0.72))
                previewCard(symbol: "building.2.fill", name: "GEBÄUDE", color: Color(red: 0.30, green: 0.48, blue: 0.39))
                previewCard(symbol: "hare.fill", name: "SUPPORT", color: Color(red: 0.70, green: 0.42, blue: 0.18))
                previewCard(symbol: "wind", name: "LUFT", color: Color(red: 0.20, green: 0.52, blue: 0.60))
                previewCard(symbol: "sparkles", name: "CYCLE", color: Color(red: 0.55, green: 0.32, blue: 0.62))
                previewCard(symbol: "crown.fill", name: "WIN COND.", color: Color(red: 0.72, green: 0.52, blue: 0.12))
            }
            Text("Deine echten Karten werden nach dem Profilabruf eingesetzt.")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
        }
        .padding(16)
        .royalePanel()
    }

    private func previewCard(symbol: String, name: String, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 11)
                    .fill(LinearGradient(colors: [color.opacity(0.95), color.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 11).stroke(RoyaleStyle.gold.opacity(0.7), lineWidth: 1.2)
                Image(systemName: symbol)
                    .font(.system(size: 25, weight: .black))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
            }
            .frame(height: 72)
            Text(name)
                .font(.system(size: 8, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.88))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private var analysisPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("OPTIMIERUNG", subtitle: "Mehr als nur acht zufällige Karten.")
            analysisRow(icon: "chart.bar.xaxis", title: "Kartenlevel", detail: "Nutze deine stärksten Karten.")
            analysisRow(icon: "arrow.triangle.2.circlepath", title: "Synergien", detail: "Angriff, Verteidigung und Elixier-Balance.")
            analysisRow(icon: "trophy.fill", title: "Aktuelle Meta", detail: "Empfehlungen mit verifizierten Meta-Daten.")
        }
        .padding(16)
        .royalePanel()
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .tracking(0.7)
                .foregroundStyle(RoyaleStyle.cream)
            Text(subtitle)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
        }
    }

    private func analysisRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(RoyaleStyle.gold)
                .frame(width: 30, height: 30)
                .background(RoyaleStyle.gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text(detail).font(.system(size: 10, weight: .medium, design: .rounded)).foregroundStyle(.white.opacity(0.58))
            }
            Spacer()
            Image(systemName: "checkmark.seal.fill").foregroundStyle(RoyaleStyle.gold.opacity(0.8))
        }
    }
}

private struct RoyalePanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(LinearGradient(colors: [Color(red: 0.10, green: 0.19, blue: 0.34), Color(red: 0.055, green: 0.12, blue: 0.24)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(RoyaleStyle.gold.opacity(0.32), lineWidth: 1))
            .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
    }
}

private extension View {
    func royalePanel() -> some View {
        modifier(RoyalePanelModifier())
    }
}
