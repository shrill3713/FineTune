// FineTune/Views/Settings/Tabs/GeneralTab.swift
import SwiftUI

@MainActor
struct GeneralTab: View {
    @Bindable var settings: SettingsManager
    @Bindable var languageSettings: AppLanguageSettings
    let onRestartForLanguage: () throws -> Void
    let onResetAll: () -> Void

    @State private var showResetConfirmation = false
    @State private var showLanguageRestart = false
    @State private var showLanguageError = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                generalSection
                menuBarSection
                dataSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
        .onAppear { languageSettings.refresh() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { languageSettings.refresh() }
        }
        .alert(String(localized: "Restart to change language?"), isPresented: $showLanguageRestart) {
            Button(String(localized: "Restart Now")) {
                do { try onRestartForLanguage() }
                catch { showLanguageError = true }
            }
            Button(String(localized: "Later"), role: .cancel) {}
        } message: {
            Text(String(localized: "Restarting briefly interrupts audio processing. Your other settings will be preserved."))
        }
        .alert(String(localized: "Unable to apply language change"), isPresented: $showLanguageError) {
            Button(String(localized: "OK"), role: .cancel) {}
        } message: {
            Text(String(localized: "Please try again. You can also quit and reopen the app to apply a saved language change."))
        }
        .confirmationDialog(
            String(localized: "Reset all settings?"),
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(String(localized: "Reset"), role: .destructive) { onResetAll() }
            Button(String(localized: "Cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "This cannot be undone."))
        }
    }

    // MARK: - General

    private var generalSection: some View {
        SettingsSection(String(localized: "General")) {
            SettingsRow(
                String(localized: "Launch at Login"),
                description: String(localized: "Start FineTune when you log in")
            ) {
                Toggle("", isOn: $settings.appSettings.launchAtLogin)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }
            SettingsRowDivider()
            SettingsRow(
                String(localized: "Theme"),
                description: String(localized: "Match macOS, or lock to Light or Dark")
            ) {
                ThemeTilePicker(selection: $settings.appSettings.appearance)
            }
            SettingsRowDivider()
            languageRow
            SettingsRowDivider()
            SettingsRow(
                String(localized: "Device Disconnect Alerts"),
                description: String(localized: "Show notification when an audio device disconnects")
            ) {
                Toggle("", isOn: $settings.appSettings.showDeviceDisconnectAlerts)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }
        }
    }

    private var languageRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            SettingsRow(
                String(localized: "Language"),
                description: String(localized: "Choose the app language. Changes apply after restarting.")
            ) {
                Picker(String(localized: "Language"), selection: Binding(
                    get: { languageSettings.selection },
                    set: { choice in
                        do {
                            try languageSettings.select(choice)
                            showLanguageRestart = languageSettings.isRestartRequired
                        } catch { showLanguageError = true }
                    }
                )) {
                    Text(String(localized: "System Default")).tag(AppLanguageChoice.system)
                    ForEach(SupportedAppLanguage.allCases) { language in
                        Text(verbatim: language.nativeName).tag(AppLanguageChoice.language(language))
                    }
                    if case .other(let identifier) = languageSettings.selection {
                        Text(String(localized: "Other macOS language")).tag(AppLanguageChoice.other(identifier))
                    }
                }
                .labelsHidden()
                .accessibilityLabel(String(localized: "Language"))
                .frame(maxWidth: 220)
            }
            if languageSettings.isRestartRequired {
                HStack(alignment: .top, spacing: 12) {
                    Text(String(localized: "Language change pending. Restart to apply."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(String(localized: "Restart Now")) { showLanguageRestart = true }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
    }

    // MARK: - Menu Bar

    private var menuBarSection: some View {
        SettingsSection(String(localized: "Menu Bar")) {
            SettingsRow(
                String(localized: "Icon Style"),
                description: String(localized: "How FineTune appears in your menu bar")
            ) {
                IconStyleSegmentedControl(selection: $settings.appSettings.menuBarIconStyle)
            }
            SettingsRowDivider()
            SettingsRow(
                String(localized: "Popup Size"),
                description: String(localized: "Smaller fits more on screen; larger leaves more breathing room.")
            ) {
                PopupSizeTilePicker(selection: $settings.appSettings.popupSize)
            }
        }
    }

    // MARK: - Data

    private var dataSection: some View {
        SettingsSection(String(localized: "Data")) {
            SettingsRow(
                String(localized: "Reset All Settings"),
                description: String(localized: "Clear all volumes, EQ, and device routings")
            ) {
                Button(role: .destructive) {
                    showResetConfirmation = true
                } label: {
                    Text(String(localized: "Reset"))
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .controlSize(.small)
            }
        }
    }
}
