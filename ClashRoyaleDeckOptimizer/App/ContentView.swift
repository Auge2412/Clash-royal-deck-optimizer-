import SwiftUI

private enum RoyaleStyle {
    static let midnight = Color(red: 0.035, green: 0.055, blue: 0.12)
    static let navy = Color(red: 0.07, green: 0.13, blue: 0.25)
    static let panel = Color(red: 0.10, green: 0.18, blue: 0.31)
    static let gold = Color(red: 1.0, green: 0.76, blue: 0.22)
    static let cream = Color(red: 1.0, green: 0.94, blue: 0.72)
}

struct ContentView: View {
    @State private var playerTag = ""
    @State private var selectedStyle: PlayStyle = .defensive
    @State private var player: PlayerProfile?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedTab = 0

    private let api = HTTPPlayerAPIService(baseURL: URL(string: "https://clash-royal-deck-optimizer-production.up.railway.app")!)
    private var cards: [GameCard] { player?.gameCards ?? [] }
    private var recommendation: DeckRecommendation? { DeckRecommendationService().recommend(from: cards, playStyle: selectedStyle) }
    private var upgrades: [UpgradeRecommendation] { UpgradeRecommendationService().recommendations(cards: cards) }

    var body: some View {
        TabView(selection: $selectedTab) {
            home.tabItem { Label("Start", systemImage: "house.fill") }.tag(0)
            decks.tabItem { Label("Decks", systemImage: "rectangle.stack.fill") }.tag(1)
            upgradeView.tabItem { Label("Upgrades", systemImage: "arrow.up.circle.fill") }.tag(2)
            profileView.tabItem { Label("Profil", systemImage: "person.crop.circle.fill") }.tag(3)
        }
        .tint(RoyaleStyle.gold)
        .preferredColorScheme(.dark)
        .alert("Spielerprofil", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }

    private var home: some View {
        NavigationStack {
            ZStack {
                background
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        header
                        banner
                        playerEntry
                        if let player { profileSummary(player) }
                        styleSelector
                        if let recommendation { recommendationSummary(recommendation) }
                        else { emptyPanel("DEIN DECK", message: "Lade dein Spielerprofil, damit wir deine freigeschalteten Karten und Level analysieren.") }
                    }.padding(16).padding(.bottom, 24)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }
    }

    private var decks: some View {
        NavigationStack {
            ZStack {
                background
                ScrollView {
                    VStack(spacing: 16) {
                        pageHeader("DECK-ARENA", subtitle: "Dein bestes Deck aus deinen eigenen Karten")
                        if let result = recommendation {
                            HStack {
                                stat("SCORE", value: "\(result.score)/100", icon: "crown.fill")
                                stat("ELIXIER", value: String(format: "%.1f", result.averageElixir), icon: "drop.fill")
                                stat("KARTEN", value: "8/8", icon: "rectangle.stack.fill")
                            }
                            cardGrid(result.cards)
                            panel {
                                Text("WARUM DIESES DECK?").font(.system(size: 13, weight: .black, design: .rounded)).foregroundStyle(RoyaleStyle.cream)
                                ForEach(result.explanation, id: \.self) { Text("•  " + $0).font(.footnote).foregroundStyle(.white.opacity(0.82)) }
                                Text("Heuristische Level-/Rollenbewertung, noch keine live verifizierte Meta-Rangliste.").font(.caption2).foregroundStyle(.white.opacity(0.55))
                            }
                        } else {
                            emptyPanel("NOCH KEIN DECK", message: "Gehe zu Start und lade deinen Spieler-Tag. Mindestens acht freigeschaltete Karten werden benötigt.")
                        }
                    }.padding(16)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }
    }

    private var upgradeView: some View {
        NavigationStack {
            ZStack {
                background
                ScrollView {
                    VStack(spacing: 14) {
                        pageHeader("UPGRADE-SCHMIEDE", subtitle: "Welche Karten lohnen sich als Nächstes?")
                        if upgrades.isEmpty {
                            emptyPanel("KEINE DATEN", message: "Lade zuerst dein Spielerprofil. Danach sortieren wir Karten mit Level-Potenzial.")
                        } else {
                            ForEach(Array(upgrades.prefix(25).enumerated()), id: \.element.id) { index, item in
                                panel {
                                    HStack(spacing: 12) {
                                        ZStack {
                                            Circle().fill(index < 3 ? RoyaleStyle.gold : Color.white.opacity(0.10)).frame(width: 38, height: 38)
                                            Text("#\(index + 1)").font(.system(size: 13, weight: .black, design: .rounded)).foregroundStyle(index < 3 ? RoyaleStyle.midnight : .white)
                                        }
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(item.cardName).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundStyle(.white)
                                            Text("Aktuelles Level: \(item.currentLevel)").font(.caption).foregroundStyle(.white.opacity(0.65))
                                            Text(item.reason).font(.caption2).foregroundStyle(RoyaleStyle.cream)
                                        }
                                        Spacer()
                                        Text("\(item.priority)").font(.system(size: 17, weight: .black, design: .rounded)).foregroundStyle(RoyaleStyle.gold)
                                    }
                                }
                            }
                        }
                    }.padding(16)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }
    }

    private var profileView: some View {
        NavigationStack {
            ZStack {
                background
                ScrollView {
                    VStack(spacing: 16) {
                        pageHeader("SPIELER-KONTO", subtitle: "Dein Clash Royale Profil")
                        playerEntry
                        if let player { profileSummary(player) }
                        panel {
                            Label("Datenschutz & Sicherheit", systemImage: "lock.shield.fill").foregroundStyle(RoyaleStyle.cream)
                            Text("Dein Spieler-Tag wird nur für die Profilabfrage verwendet. Der API-Schlüssel bleibt ausschließlich auf dem Backend und ist nicht in der App gespeichert.").font(.footnote).foregroundStyle(.white.opacity(0.75))
                        }
                        panel {
                            Label("Datenstand", systemImage: "info.circle").foregroundStyle(RoyaleStyle.cream)
                            Text("Spielerdaten stammen vom verbundenen RoyaleAPI-Proxy. Meta-Ranglisten und Matchup-Daten sind noch nicht angebunden.").font(.footnote).foregroundStyle(.white.opacity(0.75))
                        }
                    }.padding(16)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }
    }

    private var background: some View {
        LinearGradient(colors: [RoyaleStyle.midnight, RoyaleStyle.navy, Color(red: 0.08, green: 0.22, blue: 0.39)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 15).fill(LinearGradient(colors: [RoyaleStyle.gold, Color.orange], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 52, height: 52)
                Image(systemName: "crown.fill").font(.system(size: 27, weight: .black)).foregroundStyle(RoyaleStyle.midnight)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("ROYAL DECK").font(.system(size: 21, weight: .black, design: .rounded)).tracking(1).foregroundStyle(.white)
                Text("DECK OPTIMIZER").font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(2.2).foregroundStyle(RoyaleStyle.gold)
            }
            Spacer()
            Image(systemName: "bolt.shield.fill").font(.system(size: 24)).foregroundStyle(RoyaleStyle.cream)
        }.padding(.vertical, 5)
    }

    private var banner: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill").font(.system(size: 24)).foregroundStyle(RoyaleStyle.gold)
            VStack(alignment: .leading, spacing: 3) {
                Text("BEREIT FÜR DIE ARENA?").font(.system(size: 12, weight: .black, design: .rounded)).foregroundStyle(RoyaleStyle.cream)
                Text("Finde ein Deck, das zu deinem Spiel passt.").font(.system(size: 11, weight: .medium, design: .rounded)).foregroundStyle(.white.opacity(0.86))
            }
            Spacer()
        }.padding(15).background(LinearGradient(colors: [Color.blue.opacity(0.55), RoyaleStyle.panel], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17)).overlay(RoundedRectangle(cornerRadius: 17).stroke(RoyaleStyle.gold.opacity(0.5), lineWidth: 1.3))
    }

    private var playerEntry: some View {
        panel {
            section("SPIELERPROFIL", subtitle: "Dein Account. Deine Karten. Dein Deck.")
            HStack {
                Image(systemName: "number").foregroundStyle(RoyaleStyle.gold)
                TextField("#DEIN SPIELER-TAG", text: $playerTag)
                    .font(.system(size: 15, weight: .bold, design: .rounded)).textInputAutocapitalization(.characters).autocorrectionDisabled().foregroundStyle(.white).tint(RoyaleStyle.gold)
                    .onChange(of: playerTag) { _, value in playerTag = value.uppercased().filter { $0.isLetter || $0.isNumber || $0 == "#" } }
            }.padding(12).background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 11))
            Button(action: loadPlayer) {
                HStack {
                    if isLoading { ProgressView().tint(RoyaleStyle.midnight) } else { Image(systemName: "person.crop.circle.badge.checkmark") }
                    Text(isLoading ? "PROFIL WIRD GELADEN…" : "SPIELERPROFIL LADEN")
                    Spacer()
                    Image(systemName: "arrow.right")
                }.font(.system(size: 12, weight: .black, design: .rounded)).foregroundStyle(RoyaleStyle.midnight).padding(14).frame(maxWidth: .infinity).background(LinearGradient(colors: [RoyaleStyle.gold, Color.orange], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 11))
            }.disabled(!PlayerTag.isValid(playerTag) || isLoading).opacity(PlayerTag.isValid(playerTag) && !isLoading ? 1 : 0.48)
            Text("Jeder Spieler kann seinen eigenen Tag eingeben.").font(.caption2).foregroundStyle(.white.opacity(0.55))
        }
    }

    private func profileSummary(_ profile: PlayerProfile) -> some View {
        panel {
            section("SPIELER GEFUNDEN", subtitle: "Live-Daten vom verbundenen Backend")
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(profile.displayName ?? "Clash Royale Spieler").font(.system(size: 18, weight: .black, design: .rounded)).foregroundStyle(.white)
                    Text("#\(profile.playerTag)").font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundStyle(RoyaleStyle.gold)
                }
                Spacer()
                Image(systemName: "checkmark.seal.fill").font(.system(size: 25)).foregroundStyle(.green)
            }
            HStack {
                stat("TROPHÄEN", value: profile.trophies.map(String.init) ?? "—", icon: "trophy.fill")
                stat("KARTEN", value: "\(profile.gameCards.count)", icon: "rectangle.stack.fill")
            }
        }
    }

