import SwiftUI

struct AllSubscriptionsView: View {
    enum Preset {
        case all
        case upcoming
        case inactive
    }

    @ObservedObject var store: SubscriptionStore
    let preset: Preset

    @State private var searchText: String = ""
    @State private var selectedCategory: String = "All Categories"
    @State private var selectedCycle: String = "All Cycles"
    @State private var selectedStatus: StatusFilter = .active
    @State private var sortOption: SortOption = .renewalDate
    @State private var hoveredID: UUID?

    private enum StatusFilter: String, CaseIterable, Identifiable {
        case active = "Active"
        case dueSoon = "Due Soon"
        case cancelled = "Cancelled"
        case all = "All Statuses"
        var id: String { rawValue }
    }

    private enum SortOption: String, CaseIterable, Identifiable {
        case renewalDate = "Sort: Renewal Date"
        case amountDesc = "Sort: Amount (High–Low)"
        case nameAsc = "Sort: Name (A–Z)"
        var id: String { rawValue }
    }

    private var titleText: String {
        switch preset {
        case .all: return "All Subscriptions"
        case .upcoming: return "Upcoming Renewals"
        case .inactive: return "Expired / Cancelled"
        }
    }

    private var pillText: String {
        let count = filteredSubscriptions.count
        switch preset {
        case .all: return "\(count) \(selectedStatus == .cancelled ? "cancelled" : "active")"
        case .upcoming: return "\(count) due soon"
        case .inactive: return "\(count) archived"
        }
    }

