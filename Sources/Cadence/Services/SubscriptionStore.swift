import Foundation
import ServiceManagement
import SwiftUI

enum SidebarDestination: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case allSubscriptions = "All Subscriptions"
    case upcomingRenewals = "Upcoming Renewals"
    case expiredCancelled = "Expired / Cancelled"
    case settings = "Settings"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .overview: return "square.grid.2x2"
        case .allSubscriptions: return "list.bullet.rectangle"
        case .upcomingRenewals: return "calendar.badge.clock"
        case .expiredCancelled: return "clock.arrow.circlepath"
        case .settings: return "gearshape"
        }
    }
}

enum MenuBarIndicatorState {
    case normal
    case upcoming(count: Int)
    case urgent(count: Int, label: String)
    case overdue(count: Int)
}

struct CategorySpendBucket: Identifiable {
    let label: String
    let monthlyAmount: Double
    let percentage: Int
    var id: String { label }
}

@MainActor
final class SubscriptionStore: ObservableObject {
    @Published var subscriptions: [Subscription] = []
    @Published var activityLog: [ActivityEntry] = []
    @Published var settings: AppSettings = AppSettings()
    @Published var lastUpdated: Date = Date()

    // Navigation & modal state shared between menu bar popover and dashboard window
    @Published var activeDestination: SidebarDestination = .overview
    @Published var selectedSubscriptionID: UUID?
    @Published var presentingSheet: SheetMode?
    @Published var showUrgentPopoverOnly: Bool = false
    @Published var systemIsDark: Bool = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"

    var resolvedColorScheme: ColorScheme {
        switch settings.appearance {
        case .system: return systemIsDark ? .dark : .light
        case .light: return .light
        case .dark: return .dark
        }
    }

