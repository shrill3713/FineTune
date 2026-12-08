import SwiftUI

@MainActor
struct UpdatesTab: View {
    @ObservedObject var updateManager: UpdateManager
    var body: some View {
        ScrollView {
            SettingsSection(String(localized: "Downloads")) {
                SettingsRow(String(localized: "FineTune Scroll releases"), description: String(localized: "Download updates from GitHub. Automatic updates are disabled for this preview.")) {
                    Button(String(localized: "Open GitHub Releases")) { updateManager.checkForUpdates() }
                        .buttonStyle(.bordered)
                }
            }
            .padding(20)
        }
    }
}
