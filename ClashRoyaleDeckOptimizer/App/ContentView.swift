import SwiftUI

struct ContentView: View {
    @State private var playerTag = ""
    @State private var selectedStyle: PlayStyle = .defensive
    @State private var showTagMessage = false

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("CLASH ROYALE")
                                .font(.caption.bold())
                                .tracking(2)
                                .foregroundStyle(.orange)
                            Text("Finde dein\nSiegerdeck.")
                                .font(.largeTitle.bold())
                            Text("Personalisierte Deckvorschläge auf Basis deiner Karten, Level und deines Spielstils.")
                                .foregroundStyle(.secondary)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("DEIN SPIELER-TAG")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                            TextField("#ABC123", text: $playerTag)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                                .padding()
                                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                            Button {
                                playerTag = PlayerTag.normalize(playerTag)
                                showTagMessage = true
                            } label: {
                                Label("Spieler-Tag übernehmen", systemImage: "arrow.right")
                                    .fontWeight(.bold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                                    .foregroundStyle(.black)
                            }
                            .disabled(!PlayerTag.isValid(playerTag))
                            Text("Jeder Nutzer kann seinen eigenen Spieler-Tag eingeben.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18))

                        VStack(alignment: .leading, spacing: 12) {
                            Text("DEIN SPIELSTIL").font(.caption.bold()).foregroundStyle(.secondary)
                            Picker("Spielstil", selection: $selectedStyle) {
                                ForEach(PlayStyle.allCases) { style in
                                    Text(style.title).tag(style)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            Label("Deine Analyse", systemImage: "sparkles").font(.headline)
                            FeatureLine(icon: "chart.bar", title: "Kartenlevel", detail: "Decks passend zu deinen stärksten Karten.")
                            FeatureLine(icon: "shield", title: "Deck-Balance", detail: "Win Condition, Zauber, Verteidigung und Synergien.")
                            FeatureLine(icon: "trophy", title: "Meta-Check", detail: "Vorbereitung für eine spätere Anbindung aktueller Meta-Daten.")
                        }
                    }
                    .padding()
                }
                .navigationTitle("Optimizer")
                .alert("Spieler-Tag erfasst", isPresented: $showTagMessage) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text("Der Tag \(playerTag) ist lokal übernommen. Live-Accountdaten werden erst nach Einrichtung der sicheren API-Anbindung geladen.")
                }
            }
            .tabItem { Label("Start", systemImage: "house.fill") }

            NavigationStack {
                ContentUnavailableView("Noch keine Deckdaten", systemImage: "rectangle.stack", description: Text("Nach der API-Anbindung erscheinen hier deine personalisierten Deckvorschläge."))
                    .navigationTitle("Meine Decks")
            }
            .tabItem { Label("Decks", systemImage: "rectangle.stack.fill") }

            NavigationStack {
                SettingsView()
                    .navigationTitle("Einstellungen")
            }
            .tabItem { Label("Profil", systemImage: "person.crop.circle") }
        }
        .tint(.orange)
    }
}

private struct FeatureLine: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(.orange).frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).fontWeight(.semibold)
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}