    enum SheetMode: Identifiable {
        case add
        case edit(Subscription)

        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let sub): return "edit-\(sub.id.uuidString)"
            }
        }
    }

    let storageURL: URL
    var onAppearanceChange: ((AppearanceMode) -> Void)?
    var onOpenDashboard: (() -> Void)?

    enum ImportMode {
        case merge
        case replace
    }

    init(storageURL: URL? = nil) {
        if let storageURL {
            self.storageURL = storageURL
        } else {
            let fm = FileManager.default
            let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
            let dir = appSupport.appendingPathComponent("Cadence", isDirectory: true)
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
            self.storageURL = dir.appendingPathComponent("subscriptions.json")
        }

        load()
    }

    // MARK: - Computed Metrics

    var activeSubscriptions: [Subscription] {
        subscriptions
            .filter { $0.status == .active }
            .sorted { $0.daysUntilRenewal() < $1.daysUntilRenewal() }
    }

    var inactiveSubscriptions: [Subscription] {
        subscriptions
            .filter { $0.status != .active }
            .sorted { $0.nextRenewalDate > $1.nextRenewalDate }
    }

    var urgentSubscriptions: [Subscription] {
        activeSubscriptions.filter { $0.daysUntilRenewal() <= 2 }
    }

    var upcomingSevenDaySubscriptions: [Subscription] {
        activeSubscriptions.filter { $0.daysUntilRenewal() <= 7 }
    }

    var overdueSubscriptions: [Subscription] {
        activeSubscriptions.filter { $0.daysUntilRenewal() < 0 }
    }

    /// Count of renewals due within 48 hours (matches Stitch screenshots' "3" badge)
    var dueSoonCount: Int {
        urgentSubscriptions.count
    }

    var dueWithin7DaysCount: Int {
        upcomingSevenDaySubscriptions.count
    }

    var monthlyRecurringTotal: Double {
        activeSubscriptions.reduce(0) { $0 + $1.monthlyEquivalent }
    }

    var yearlyRecurringTotal: Double {
        monthlyRecurringTotal * 12.0
    }

    var urgent48hTotal: Double {
        urgentSubscriptions.reduce(0) { $0 + $1.amount }
    }

    var formattedMonthlyTotal: String {
        settings.defaultCurrency.format(monthlyRecurringTotal)
    }

    var formattedYearlyTotal: String {
        settings.defaultCurrency.format(yearlyRecurringTotal)
    }

    var formattedUrgent48hTotal: String {
        settings.defaultCurrency.format(urgent48hTotal)
    }

    var menuBarState: MenuBarIndicatorState {
        let overdue = overdueSubscriptions
        if !overdue.isEmpty {
            return .overdue(count: overdue.count)
        }
        let urgent = urgentSubscriptions
        if !urgent.isEmpty {
            if urgent.count == 1, let first = urgent.first {
                let d = first.daysUntilRenewal()
                let label = d == 0 ? "1 expires today" : (d == 1 ? "1 expires tomorrow" : "1 due in \(d) days")
                return .urgent(count: 1, label: label)
            }
            return .urgent(count: urgent.count, label: "\(urgent.count) due soon")
        }
        let week = upcomingSevenDaySubscriptions
        if !week.isEmpty {
            return .upcoming(count: week.count)
        }
        return .normal
    }

    var categoryBuckets: [CategorySpendBucket] {
        let total = max(monthlyRecurringTotal, 1.0)
        var software: Double = 0
        var entertainment: Double = 0
        var utilitiesCloud: Double = 0
        var musicShoppingOther: Double = 0

        for sub in activeSubscriptions {
            let m = sub.monthlyEquivalent
            switch sub.category {
            case .software, .productivity, .education:
                software += m
            case .entertainment:
                entertainment += m
            case .utilities, .cloudStorage:
                utilitiesCloud += m
            case .music, .shopping, .other:
                musicShoppingOther += m
            }
        }

        let raw: [(String, Double)] = [
            ("Software", software),
            ("Entertainment", entertainment),
            ("Utilities & Cloud", utilitiesCloud),
            ("Music & Shopping", musicShoppingOther)
        ]

        return raw.map { label, amount in
            CategorySpendBucket(
                label: label,
                monthlyAmount: amount,
                percentage: Int((amount / total * 100.0).rounded())
            )
        }
    }

    /// Real 6-month recurring spend calculated from each subscription's actual `startDate` and `renewalHistory`.
    var sixMonthTrend: [(month: String, amount: Double, isCurrent: Bool, isPrevious: Bool)] {
        let cal = Calendar.current
        let now = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        let currentMonthStart = cal.date(from: cal.dateComponents([.year, .month], from: now)) ?? now

        return (0..<6).compactMap { index in
            let offset = index - 5
            guard let monthStart = cal.date(byAdding: .month, value: offset, to: currentMonthStart),
                  let monthEnd = cal.date(byAdding: .month, value: 1, to: monthStart) else {
                return nil
            }

            let amount = subscriptions.reduce(0.0) { total, sub in
                let subStart = cal.startOfDay(for: sub.startDate)
                guard subStart < monthEnd else { return total }

                if sub.status == .active {
                    return total + sub.monthlyEquivalent
                }

                // For cancelled/expired subscriptions, count only months with recorded renewal history
                let hadRenewalInMonth = sub.renewalHistory.contains { entry in
                    entry.date >= monthStart && entry.date < monthEnd
                }
                return hadRenewalInMonth ? total + sub.monthlyEquivalent : total
            }

            return (
                month: formatter.string(from: monthStart),
                amount: max(amount, 0),
                isCurrent: index == 5,
                isPrevious: index == 4
            )
        }
    }

    func subscription(by id: UUID?) -> Subscription? {
        guard let id else { return nil }
        return subscriptions.first { $0.id == id }
    }

    // MARK: - Actions

    func addSubscription(_ sub: Subscription) {
        subscriptions.append(sub)
        logActivity("Added \(sub.name)")
        saveAndSyncNotifications()
    }

    func updateSubscription(_ updated: Subscription) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == updated.id }) else { return }
        let old = subscriptions[idx]
        subscriptions[idx] = updated
        if old.reminderDays != updated.reminderDays {
            let lead = updated.reminderDays.min() ?? 0
            logActivity("Updated \(updated.name) reminder (\(lead)d)")
        } else {
            logActivity("Updated \(updated.name)")
        }
        saveAndSyncNotifications()
    }

    func deleteSubscription(id: UUID) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        let name = subscriptions[idx].name
        subscriptions.remove(at: idx)
        if selectedSubscriptionID == id {
            selectedSubscriptionID = nil
        }
        logActivity("Deleted \(name)")
        saveAndSyncNotifications()
    }

    func markRenewed(id: UUID) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        var sub = subscriptions[idx]
        let previousDate = sub.nextRenewalDate
        let entry = RenewalHistoryEntry(
            date: previousDate,
            amount: sub.amount,
            currency: sub.currency,
            note: "Renewed"
        )
        sub.renewalHistory.insert(entry, at: 0)
        sub.nextRenewalDate = sub.billingCycle.nextDate(
            from: max(previousDate, Date()),
            customDays: sub.customIntervalDays
        )
        sub.status = .active
        sub.snoozedUntil = nil
        subscriptions[idx] = sub
        logActivity("Renewed \(sub.name) for \(sub.currency.format(sub.amount))")
        saveAndSyncNotifications()
    }

    func snoozeSubscription(id: UUID, days: Int = 1) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        var sub = subscriptions[idx]
        let cal = Calendar.current
        sub.nextRenewalDate = cal.date(byAdding: .day, value: days, to: sub.nextRenewalDate) ?? sub.nextRenewalDate
        sub.snoozedUntil = cal.date(byAdding: .day, value: days, to: Date())
        subscriptions[idx] = sub
        logActivity("Snoozed \(sub.name) reminder by \(days)d")
        saveAndSyncNotifications()
    }

    func toggleCancelled(id: UUID) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        var sub = subscriptions[idx]
        if sub.status == .active {
            sub.status = .cancelled
            logActivity("Marked \(sub.name) as cancelled")
        } else {
            sub.status = .active
            logActivity("Reactivated \(sub.name)")
        }
        subscriptions[idx] = sub
        saveAndSyncNotifications()
    }

    func updateSettings(_ mutate: (inout AppSettings) -> Void) {
        let oldAppearance = settings.appearance
        let oldLaunch = settings.launchAtLogin
        mutate(&settings)
        if settings.appearance != oldAppearance {
            onAppearanceChange?(settings.appearance)
        }
        if settings.launchAtLogin != oldLaunch {
            applyLaunchAtLogin(settings.launchAtLogin)
        }
        saveAndSyncNotifications()
    }

    func openSubscriptionDetail(id: UUID) {
        selectedSubscriptionID = id
        activeDestination = .allSubscriptions
        onOpenDashboard?()
    }

    func navigateTo(_ destination: SidebarDestination) {
        selectedSubscriptionID = nil
        activeDestination = destination
        onOpenDashboard?()
    }

    func clearAllData() {
        subscriptions = []
        activityLog = []
        selectedSubscriptionID = nil
        saveAndSyncNotifications()
    }

    // MARK: - Import / Export JSON Backup

    func exportJSONData() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let state = CadencePersistState(
            subscriptions: subscriptions,
            activityLog: activityLog,
            settings: settings,
            lastUpdated: Date()
        )
        return try encoder.encode(state)
    }

    func decodeBackup(from url: URL) throws -> CadencePersistState {
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(CadencePersistState.self, from: data)
    }

    @discardableResult
    func applyBackup(_ backup: CadencePersistState, mode: ImportMode) -> Int {
        switch mode {
        case .replace:
            subscriptions = backup.subscriptions
            activityLog = backup.activityLog
            let oldAppearance = settings.appearance
            settings = backup.settings
            selectedSubscriptionID = nil
            if settings.appearance != oldAppearance {
                onAppearanceChange?(settings.appearance)
            }
            if settings.launchAtLogin {
                applyLaunchAtLogin(true)
            }
            logActivity("Imported \(backup.subscriptions.count) subscriptions (replaced)")
            saveAndSyncNotifications()
            return backup.subscriptions.count

        case .merge:
            let existingIDs = Set(subscriptions.map(\.id))
            let newSubs = backup.subscriptions.filter { !existingIDs.contains($0.id) }
            subscriptions.append(contentsOf: newSubs)

            let existingActivityIDs = Set(activityLog.map(\.id))
            let newActivities = backup.activityLog.filter { !existingActivityIDs.contains($0.id) }
            activityLog = (activityLog + newActivities)
                .sorted { $0.date > $1.date }
                .prefix(25)
                .map { $0 }

            logActivity("Merged \(newSubs.count) new subscription\(newSubs.count == 1 ? "" : "s") from backup")
            saveAndSyncNotifications()
            return newSubs.count
        }
    }

    var displayStoragePath: String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        if storageURL.path.hasPrefix(home) {
            return "~" + storageURL.path.dropFirst(home.count)
        }
        return storageURL.path
    }

    // MARK: - Persistence

    private func logActivity(_ message: String) {
        activityLog.insert(ActivityEntry(message: message, date: Date()), at: 0)
        if activityLog.count > 25 {
            activityLog = Array(activityLog.prefix(25))
        }
        lastUpdated = Date()
    }

    private func saveAndSyncNotifications() {
        lastUpdated = Date()
        save()
        NotificationManager.shared.rescheduleAll(subscriptions: subscriptions, settings: settings)
    }

    private func load() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: storageURL),
           let decoded = try? decoder.decode(CadencePersistState.self, from: data) {
            self.subscriptions = decoded.subscriptions
            self.activityLog = decoded.activityLog
            self.settings = decoded.settings
            self.lastUpdated = decoded.lastUpdated
            return
        }

        let seeded = Self.makeSeedState()
        self.subscriptions = seeded.subscriptions
        self.activityLog = seeded.activityLog
        self.settings = seeded.settings
        self.lastUpdated = seeded.lastUpdated
        save()
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let state = CadencePersistState(
            subscriptions: subscriptions,
            activityLog: activityLog,
            settings: settings,
            lastUpdated: lastUpdated
        )
        if let data = try? encoder.encode(state) {
            try? data.write(to: storageURL, options: .atomic)
        }
    }

    private func applyLaunchAtLogin(_ enabled: Bool) {
        guard Bundle.main.bundleURL.pathExtension == "app" else { return }
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            // Silently ignore if running unsigned or not installed in /Applications
        }
    }

    // MARK: - Default Empty State

    static func makeSeedState(referenceDate: Date = Date()) -> CadencePersistState {
        CadencePersistState(
            subscriptions: [],
            activityLog: [],
            settings: AppSettings(),
            lastUpdated: referenceDate
        )
    }
}
