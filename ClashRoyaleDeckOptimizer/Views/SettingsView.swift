import SwiftUI

struct SettingsView: View {
    var body: some View {
        List {
            Section("Spielerprofil") {
                Label("Eigener Spieler-Tag", systemImage: "number")
                Text("Jeder Nutzer verwaltet sein eigenes Profil. Es ist kein persönlicher Tag fest eingebaut.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section("Datenverbindung") {
                Label("Clash Royale API noch nicht verbunden", systemImage: "lock.shield")
                Text("Für echte Spielerdaten und aktuelle Meta-Daten wird ein sicherer Backend-Dienst benötigt.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section("App") {
                LabeledContent("Version", value: "0.1.0")
                LabeledContent("Mindestversion", value: "iOS 17")
            }
        }
    }
}
