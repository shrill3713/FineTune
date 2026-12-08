// FineTune/Views/Settings/Tabs/ShortcutsTab.swift
import SwiftUI
import KeyboardShortcuts

@MainActor
struct ShortcutsTab: View {
    @Bindable var settings: SettingsManager
    @Bindable var accessibility: AccessibilityPermissionService
    @Bindable var mediaKeyStatus: MediaKeyStatus
    let mediaKeyMonitor: MediaKeyMonitor
    @Bindable var barScrollMonitor: BarScrollMonitor
    let shortcutsRegistry: ShortcutsRegistry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                gesturesSection
                volumeSection
                mediaKeysSection
                hotkeysSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
        .onChange(of: settings.appSettings.mediaKeyControlEnabled) { _, _ in
            mediaKeyMonitor.reconcile()
        }
    }

    private func gestureBinding(_ key: WritableKeyPath<AppSettings, Bool>) -> Binding<Bool> {
        Binding(get: { settings.appSettings[keyPath: key] }, set: { enabled in
            settings.appSettings[keyPath: key] = enabled
            if enabled && !accessibility.isTrusted { accessibility.requestAccess() }
            barScrollMonitor.reconcile()
        })
    }

    private var gesturesSection: some View {
        SettingsSection(String(localized: "Scroll gestures")) {
            SettingsRow(String(localized: "Menu bar scrolling"), description: String(localized: "Scroll over the visible menu bar to change output volume.")) {
                Toggle(String(localized: "Menu bar scrolling"), isOn: gestureBinding(\.menuBarScrollEnabled)).labelsHidden()
            }
            SettingsRowDivider()
            SettingsRow(String(localized: "Dock scrolling"), description: String(localized: "Scroll over the visible Dock to change output volume.")) {
                Toggle(String(localized: "Dock scrolling"), isOn: gestureBinding(\.dockScrollEnabled)).labelsHidden()
            }
            Text(String(localized: "Mouse wheels only. Wheel up raises volume by 5%; wheel down lowers it. Reveal hidden bars first. Trackpads and smooth scrolling are excluded."))
                .font(.caption).foregroundStyle(.secondary).padding(16)
            if barScrollMonitor.isEnabled && !accessibility.isTrustedCached {
                AccessibilityPromptStrip(accessibility: accessibility).padding(16)
            }
            if barScrollMonitor.isOffline {
                Text(String(localized: "Scroll gestures are unavailable. Check Accessibility permission and retry.")).font(.caption).padding(16)
                Button(String(localized: "Retry scroll gestures")) { barScrollMonitor.reconcile() }.padding(16)
            }
        }
    }

    // MARK: - Volume

    private var volumeSection: some View {
        SettingsSection(String(localized: "Volume")) {
            SettingsRow(
                String(localized: "Volume Step"),
                description: String(localized: "How much each keypress changes the volume. Applies to media keys, configured hotkeys, and arrow-key nav in the popup.")
            ) {
                Picker("", selection: $settings.appSettings.volumeHotkeyStep) {
                    ForEach(VolumeHotkeyStep.allCases) { step in
                        Text(step.description).tag(step)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .fixedSize()
            }
        }
    }

    // MARK: - Media Keys

    private var mediaKeysSection: some View {
        SettingsSection(String(localized: "Media Keys")) {
            SettingsRow(
                String(localized: "Media Keys Control"),
                description: String(localized: "Use F11/F12 (or volume keys) to control FineTune")
            ) {
                Toggle("", isOn: $settings.appSettings.mediaKeyControlEnabled)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }

            if !accessibility.isTrustedCached {
                SettingsRowDivider()
                AccessibilityPromptStrip(accessibility: accessibility)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }

            if mediaKeyStatus.isOffline {
                SettingsRowDivider()
                MediaKeyOfflineCard {
                    mediaKeyMonitor.reconcile()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            if settings.appSettings.mediaKeyControlEnabled && accessibility.isTrustedCached {
                SettingsRowDivider()
                SettingsRow(
                    String(localized: "HUD Style"),
                    description: String(localized: "How the volume indicator appears")
                ) {
                    HUDStyleSegmentedControl(selection: $settings.appSettings.hudStyle)
                }
            }
        }
    }

    // MARK: - Hotkeys

    private var hotkeysSection: some View {
        SettingsSection(String(localized: "Hotkeys")) {
            ForEach(Array(ShortcutAction.allCases.enumerated()), id: \.element) { index, action in
                if index > 0 { SettingsRowDivider() }
                SettingsRow(
                    action.displayName,
                    description: description(for: action)
                ) {
                    KeyboardShortcuts.Recorder(
                        for: shortcutsRegistry.name(for: action),
                        onChange: shortcutsRegistry.recordCallback(for: action)
                    )
                }
            }
        }
    }

    private func description(for action: ShortcutAction) -> String {
        switch action {
        case .togglePopup: String(localized: "Show or hide the menu bar popup")
        case .targetAppVolumeUp: String(localized: "Raise volume for the app playing audio")
        case .targetAppVolumeDown: String(localized: "Lower volume for the app playing audio")
        case .targetAppMuteToggle: String(localized: "Mute or unmute the app playing audio")
        }
    }
}