    private var filteredSubscriptions: [Subscription] {
        var list = store.subscriptions

        switch preset {
        case .all:
            switch selectedStatus {
            case .active:
                list = list.filter { $0.status == .active }
            case .dueSoon:
                list = list.filter { $0.status == .active && $0.daysUntilRenewal() <= 7 }
            case .cancelled:
                list = list.filter { $0.status != .active }
            case .all:
                break
            }
        case .upcoming:
            list = list.filter { $0.status == .active && $0.daysUntilRenewal() <= 7 }
        case .inactive:
            list = list.filter { $0.status != .active }
        }

        if selectedCategory != "All Categories" {
            list = list.filter { $0.category.rawValue == selectedCategory }
        }

        if selectedCycle != "All Cycles" {
            list = list.filter { $0.billingCycle.rawValue == selectedCycle }
        }

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.name.lowercased().contains(q)
                    || $0.category.rawValue.lowercased().contains(q)
                    || $0.descriptionText.lowercased().contains(q)
            }
        }

        switch sortOption {
        case .renewalDate:
            list.sort { $0.daysUntilRenewal() < $1.daysUntilRenewal() }
        case .amountDesc:
            list.sort { $0.monthlyEquivalent > $1.monthlyEquivalent }
        case .nameAsc:
            list.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }

        return list
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CadenceTheme.spaceXL) {
                header
                toolbar
                tableCard
            }
            .frame(maxWidth: 1024, alignment: .leading)
            .padding(.horizontal, CadenceTheme.spaceSection)
            .padding(.vertical, CadenceTheme.spaceXL)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            if preset == .inactive {
                selectedStatus = .cancelled
            } else if preset == .upcoming {
                selectedStatus = .dueSoon
            } else {
                selectedStatus = .active
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text(titleText)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurface)

            Text(pillText)
                .font(.system(size: 11.5, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(preset == .upcoming ? CadenceTheme.onErrorContainer : CadenceTheme.onPrimaryContainer)
                .padding(.horizontal, 10)
                .padding(.vertical, 3.5)
                .background(Capsule().fill(preset == .upcoming ? CadenceTheme.errorContainer : CadenceTheme.primaryContainer))

            Spacer()

            Button {
                store.presentingSheet = .add
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Add subscription")
                }
            }
            .buttonStyle(CadencePrimaryButtonStyle())
        }
    }

    private var toolbar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                TextField("Search subscriptions...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12.5))
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: 320)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(CadenceTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
            )

            Spacer()

            CadenceDropdown(
                selection: $selectedCategory,
                options: ["All Categories"] + SubscriptionCategory.allCases.map(\.rawValue),
                label: { $0 },
                icon: { value in
                    SubscriptionCategory(rawValue: value)?.symbolName ?? "square.grid.2x2"
                },
                height: 32,
                fontSize: 12,
                horizontalPadding: 10,
                minMenuWidth: 175
            )
            .frame(width: 148)

            CadenceDropdown(
                selection: $selectedCycle,
                options: ["All Cycles"] + BillingCycle.allCases.map(\.rawValue),
                label: { $0 },
                height: 32,
                fontSize: 12,
                horizontalPadding: 10,
                minMenuWidth: 135
            )
            .frame(width: 112)

            if preset == .all {
                CadenceDropdown(
                    selection: $selectedStatus,
                    options: StatusFilter.allCases,
                    label: { $0.rawValue },
                    height: 32,
                    fontSize: 12,
                    horizontalPadding: 10,
                    minMenuWidth: 135
                )
                .frame(width: 108)
            }

            CadenceDropdown(
                selection: $sortOption,
                options: SortOption.allCases,
                label: { $0.rawValue },
                height: 32,
                fontSize: 12,
                horizontalPadding: 10,
                minMenuWidth: 190
            )
            .frame(width: 172)
        }
    }

    private var tableCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text("Service").frame(maxWidth: .infinity, alignment: .leading)
                Text("Category").frame(width: 120, alignment: .leading)
                Text("Amount").frame(width: 96, alignment: .leading)
                Text("Billing Cycle").frame(width: 96, alignment: .leading)
                Text("Next Renewal").frame(width: 115, alignment: .leading)
                Text("Status").frame(width: 130, alignment: .leading)
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(CadenceTheme.onSurfaceVariant)
            .padding(.horizontal, CadenceTheme.spaceLG)
            .padding(.vertical, 11)
            .background(CadenceTheme.tableHeaderBackground)

            SectionDivider()

            let rows = filteredSubscriptions
            if rows.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: preset == .upcoming ? "checkmark.seal" : "tray")
                        .font(.system(size: 24))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    Text("No matching subscriptions")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(CadenceTheme.onSurface)
                    Text(preset == .inactive ? "Cancelled or expired subscriptions will appear here." : "Try adjusting your search or filter selections.")
                        .font(.system(size: 12))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                }
                .padding(.vertical, 48)
                .frame(maxWidth: .infinity)
            } else {
                ForEach(Array(rows.enumerated()), id: \.element.id) { idx, sub in
                    Button {
                        store.selectedSubscriptionID = sub.id
                    } label: {
                        HStack(spacing: 12) {
                            HStack(spacing: 12) {
                                ServiceLogoView(iconKey: sub.iconKey, category: sub.category, containerSize: 28)
                                Text(sub.name)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(CadenceTheme.onSurface)
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Text(sub.category.rawValue)
                                .font(.system(size: 12))
                                .foregroundStyle(CadenceTheme.onSurfaceVariant)
                                .frame(width: 120, alignment: .leading)

                            Text(sub.currency.format(sub.amount))
                                .font(.system(size: 13.5))
                                .monospacedDigit()
                                .foregroundStyle(CadenceTheme.onSurface)
                                .frame(width: 96, alignment: .leading)

                            Text(sub.billingCycle.rawValue)
                                .font(.system(size: 12))
                                .foregroundStyle(CadenceTheme.onSurfaceVariant)
                                .frame(width: 96, alignment: .leading)

                            Text(formattedDate(sub.nextRenewalDate))
                                .font(.system(size: 12))
                                .monospacedDigit()
                                .foregroundStyle(CadenceTheme.onSurfaceVariant)
                                .frame(width: 115, alignment: .leading)

                            UrgencyBadge(text: sub.statusBadgeLabel(), urgency: sub.urgency())
                                .frame(width: 130, alignment: .leading)
                        }
                        .padding(.horizontal, CadenceTheme.spaceLG)
                        .padding(.vertical, 12)
                        .background(hoveredID == sub.id ? CadenceTheme.rowHover : Color.clear)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .onHover { hovering in
                        hoveredID = hovering ? sub.id : (hoveredID == sub.id ? nil : hoveredID)
                    }

                    if idx < rows.count - 1 {
                        SectionDivider()
                    }
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous)
                .fill(CadenceTheme.cardBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous)
                .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
        )
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }
}
