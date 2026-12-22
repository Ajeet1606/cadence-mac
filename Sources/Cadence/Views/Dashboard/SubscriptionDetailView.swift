import SwiftUI

struct SubscriptionDetailView: View {
    @ObservedObject var store: SubscriptionStore
    let subscription: Subscription
    var onBack: () -> Void

    @State private var confirmDelete = false

    private var urgency: UrgencyLevel { subscription.urgency() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CadenceTheme.spaceXL) {
                backLink
                headerCard
                attributesGrid
                lowerGrid
                destructiveFooter
            }
            .frame(maxWidth: 920, alignment: .leading)
            .padding(.horizontal, CadenceTheme.spaceSection)
            .padding(.vertical, CadenceTheme.spaceXL)
            .frame(maxWidth: .infinity)
        }
        .alert("Delete \(subscription.name)?", isPresented: $confirmDelete) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                store.deleteSubscription(id: subscription.id)
                onBack()
            }
        } message: {
            Text("This removes the subscription and its renewal history from this Mac.")
        }
    }

    private var backLink: some View {
        Button(action: onBack) {
            HStack(spacing: 6) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 12.5, weight: .medium))
                Text("Back to \(store.activeDestination.rawValue)")
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(CadenceTheme.onSurfaceVariant)
        }
        .buttonStyle(.plain)
    }

    private var headerCard: some View {
        HStack(spacing: 16) {
            ServiceLogoView(iconKey: subscription.iconKey, category: subscription.category, containerSize: 56)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 10) {
                    Text(subscription.name)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(CadenceTheme.onSurface)
                    UrgencyBadge(text: subscription.statusBadgeLabel(), urgency: urgency)
                }
                if !subscription.descriptionText.isEmpty {
                    Text(subscription.descriptionText)
                        .font(.system(size: 12.5))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                }
            }

            Spacer()

            HStack(spacing: 8) {
                Button("Update renewal date") {
                    store.markRenewed(id: subscription.id)
                }
                .buttonStyle(CadencePrimaryButtonStyle())

                Button("Edit") {
                    store.presentingSheet = .edit(subscription)
                }
                .buttonStyle(CadenceSecondaryButtonStyle())
            }
        }
        .cadenceCard(padding: CadenceTheme.spaceXL)
    }

    private var attributesGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ]

        return LazyVGrid(columns: columns, spacing: 16) {
            attributeCard(label: "Amount", value: subscription.currency.format(subscription.amount), valueColor: CadenceTheme.onSurface)
            attributeCard(
                label: "Billing frequency",
                value: subscription.billingCycle == .custom ? "Every \(subscription.customIntervalDays ?? 30)d" : subscription.billingCycle.rawValue,
                valueColor: CadenceTheme.onSurface
            )
            attributeCard(
                label: "Next renewal",
                value: formattedDate(subscription.nextRenewalDate),
                valueColor: urgency == .urgent || urgency == .overdue ? CadenceTheme.error : CadenceTheme.onSurface
            )
            attributeCard(
                label: "Category & Start",
                value: "\(subscription.category.rawValue) · \(formattedDate(subscription.startDate))",
                valueColor: CadenceTheme.onSurface,
                compactFont: true
            )
        }
    }

    private func attributeCard(label: String, value: String, valueColor: Color, compactFont: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)
            Text(value)
                .font(.system(size: compactFont ? 14.5 : 18, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(valueColor)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .cadenceCard(padding: CadenceTheme.spaceLG)
    }

    private var lowerGrid: some View {
        HStack(alignment: .top, spacing: 16) {
            remindersCard
            historyCard
        }
    }

    private var remindersCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Configured reminders")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Spacer()
                Button("Edit reminders") {
                    store.presentingSheet = .edit(subscription)
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(CadenceTheme.primary)
                .buttonStyle(.plain)
            }

            let sortedDays = subscription.reminderDays.sorted(by: >)
            if sortedDays.isEmpty {
                Text("No reminders configured for this subscription.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 8) {
                    ForEach(sortedDays, id: \.self) { days in
                        HStack {
                            Text(reminderLabel(for: days))
                                .font(.system(size: 12.5))
                                .foregroundStyle(CadenceTheme.onSurface)
                            Spacer()
                            Text("Enabled")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(CadenceTheme.onSuccessContainer)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(CadenceTheme.successContainer))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                                .fill(CadenceTheme.tableHeaderBackground)
                        )
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .cadenceCard(padding: CadenceTheme.spaceLG)
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Renewal history")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurface)

            if subscription.renewalHistory.isEmpty {
                Text("No past renewals recorded yet.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(subscription.renewalHistory.enumerated()), id: \.element.id) { idx, entry in
                        HStack {
                            Text("\(entry.note ?? "Renewed") for \(entry.currency.format(entry.amount))")
                                .font(.system(size: 12.5))
                                .foregroundStyle(CadenceTheme.onSurface)
                            Spacer()
                            Text(formattedDate(entry.date))
                                .font(.system(size: 11.5, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(CadenceTheme.onSurfaceVariant)
                        }
                        .padding(.vertical, 9)

                        if idx < subscription.renewalHistory.count - 1 {
                            SectionDivider()
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .cadenceCard(padding: CadenceTheme.spaceLG)
    }

    private var destructiveFooter: some View {
        VStack(spacing: 16) {
            SectionDivider()
            HStack {
                Button(subscription.status == .active ? "Mark as cancelled" : "Reactivate subscription") {
                    store.toggleCancelled(id: subscription.id)
                }
                .buttonStyle(CadenceSecondaryButtonStyle())

                Spacer()

                Button("Delete subscription") {
                    confirmDelete = true
                }
                .buttonStyle(CadenceDestructiveButtonStyle())
            }
        }
    }

    private func reminderLabel(for days: Int) -> String {
        if days == 0 { return "On the renewal date" }
        if days == 1 { return "1 day before renewal" }
        return "\(days) days before renewal"
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }
}
