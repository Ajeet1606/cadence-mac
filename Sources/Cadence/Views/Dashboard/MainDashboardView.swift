import SwiftUI

struct MainDashboardView: View {
    @ObservedObject var store: SubscriptionStore

    private var preferredScheme: ColorScheme? {
        switch store.settings.appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            VerticalDivider()
            workspace
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(CadenceTheme.surface)
        }
        .background(CadenceTheme.surface)
        .preferredColorScheme(preferredScheme)
        .sheet(item: $store.presentingSheet) { mode in
            AddEditSubscriptionSheet(store: store, mode: mode)
                .preferredColorScheme(preferredScheme)
        }
    }

    // MARK: - Persistent macOS Sidebar

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Brand header left-aligned below native window traffic lights
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(CadenceTheme.primary)
                    CadenceMark(color: CadenceTheme.onPrimary, size: 12.5)
                }
                .frame(width: 22, height: 22)

                Text("Cadence")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 38)
            .padding(.bottom, 18)

            // Primary Navigation
            VStack(spacing: 3) {
                ForEach(SidebarDestination.allCases) { item in
                    sidebarItem(item)
                }
            }
            .padding(.horizontal, 10)

            Spacer()

            // Quiet Menu Bar Status Footer
            HStack(spacing: 10) {
                Circle()
                    .fill(CadenceTheme.success)
                    .frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Menu bar active")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurface)
                        .lineLimit(1)
                    Text("Synced \(syncedDateLabel)")
                        .font(.system(size: 11))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                    .fill(CadenceTheme.subtleContainer)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                    .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
            )
            .padding(12)
        }
        .frame(width: 240)
        .frame(maxHeight: .infinity)
        .background(CadenceTheme.sidebarBackground)
    }

    private func sidebarItem(_ item: SidebarDestination) -> some View {
        let isSelected = store.activeDestination == item && (store.selectedSubscriptionID == nil || item == .allSubscriptions)

        return Button {
            store.selectedSubscriptionID = nil
            store.activeDestination = item
        } label: {
            HStack(spacing: 9) {
                Image(systemName: item.symbolName)
                    .font(.system(size: 13.5, weight: isSelected ? .semibold : .regular))
                    .frame(width: 18)
                Text(item.rawValue)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                    .layoutPriority(1)
                Spacer(minLength: 6)

                if item == .allSubscriptions {
                    StatusCountPill(count: store.activeSubscriptions.count, urgent: false)
                        .fixedSize()
                } else if item == .upcomingRenewals && store.dueSoonCount > 0 {
                    StatusCountPill(count: store.dueSoonCount, urgent: true)
                        .fixedSize()
                }
            }
            .foregroundStyle(isSelected ? CadenceTheme.onPrimaryContainer : CadenceTheme.onSurfaceVariant)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(isSelected ? CadenceTheme.primaryContainer : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Main Workspace Router

    @ViewBuilder
    private var workspace: some View {
        if let selected = store.subscription(by: store.selectedSubscriptionID) {
            SubscriptionDetailView(
                store: store,
                subscription: selected,
                onBack: {
                    store.selectedSubscriptionID = nil
                }
            )
        } else {
            switch store.activeDestination {
            case .overview:
                OverviewView(store: store)
            case .allSubscriptions:
                AllSubscriptionsView(store: store, preset: .all)
            case .upcomingRenewals:
                AllSubscriptionsView(store: store, preset: .upcoming)
            case .expiredCancelled:
                AllSubscriptionsView(store: store, preset: .inactive)
            case .settings:
                SettingsView(store: store)
            }
        }
    }

    private var syncedDateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: store.lastUpdated)
    }
}
