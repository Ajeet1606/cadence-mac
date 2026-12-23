import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var store: SubscriptionStore
    @State private var testStatusMessage: String?
    @State private var dataStatusMessage: String?
    @State private var dataStatusIsError: Bool = false
    @State private var pendingImport: CadencePersistState?
    @State private var showImportChoice: Bool = false
    @State private var showClearConfirm: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CadenceTheme.spaceXL) {
                header
                generalSection
                remindersSection
                appearanceAndCurrencyRow
                dataBackupSection
                aboutCard
            }
            .frame(maxWidth: 760, alignment: .leading)
            .padding(.horizontal, CadenceTheme.spaceSection)
            .padding(.vertical, CadenceTheme.spaceXL)
            .frame(maxWidth: .infinity)
        }
        .alert("Import Cadence backup", isPresented: $showImportChoice, presenting: pendingImport) { backup in
            Button("Merge with existing") {
                let added = store.applyBackup(backup, mode: .merge)
                setDataStatus("Merged \(added) new subscription\(added == 1 ? "" : "s") from backup.", isError: false)
                pendingImport = nil
            }
            Button("Replace all data", role: .destructive) {
                let count = store.applyBackup(backup, mode: .replace)
                setDataStatus("Imported \(count) subscription\(count == 1 ? "" : "s") (replaced existing data).", isError: false)
                pendingImport = nil
            }
            Button("Cancel", role: .cancel) {
                pendingImport = nil
            }
        } message: { backup in
            Text("Found \(backup.subscriptions.count) subscription\(backup.subscriptions.count == 1 ? "" : "s") in this backup file. Merge adds only new items; Replace overwrites your current data and settings.")
        }
        .alert("Clear all data?", isPresented: $showClearConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Clear all data", role: .destructive) {
                store.clearAllData()
                setDataStatus("All subscriptions and activity cleared.", isError: false)
            }
        } message: {
            Text("This permanently deletes all subscriptions and activity history from this Mac. Consider exporting a JSON backup first.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Settings")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurface)
            Text("Configure menu bar behavior, default reminder schedules, appearance, and currency.")
                .font(.system(size: 12.5))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)
        }
    }

    // MARK: - General

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("General")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)

            VStack(spacing: 0) {
                settingToggleRow(
                    title: "Launch at login",
                    subtitle: "Automatically start Cadence when you sign in to macOS",
                    isOn: Binding(
                        get: { store.settings.launchAtLogin },
                        set: { value in store.updateSettings { $0.launchAtLogin = value } }
                    )
                )
                SectionDivider()
                settingToggleRow(
                    title: "Start application in Menu Bar",
                    subtitle: "Run quietly in the menu bar without opening the dashboard window",
                    isOn: Binding(
                        get: { store.settings.startInMenuBar },
                        set: { value in store.updateSettings { $0.startInMenuBar = value } }
                    )
                )
                SectionDivider()
                settingToggleRow(
                    title: "Show notification badge in Menu Bar",
                    subtitle: "Display upcoming renewal count next to the menu bar icon",
                    isOn: Binding(
                        get: { store.settings.showMenuBarBadge },
                        set: { value in store.updateSettings { $0.showMenuBarBadge = value } }
                    )
                )
                SectionDivider()
                settingToggleRow(
                    title: "Open dashboard at startup",
                    subtitle: "Show the full desktop window on first launch",
                    isOn: Binding(
                        get: { store.settings.openDashboardAtStartup },
                        set: { value in store.updateSettings { $0.openDashboardAtStartup = value } }
                    )
                )
            }
            .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous).fill(CadenceTheme.cardBackground))
            .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
        }
    }

    // MARK: - Default Reminders

    private var remindersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Default reminders")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                Spacer()
                if let msg = testStatusMessage {
                    Text(msg)
                        .font(.system(size: 11.5))
                        .foregroundStyle(CadenceTheme.primary)
                }
            }

            VStack(spacing: 0) {
                settingToggleRow(
                    title: "Enable notifications globally",
                    subtitle: "Send native macOS Notification Center alerts before renewals",
                    isOn: Binding(
                        get: { store.settings.notificationsEnabled },
                        set: { value in store.updateSettings { $0.notificationsEnabled = value } }
                    )
                )
                SectionDivider()
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Default reminder schedule for new subscriptions")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(CadenceTheme.onSurface)
                        Spacer()
                        Button("Send test notification") {
                            let ok = NotificationManager.shared.sendTestNotification(for: store.activeSubscriptions.first)
                            testStatusMessage = ok ? "Test notification scheduled" : "Run Cadence.app to test system alerts"
                        }
                        .buttonStyle(CadenceSecondaryButtonStyle(compact: true))
                    }

                    HStack(spacing: 16) {
                        defaultDayCheckbox(label: "7 days before", days: 7)
                        defaultDayCheckbox(label: "3 days before", days: 3)
                        defaultDayCheckbox(label: "1 day before", days: 1)
                        defaultDayCheckbox(label: "On renewal day", days: 0)
                    }
                }
                .padding(.horizontal, CadenceTheme.spaceLG)
                .padding(.vertical, 14)
            }
            .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous).fill(CadenceTheme.cardBackground))
            .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
        }
    }

    private func defaultDayCheckbox(label: String, days: Int) -> some View {
        Toggle(isOn: Binding(
            get: { store.settings.defaultReminderDays.contains(days) },
            set: { enabled in
                store.updateSettings { s in
                    if enabled {
                        if !s.defaultReminderDays.contains(days) {
                            s.defaultReminderDays.append(days)
                            s.defaultReminderDays.sort(by: >)
                        }
                    } else {
                        s.defaultReminderDays.removeAll { $0 == days }
                    }
                }
            }
        )) {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(CadenceTheme.onSurface)
        }
        .toggleStyle(.checkbox)
        .tint(CadenceTheme.primary)
    }

    // MARK: - Appearance & Currency

    private var appearanceAndCurrencyRow: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Appearance")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)

                HStack(spacing: 4) {
                    ForEach(AppearanceMode.allCases) { mode in
                        let selected = store.settings.appearance == mode
                        Button {
                            store.updateSettings { $0.appearance = mode }
                        } label: {
                            Text(mode.rawValue)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(selected ? CadenceTheme.onPrimary : CadenceTheme.onSurfaceVariant)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(
                                    RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                                        .fill(selected ? CadenceTheme.primary : Color.clear)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous)
                        .fill(CadenceTheme.subtleContainer)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous)
                        .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
                )
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                Text("Default currency")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)

                CadenceDropdown(
                    selection: Binding(
                        get: { store.settings.defaultCurrency },
                        set: { value in store.updateSettings { $0.defaultCurrency = value } }
                    ),
                    options: CurrencyCode.allCases,
                    label: { $0.fullLabel },
                    height: 39,
                    fontSize: 12.5,
                    horizontalPadding: 12
                )
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Data & Backup

    private var dataBackupSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Data & backup")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                Spacer()
                if let msg = dataStatusMessage {
                    Text(msg)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(dataStatusIsError ? CadenceTheme.error : CadenceTheme.primary)
                }
            }

            VStack(spacing: 0) {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Import or export JSON")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(CadenceTheme.onSurface)
                        Text("Back up your subscriptions, history, and settings as a portable JSON file")
                            .font(.system(size: 12))
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        Button {
                            importJSON()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "square.and.arrow.down")
                                    .font(.system(size: 11.5, weight: .medium))
                                Text("Import JSON")
                            }
                        }
                        .buttonStyle(CadenceSecondaryButtonStyle(compact: true))

                        Button {
                            exportJSON()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 11.5, weight: .medium))
                                Text("Export JSON")
                            }
                        }
                        .buttonStyle(CadencePrimaryButtonStyle(compact: true))
                    }
                }
                .padding(.horizontal, CadenceTheme.spaceLG)
                .padding(.vertical, 13)

                SectionDivider()

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Local storage file")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(CadenceTheme.onSurface)
                        Text(store.displayStoragePath)
                            .font(.system(size: 11.5, design: .monospaced))
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer()
                    Button("Reveal in Finder") {
                        NSWorkspace.shared.activateFileViewerSelecting([store.storageURL])
                    }
                    .buttonStyle(CadenceSecondaryButtonStyle(compact: true))
                }
                .padding(.horizontal, CadenceTheme.spaceLG)
                .padding(.vertical, 13)
            }
            .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous).fill(CadenceTheme.cardBackground))
            .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
        }
    }

    private func exportJSON() {
        let panel = NSSavePanel()
        panel.title = "Export Cadence Backup"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true

        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        panel.nameFieldStringValue = "cadence-backup-\(df.string(from: Date())).json"

        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try store.exportJSONData()
            try data.write(to: url, options: .atomic)
            setDataStatus("Exported to \(url.lastPathComponent).", isError: false)
        } catch {
            setDataStatus("Export failed: \(error.localizedDescription)", isError: true)
        }
    }

    private func importJSON() {
        let panel = NSOpenPanel()
        panel.title = "Import Cadence Backup"
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let backup = try store.decodeBackup(from: url)
            pendingImport = backup
            showImportChoice = true
        } catch {
            setDataStatus("Invalid backup file — couldn't parse JSON.", isError: true)
        }
    }

    private func setDataStatus(_ message: String, isError: Bool) {
        dataStatusMessage = message
        dataStatusIsError = isError
    }

    // MARK: - About

    private var aboutCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Cadence for macOS · Version \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.1")")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Text("All subscription data is stored locally on your Mac. No cloud sync or telemetry.")
                    .font(.system(size: 12))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            }
            Spacer()
            HStack(spacing: 12) {
                Button("Clear all data") {
                    showClearConfirm = true
                }
                .buttonStyle(CadenceSecondaryButtonStyle(compact: true))
                Text("Build \(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1")")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            }
        }
        .cadenceCard(padding: CadenceTheme.spaceLG, background: CadenceTheme.tableHeaderBackground)
    }

    private func settingToggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(CadenceTheme.primary)
        }
        .padding(.horizontal, CadenceTheme.spaceLG)
        .padding(.vertical, 13)
    }
}
