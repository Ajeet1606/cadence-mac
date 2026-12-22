import SwiftUI

struct AddEditSubscriptionSheet: View {
    @ObservedObject var store: SubscriptionStore
    let mode: SubscriptionStore.SheetMode
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var descriptionText: String = ""
    @State private var category: SubscriptionCategory = .software
    @State private var currency: CurrencyCode = .inr
    @State private var amountText: String = ""
    @State private var billingCycle: BillingCycle = .monthly
    @State private var customIntervalDaysText: String = "30"
    @State private var status: SubscriptionStatus = .active
    @State private var iconKey: ServiceIconKey = .generic
    @State private var manualIconChosen: Bool = false
    @State private var startDate: Date = Date()
    @State private var nextRenewalDate: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var reminderDays: Set<Int> = [7, 3, 1]
    @State private var showIconPicker: Bool = false
    @State private var showCustomReminder: Bool = false
    @State private var customReminderText: String = "14"
    @State private var validationError: String?

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        VStack(spacing: 0) {
            sheetHeader
            SectionDivider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    basicInfoSection
                    SectionDivider()
                    billingInfoSection
                    SectionDivider()
                    remindersSection

                    if let err = validationError {
                        Text(err)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(CadenceTheme.error)
                    }
                }
                .padding(CadenceTheme.spaceXL)
            }

            SectionDivider()
            sheetFooter
        }
        .frame(width: 560, height: 656)
        .background(CadenceTheme.cardBackground)
        .onAppear(perform: populateInitialValues)
    }

    private var sheetHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(isEditing ? "Edit subscription" : "Add subscription")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurface)
                Text("Track a recurring payment and configure renewal reminders.")
                    .font(.system(size: 12))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.cancelAction)
        }
        .padding(.horizontal, CadenceTheme.spaceXL)
        .padding(.vertical, CadenceTheme.spaceLG)
    }

    // MARK: - Section 1: Basic Information

    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Basic information")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Icon")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    Button {
                        showIconPicker.toggle()
                    } label: {
                        ServiceLogoView(iconKey: iconKey, category: category, containerSize: 38, useCardSurface: true)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showIconPicker, arrowEdge: .bottom) {
                        ScrollView {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 8) {
                                ForEach(ServiceIconKey.allCases) { key in
                                    Button {
                                        iconKey = key
                                        manualIconChosen = true
                                        showIconPicker = false
                                    } label: {
                                        VStack(spacing: 4) {
                                            ServiceLogoView(iconKey: key, category: category, containerSize: 32)
                                            Text(key.label)
                                                .font(.system(size: 10))
                                                .foregroundStyle(CadenceTheme.onSurfaceVariant)
                                                .lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(iconKey == key ? CadenceTheme.primaryContainer : Color.clear)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(12)
                        }
                        .frame(width: 340, height: 270)
                        .background(CadenceTheme.popoverBackground)
                    }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("Subscription name")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    TextField("e.g., Figma Professional", text: $name)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13.5))
                        .padding(.horizontal, 10)
                        .frame(height: 38)
                        .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).fill(CadenceTheme.cardBackground))
                        .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
                        .onChange(of: name) { _, newValue in
                            if !manualIconChosen {
                                iconKey = ServiceIconKey.suggest(for: newValue)
                            }
                        }
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Category")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    CadenceDropdown(
                        selection: $category,
                        options: SubscriptionCategory.allCases,
                        label: { $0.rawValue },
                        icon: { $0.symbolName },
                        height: 38,
                        fontSize: 12.5,
                        minMenuWidth: 185
                    )
                    .frame(width: 155)
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("Description (optional)")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                TextField("e.g., Design team seat billed to personal card", text: $descriptionText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12.5))
                    .padding(.horizontal, 10)
                    .frame(height: 36)
                    .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).fill(CadenceTheme.cardBackground))
                    .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
            }
        }
    }

    // MARK: - Section 2: Billing Information

    private var billingInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Billing information")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Currency")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    CadenceDropdown(
                        selection: $currency,
                        options: CurrencyCode.allCases,
                        label: { $0.displayLabel },
                        height: 36,
                        fontSize: 12.5,
                        minMenuWidth: 155
                    )
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Cost")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    TextField("1,200", text: $amountText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                        .padding(.horizontal, 10)
                        .frame(height: 36)
                        .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).fill(CadenceTheme.cardBackground))
                        .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Status")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    CadenceDropdown(
                        selection: $status,
                        options: SubscriptionStatus.allCases,
                        label: { $0.rawValue },
                        height: 36,
                        fontSize: 12.5,
                        minMenuWidth: 155
                    )
                }
                .frame(maxWidth: .infinity)
            }

            // 6-Pill Billing Frequency Grid
            VStack(alignment: .leading, spacing: 6) {
                Text("Billing frequency")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                HStack(spacing: 6) {
                    ForEach(BillingCycle.allCases) { cycle in
                        let selected = billingCycle == cycle
                        Button {
                            billingCycle = cycle
                        } label: {
                            Text(cycle.rawValue)
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(selected ? CadenceTheme.onPrimaryContainer : CadenceTheme.onSurfaceVariant)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(
                                    RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                                        .fill(selected ? CadenceTheme.primaryContainer : CadenceTheme.cardBackground)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                                        .strokeBorder(selected ? CadenceTheme.primary : CadenceTheme.outlineVariant, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if billingCycle == .custom {
                HStack(spacing: 8) {
                    Text("Repeat every")
                        .font(.system(size: 12))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    TextField("30", text: $customIntervalDaysText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5, design: .monospaced))
                        .padding(.horizontal, 8)
                        .frame(width: 64, height: 30)
                        .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).fill(CadenceTheme.cardBackground))
                        .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
                    Text("days")
                        .font(.system(size: 12))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                }
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Start date")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    CadenceDateField(date: $startDate, height: 36)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Next renewal date")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    CadenceDateField(date: $nextRenewalDate, height: 36)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - Section 3: Reminders

    private var remindersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Reminders")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                Spacer()
                Button("+ Add custom timing") {
                    showCustomReminder.toggle()
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(CadenceTheme.primary)
                .buttonStyle(.plain)
            }

            let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
            LazyVGrid(columns: columns, spacing: 8) {
                reminderOptionTile(label: "7 days before renewal", days: 7)
                reminderOptionTile(label: "3 days before renewal", days: 3)
                reminderOptionTile(label: "1 day before renewal", days: 1)
                reminderOptionTile(label: "On the renewal date", days: 0)

                ForEach(reminderDays.filter { ![7, 3, 1, 0].contains($0) }.sorted(by: >), id: \.self) { custom in
                    reminderOptionTile(label: "\(custom) days before renewal", days: custom)
                }
            }

            if showCustomReminder {
                HStack(spacing: 8) {
                    TextField("14", text: $customReminderText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5, design: .monospaced))
                        .padding(.horizontal, 8)
                        .frame(width: 60, height: 30)
                        .background(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).fill(CadenceTheme.cardBackground))
                        .overlay(RoundedRectangle(cornerRadius: CadenceTheme.radiusSM).strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1))
                    Text("days before renewal")
                        .font(.system(size: 12))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    Button("Add") {
                        if let val = Int(customReminderText.trimmingCharacters(in: .whitespaces)), val >= 0 {
                            reminderDays.insert(val)
                            showCustomReminder = false
                        }
                    }
                    .buttonStyle(CadenceSecondaryButtonStyle(compact: true))
                }
            }
        }
    }

    private func reminderOptionTile(label: String, days: Int) -> some View {
        let isOn = reminderDays.contains(days)
        return Button {
            if isOn { reminderDays.remove(days) } else { reminderDays.insert(days) }
        } label: {
            HStack {
                Text(label)
                    .font(.system(size: 12))
                    .foregroundStyle(CadenceTheme.onSurface)
                Spacer()
                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                    .font(.system(size: 14))
                    .foregroundStyle(isOn ? CadenceTheme.primary : CadenceTheme.outline)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                    .fill(CadenceTheme.tableHeaderBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusMD, style: .continuous)
                    .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Footer

    private var sheetFooter: some View {
        HStack {
            Spacer()
            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(CadenceSecondaryButtonStyle())

            Button("Save subscription") {
                save()
            }
            .buttonStyle(CadencePrimaryButtonStyle())
            .keyboardShortcut(.defaultAction)
        }
        .padding(.horizontal, CadenceTheme.spaceXL)
        .padding(.vertical, CadenceTheme.spaceMD)
        .background(CadenceTheme.tableHeaderBackground)
    }

    // MARK: - Logic

    private func populateInitialValues() {
        switch mode {
        case .add:
            currency = store.settings.defaultCurrency
            reminderDays = Set(store.settings.defaultReminderDays)
            nextRenewalDate = BillingCycle.monthly.nextDate(from: Date())
        case .edit(let sub):
            name = sub.name
            descriptionText = sub.descriptionText
            category = sub.category
            currency = sub.currency
            let rounded = sub.amount.rounded()
            amountText = abs(sub.amount - rounded) < 0.005 ? String(Int(rounded)) : String(format: "%.2f", sub.amount)
            billingCycle = sub.billingCycle
            customIntervalDaysText = String(sub.customIntervalDays ?? 30)
            status = sub.status
            iconKey = sub.iconKey
            manualIconChosen = true
            startDate = sub.startDate
            nextRenewalDate = sub.nextRenewalDate
            reminderDays = Set(sub.reminderDays)
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            validationError = "Please enter a subscription name."
            return
        }
        let sanitizedAmount = amountText
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: "£", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let amount = Double(sanitizedAmount), amount >= 0 else {
            validationError = "Please enter a valid cost amount."
            return
        }

        let customDays = billingCycle == .custom ? max(Int(customIntervalDaysText) ?? 30, 1) : nil

        switch mode {
        case .add:
            let newSub = Subscription(
                name: trimmedName,
                descriptionText: descriptionText.trimmingCharacters(in: .whitespacesAndNewlines),
                category: category,
                amount: amount,
                currency: currency,
                billingCycle: billingCycle,
                customIntervalDays: customDays,
                startDate: startDate,
                nextRenewalDate: nextRenewalDate,
                status: status,
                iconKey: iconKey,
                reminderDays: reminderDays.sorted(by: >),
                autoRenews: status == .active,
                renewalHistory: []
            )
            store.addSubscription(newSub)
        case .edit(var existing):
            existing.name = trimmedName
            existing.descriptionText = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.category = category
            existing.amount = amount
            existing.currency = currency
            existing.billingCycle = billingCycle
            existing.customIntervalDays = customDays
            existing.startDate = startDate
            existing.nextRenewalDate = nextRenewalDate
            existing.status = status
            existing.iconKey = iconKey
            existing.reminderDays = reminderDays.sorted(by: >)
            existing.autoRenews = (status == .active)
            store.updateSubscription(existing)
        }
        dismiss()
    }
}