    private var styleSelector: some View {
        panel {
            section("DEIN SPIELSTIL", subtitle: "Wie möchtest du Trophäen gewinnen?")
            HStack(spacing: 8) {
                styleButton(.defensive, icon: "shield.fill")
                styleButton(.balanced, icon: "scale.3d")
                styleButton(.aggressive, icon: "flame.fill")
            }
        }
    }

    private func styleButton(_ style: PlayStyle, icon: String) -> some View {
        let active = selectedStyle == style
        return Button { selectedStyle = style } label: {
            VStack(spacing: 7) {
                Image(systemName: icon).font(.system(size: 18, weight: .black))
                Text(style.title.uppercased()).font(.system(size: 9, weight: .black, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
            }.foregroundStyle(active ? RoyaleStyle.midnight : .white).frame(maxWidth: .infinity, minHeight: 62).background(active ? RoyaleStyle.gold : .white.opacity(0.08), in: RoundedRectangle(cornerRadius: 11))
        }.buttonStyle(.plain)
    }

    private func recommendationSummary(_ result: DeckRecommendation) -> some View {
        panel {
            section("DEIN NÄCHSTES DECK", subtitle: "Berechnet aus deinen freigeschalteten Karten")
            HStack {
                stat("DECK-SCORE", value: "\(result.score)/100", icon: "crown.fill")
                stat("Ø ELIXIER", value: String(format: "%.1f", result.averageElixir), icon: "drop.fill")
            }
            cardGrid(result.cards)
            Button { selectedTab = 1 } label: {
                HStack { Text("DECKDETAILS ÖFFNEN"); Spacer(); Image(systemName: "arrow.right") }
                    .font(.system(size: 12, weight: .black, design: .rounded)).foregroundStyle(RoyaleStyle.midnight).padding(13).background(RoyaleStyle.gold, in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    private func cardGrid(_ values: [GameCard]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 10) {
            ForEach(values) { card in
                VStack(spacing: 5) {
                    ZStack(alignment: .topTrailing) {
                        RoundedRectangle(cornerRadius: 10).fill(LinearGradient(colors: [card.role.color.opacity(0.95), card.role.color.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(height: 75)
                        VStack {
                            HStack { Spacer(); Text("\(card.elixirCost)").font(.system(size: 10, weight: .black)).foregroundStyle(.white).padding(5).background(Color.purple, in: Circle()) }
                            Spacer()
                            Image(systemName: card.role.symbol).font(.system(size: 25, weight: .black)).foregroundStyle(.white)
                            Spacer()
                        }.padding(6)
                    }.overlay(RoundedRectangle(cornerRadius: 10).stroke(RoyaleStyle.gold.opacity(0.65), lineWidth: 1))
                    Text(card.name).font(.system(size: 9, weight: .bold, design: .rounded)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.65)
                    Text("Lvl \(card.level)").font(.system(size: 8, weight: .semibold, design: .rounded)).foregroundStyle(RoyaleStyle.cream)
                }
            }
        }
    }

    private func stat(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(RoyaleStyle.gold)
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(.system(size: 17, weight: .black, design: .rounded)).foregroundStyle(.white)
                Text(title).font(.system(size: 8, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.55))
            }
            Spacer(minLength: 0)
        }.padding(10).frame(maxWidth: .infinity).background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 10))
    }

    private func emptyPanel(_ title: String, message: String) -> some View {
        panel {
            section(title, subtitle: message)
            Image(systemName: "rectangle.stack.badge.questionmark").font(.system(size: 34)).foregroundStyle(RoyaleStyle.gold).frame(maxWidth: .infinity).padding(.vertical, 12)
        }
    }

    private func pageHeader(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack { Text(title).font(.system(size: 21, weight: .black, design: .rounded)).foregroundStyle(.white); Spacer(); Image(systemName: "crown.fill").foregroundStyle(RoyaleStyle.gold) }
            Text(subtitle).font(.system(size: 11, weight: .medium, design: .rounded)).foregroundStyle(.white.opacity(0.62))
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8)
    }

    private func section(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 13, weight: .black, design: .rounded)).tracking(0.6).foregroundStyle(RoyaleStyle.cream)
            Text(subtitle).font(.system(size: 10, weight: .medium, design: .rounded)).foregroundStyle(.white.opacity(0.58))
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private func panel<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content).padding(15).frame(maxWidth: .infinity, alignment: .leading)
            .background(LinearGradient(colors: [RoyaleStyle.panel, RoyaleStyle.navy], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17))
            .overlay(RoundedRectangle(cornerRadius: 17).stroke(RoyaleStyle.gold.opacity(0.30), lineWidth: 1))
            .shadow(color: .black.opacity(0.20), radius: 7, y: 3)
    }

    private func loadPlayer() {
        let tag = PlayerTag.normalize(playerTag)
        guard PlayerTag.isValid(tag) else { errorMessage = "Bitte gib einen gültigen Clash-Royale-Spieler-Tag ein."; return }
        isLoading = true
        player = nil
        Task {
            do {
                let result = try await api.loadPlayer(tag: tag)
                await MainActor.run { player = result; playerTag = result.playerTag; isLoading = false }
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription; isLoading = false }
            }
        }
    }
}
