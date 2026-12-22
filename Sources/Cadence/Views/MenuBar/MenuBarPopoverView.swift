import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var store: SubscriptionStore
    var onOpenDashboard: () -> Void
    var onOpenSettings: () -> Void
    var onAddSubscription: () -> Void
    var onSelectSubscription: (UUID) -> Void
    var onViewAll: () -> Void
    var onQuit: () -> Void

    @State private var hoveredID: UUID?
    @State private var mode: PopoverMode = .defaultList

    private enum PopoverMode: String, CaseIterable {
        case defaultList = "Upcoming"
        case urgentFocus = "Urgent"
    }

    private var shortDateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: Date())
    }

    private var isUrgentMode: Bool {
        mode == .urgentFocus && !store.urgentSubscriptions.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            SectionDivider()

            if isUrgentMode {
                urgentBanner
                urgentList
            } else {
                summaryStrip
                SectionDivider()
                upcomingList
            }

            SectionDivider()
            footer
        }
        .frame(width: 388)
        .background(CadenceTheme.popoverBackground)
        .preferredColorScheme(preferredScheme)
    }

    private var preferredScheme: ColorScheme? {
        switch store.settings.appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(isUrgentMode ? CadenceTheme.error : CadenceTheme.primary)
                if isUrgentMode {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(CadenceTheme.onError)
                } else {
                    CadenceMark(color: CadenceTheme.onPrimary, size: 15)
                }
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 1) {
                Text("Cadence")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Text(isUrgentMode ? "\(store.urgentSubscriptions.count) renewals need attention" : shortDateString)
                    .font(.system(size: 11.5))
                    .foregroundStyle(isUrgentMode ? CadenceTheme.error : CadenceTheme.onSurfaceVariant)
            }

            Spacer(minLength: 8)

            if !store.urgentSubscriptions.isEmpty {
                Button {
                    withAnimation(.easeOut(duration: 0.14)) {
                        mode = isUrgentMode ? .defaultList : .urgentFocus
                    }
                } label: {
                    Text(isUrgentMode ? "Overview" : "Urgent (\(store.urgentSubscriptions.count))")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(isUrgentMode ? CadenceTheme.onSurfaceVariant : CadenceTheme.onErrorContainer)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(isUrgentMode ? CadenceTheme.subtleContainer : CadenceTheme.errorContainer)
                        )
                }
                .buttonStyle(.plain)
            }

            Button(action: onOpenSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    .frame(width: 26, height: 26)
                    .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).fill(Color.clear))
            }
            .buttonStyle(.plain)
            .help("Open settings")

            Button(action: onOpenDashboard) {
                HStack(spacing: 4) {
                    Text("Dashboard")
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 10.5))
                }
            }
            .buttonStyle(CadenceSecondaryButtonStyle(compact: true, filled: true))
        }
        .padding(.horizontal, CadenceTheme.spaceLG)
        .padding(.vertical, CadenceTheme.spaceMD)
    }

    // MARK: - Summary Strip (Default Mode)

    private var summaryStrip: some View {
        HStack(spacing: 0) {
            summaryCell(label: "Active", value: "\(store.activeSubscriptions.count)", color: CadenceTheme.onSurface)
            VerticalDivider()
            summaryCell(label: "Due soon", value: "\(store.dueSoonCount)", color: store.dueSoonCount > 0 ? CadenceTheme.warning : CadenceTheme.onSurface)
            VerticalDivider()
            summaryCell(label: "Monthly", value: store.formattedMonthlyTotal, color: CadenceTheme.onSurface)
        }
        .frame(height: 52)
        .background(CadenceTheme.tableHeaderBackground)
    }

    private func summaryCell(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, CadenceTheme.spaceMD)
    }

    // MARK: - Upcoming List (Default Mode)

    private var upcomingList: some View {
        VStack(spacing: 4) {
            HStack {
                Text("Upcoming renewals")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                Spacer()
                Text("Chronological")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            }
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 2)

            let items = Array(store.activeSubscriptions.prefix(5))
            if items.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 20))
                        .foregroundStyle(CadenceTheme.success)
                    Text("No active subscriptions")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurface)
                    Text("Add one to start tracking renewals.")
                        .font(.system(size: 11.5))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ForEach(items) { sub in
                    defaultRow(sub)
                }
            }
        }
        .padding(.horizontal, CadenceTheme.spaceSM)
        .padding(.bottom, CadenceTheme.spaceSM)
    }

    private func defaultRow(_ sub: Subscription) -> some View {
        Button {
            onSelectSubscription(sub.id)
        } label: {
            HStack(spacing: 10) {
                ServiceLogoView(iconKey: sub.iconKey, category: sub.category, containerSize: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(sub.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(CadenceTheme.onSurface)
                        .lineLimit(1)
                    Text("\(sub.formattedAmount(short: false)) · \(shortMonthDay(sub.nextRenewalDate))")
                        .font(.system(size: 11.5))
                        .monospacedDigit()
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                UrgencyBadge(
                    text: sub.urgency() == .healthy ? "Renews in \(sub.daysUntilRenewal()) days" : sub.statusBadgeLabel(),
                    urgency: sub.urgency(),
                    compact: true
                )
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                    .fill(hoveredID == sub.id ? CadenceTheme.rowHover : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredID = hovering ? sub.id : (hoveredID == sub.id ? nil : hoveredID)
        }
    }

    // MARK: - Urgent Focus Mode (Matches MenuBarPopoverUrgent.html)

    private var urgentBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 14))
                .foregroundStyle(CadenceTheme.onErrorContainer)
            Text("\(store.formattedUrgent48hTotal) renewing within 48 hours")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(CadenceTheme.onErrorContainer)
                .monospacedDigit()
            Spacer()
            Text("\(store.urgentSubscriptions.count) items")
                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                .foregroundStyle(CadenceTheme.onErrorContainer)
        }
        .padding(.horizontal, CadenceTheme.spaceMD)
        .padding(.vertical, CadenceTheme.spaceSM)
        .background(
            RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                .fill(CadenceTheme.errorContainer)
        )
        .padding(.horizontal, CadenceTheme.spaceMD)
        .padding(.top, CadenceTheme.spaceMD)
    }

    private var urgentList: some View {
        VStack(spacing: 8) {
            ForEach(store.urgentSubscriptions) { sub in
                let isToday = sub.daysUntilRenewal() <= 0
                HStack(spacing: 10) {
                    ServiceLogoView(iconKey: sub.iconKey, category: sub.category, containerSize: 32, useCardSurface: true)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(sub.name)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(CadenceTheme.onSurface)
                                .lineLimit(1)
                            UrgencyBadge(text: sub.compactCountdownLabel(), urgency: sub.urgency(), compact: true)
                        }
                        Text("\(sub.formattedAmount(short: false)) · \(isToday && sub.autoRenews ? "Auto-renews tonight" : shortMonthDay(sub.nextRenewalDate))")
                            .font(.system(size: 11.5))
                            .monospacedDigit()
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    if isToday {
                        Button("Review") {
                            onSelectSubscription(sub.id)
                        }
                        .buttonStyle(CadenceSecondaryButtonStyle(compact: true))
                    } else {
                        Button("Snooze") {
                            store.snoozeSubscription(id: sub.id, days: 1)
                        }
                        .buttonStyle(CadenceSecondaryButtonStyle(compact: true))
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                        .fill(CadenceTheme.tableHeaderBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                        .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
                )
            }
        }
        .padding(CadenceTheme.spaceMD)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack(spacing: 8) {
            Button(action: onAddSubscription) {
                HStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(.system(size: 11.5, weight: .semibold))
                    Text("Add subscription")
                }
            }
            .buttonStyle(CadencePrimaryButtonStyle(compact: true))

            Spacer()

            Button(action: onViewAll) {
                Text(isUrgentMode ? "View all \(store.activeSubscriptions.count) →" : "View all subscriptions →")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(CadenceTheme.primary)
            }
            .buttonStyle(.plain)

            Menu {
                Button("Open Dashboard", action: onOpenDashboard)
                Button("Settings…", action: onOpenSettings)
                Divider()
                Button("Quit Cadence", role: .destructive, action: onQuit)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    .frame(width: 22, height: 22)
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        }
        .padding(.horizontal, CadenceTheme.spaceMD)
        .padding(.vertical, CadenceTheme.spaceSM)
        .background(CadenceTheme.tableHeaderBackground)
    }

    private func shortMonthDay(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }
}
