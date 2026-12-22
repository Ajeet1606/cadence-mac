import SwiftUI

struct OverviewView: View {
    @ObservedObject var store: SubscriptionStore
    @State private var hoveredID: UUID?

    private var fullDateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d, yyyy"
        return f.string(from: Date())
    }

    private var renewalSummaryLine: String {
        let count = store.dueWithin7DaysCount
        if count == 0 { return "No renewals due this week" }
        if count == 1 { return "1 renewal needs attention this week" }
        return "\(count) renewals need attention this week"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CadenceTheme.spaceXL) {
                header
                metricsGrid
                upcomingTableSection
                bottomAnalyticsGrid
            }
            .frame(maxWidth: 1024, alignment: .leading)
            .padding(.horizontal, CadenceTheme.spaceSection)
            .padding(.vertical, CadenceTheme.spaceXL)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Top Header

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Overview")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Text("\(fullDateString) · \(renewalSummaryLine)")
                    .font(.system(size: 12.5))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            }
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

    // MARK: - 4 Summary Metric Cards

    private var metricsGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ]

        return LazyVGrid(columns: columns, spacing: 16) {
            MetricCard(
                title: "Total active",
                value: "\(store.activeSubscriptions.count)",
                caption: "All tracked",
                systemImage: "square.stack.3d.up",
                captionColor: CadenceTheme.success,
                iconColor: CadenceTheme.primary
            )
            MetricCard(
                title: "Monthly recurring",
                value: store.formattedMonthlyTotal,
                caption: store.settings.defaultCurrency.rawValue,
                systemImage: "calendar"
            )
            MetricCard(
                title: "Yearly recurring",
                value: store.formattedYearlyTotal,
                caption: "Projected",
                systemImage: "chart.line.uptrend.xyaxis"
            )
            MetricCard(
                title: "Upcoming renewals",
                value: "\(store.dueSoonCount)",
                caption: "Within 48h",
                systemImage: "bell.badge",
                valueColor: store.dueSoonCount > 0 ? CadenceTheme.error : CadenceTheme.onSurface,
                captionColor: store.dueSoonCount > 0 ? CadenceTheme.error : CadenceTheme.onSurfaceVariant,
                iconColor: store.dueSoonCount > 0 ? CadenceTheme.error : CadenceTheme.onSurfaceVariant
            )
        }
    }

    // MARK: - Section A: Upcoming Renewals Table

    private var upcomingTableSection: some View {
        VStack(alignment: .leading, spacing: CadenceTheme.spaceMD) {
            HStack {
                Text("Upcoming renewals")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Spacer()
                Button {
                    store.activeDestination = .allSubscriptions
                } label: {
                    let count = store.activeSubscriptions.count
                    Text("View all \(count) subscription\(count == 1 ? "" : "s") →")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.primary)
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 0) {
                // Table header
                HStack(spacing: 12) {
                    Text("Service").frame(maxWidth: .infinity, alignment: .leading)
                    Text("Category").frame(width: 130, alignment: .leading)
                    Text("Amount").frame(width: 120, alignment: .leading)
                    Text("Renewal date").frame(width: 120, alignment: .leading)
                    Text("Status").frame(width: 135, alignment: .leading)
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)
                .padding(.horizontal, CadenceTheme.spaceLG)
                .padding(.vertical, 11)
                .background(CadenceTheme.tableHeaderBackground)

                SectionDivider()

                let rows = Array(store.activeSubscriptions.prefix(4))
                if rows.isEmpty {
                    Text("No active subscriptions yet. Click \"Add subscription\" to begin tracking.")
                        .font(.system(size: 13))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .center)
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
                                    .frame(width: 130, alignment: .leading)

                                Text(sub.formattedAmount(short: true))
                                    .font(.system(size: 13.5))
                                    .monospacedDigit()
                                    .foregroundStyle(CadenceTheme.onSurface)
                                    .frame(width: 120, alignment: .leading)

                                Text(formattedDate(sub.nextRenewalDate))
                                    .font(.system(size: 12))
                                    .monospacedDigit()
                                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                                    .frame(width: 120, alignment: .leading)

                                UrgencyBadge(text: sub.statusBadgeLabel(), urgency: sub.urgency())
                                    .frame(width: 135, alignment: .leading)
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
    }

    // MARK: - Bottom Grid: Spending Overview + Alerts & Recent Activity

    private var bottomAnalyticsGrid: some View {
        HStack(alignment: .top, spacing: 16) {
            spendingOverviewCard
                .frame(maxWidth: .infinity)
            VStack(spacing: 16) {
                upcomingAlertsCard
                recentActivityCard
            }
            .frame(width: 340)
        }
    }

    private var spendingOverviewCard: some View {
        let trend = store.sixMonthTrend
        let maxVal = max(trend.map(\.amount).max() ?? 1, 1)

        return VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Spending overview")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(CadenceTheme.onSurface)
                    Text("6-month recurring expense trend & category split")
                        .font(.system(size: 12))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                }
                Spacer()
                Text("\(store.formattedMonthlyTotal) / mo")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(CadenceTheme.primary)
            }

            // Minimal 6-month bar chart
            VStack(spacing: 8) {
                HStack(alignment: .bottom, spacing: 16) {
                    ForEach(Array(trend.enumerated()), id: \.offset) { _, point in
                        let hasSpend = point.amount > 0.005
                        let barHeight: CGFloat = hasSpend ? max(CGFloat(point.amount / maxVal) * 92, 10) : 3
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: hasSpend ? 4 : 1.5, style: .continuous)
                                .fill(
                                    !hasSpend
                                        ? CadenceTheme.outlineVariant.opacity(0.6)
                                        : (point.isCurrent
                                            ? CadenceTheme.primary
                                            : (point.isPrevious ? CadenceTheme.secondaryContainer : CadenceTheme.containerHigh))
                                )
                                .frame(maxWidth: 38)
                                .frame(height: barHeight)
                            Text(point.month)
                                .font(.system(size: 11.5, weight: point.isCurrent ? .semibold : .medium))
                                .foregroundStyle(point.isCurrent ? CadenceTheme.onSurface : CadenceTheme.onSurfaceVariant)
                        }
                        .frame(maxWidth: .infinity)
                        .help("\(point.month): \(store.settings.defaultCurrency.format(point.amount))")
                    }
                }
                .frame(height: 120, alignment: .bottom)
                SectionDivider()
            }

            // Category Distribution
            HStack(alignment: .top, spacing: 12) {
                ForEach(store.categoryBuckets) { bucket in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(bucket.label)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                            .lineLimit(1)
                        Text("\(store.settings.defaultCurrency.format(bucket.monthlyAmount)) (\(bucket.percentage)%)")
                            .font(.system(size: 12.5, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(CadenceTheme.onSurface)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .cadenceCard(padding: CadenceTheme.spaceLG)
    }

    private var upcomingAlertsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming alerts")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurface)

            let alerts = store.urgentSubscriptions.prefix(3)
            if alerts.isEmpty {
                Text("No urgent renewals within 48 hours.")
                    .font(.system(size: 12))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            } else {
                ForEach(Array(alerts)) { sub in
                    Button {
                        store.selectedSubscriptionID = sub.id
                    } label: {
                        HStack {
                            Text("\(sub.name) \(sub.statusBadgeLabel().lowercased())")
                                .font(.system(size: 12.5))
                                .foregroundStyle(CadenceTheme.onSurface)
                                .lineLimit(1)
                            Spacer()
                            Text(sub.currency.format(sub.amount))
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(CadenceTheme.error)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cadenceCard(padding: CadenceTheme.spaceLG)
    }

    private var recentActivityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent activity")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurface)

            let entries = store.activityLog.prefix(3)
            if entries.isEmpty {
                Text("No recent activity yet.")
                    .font(.system(size: 12))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            } else {
                ForEach(Array(entries)) { entry in
                    HStack {
                        Text(entry.message)
                            .font(.system(size: 12))
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Text(shortMonthDay(entry.date))
                            .font(.system(size: 11.5, weight: .medium))
                            .monospacedDigit()
                            .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cadenceCard(padding: CadenceTheme.spaceLG)
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }

    private func shortMonthDay(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }
}
