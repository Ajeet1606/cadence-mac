import Foundation

// MARK: - Enums

enum SubscriptionCategory: String, Codable, CaseIterable, Identifiable {
    case software = "Software"
    case entertainment = "Entertainment"
    case music = "Music"
    case cloudStorage = "Cloud Storage"
    case utilities = "Utilities"
    case shopping = "Shopping"
    case productivity = "Productivity"
    case education = "Education"
    case other = "Other"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .software: return "app.badge"
        case .entertainment: return "play.tv"
        case .music: return "music.note"
        case .cloudStorage: return "cloud"
        case .utilities: return "globe"
        case .shopping: return "bag"
        case .productivity: return "checklist"
        case .education: return "book"
        case .other: return "square.grid.2x2"
        }
    }
}

enum BillingCycle: String, Codable, CaseIterable, Identifiable {
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case halfYearly = "Half-yearly"
    case yearly = "Yearly"
    case custom = "Custom"

    var id: String { rawValue }

    var shortSuffix: String {
        switch self {
        case .weekly: return "/ wk"
        case .monthly: return "/ mo"
        case .quarterly: return "/ qtr"
        case .halfYearly: return "/ 6mo"
        case .yearly: return "/ yr"
        case .custom: return ""
        }
    }

    var longSuffix: String {
        switch self {
        case .weekly: return "/ week"
        case .monthly: return "/ month"
        case .quarterly: return "/ quarter"
        case .halfYearly: return "/ 6 months"
        case .yearly: return "/ year"
        case .custom: return ""
        }
    }

    func monthlyMultiplier(customDays: Int?) -> Double {
        switch self {
        case .weekly: return 52.0 / 12.0
        case .monthly: return 1.0
        case .quarterly: return 1.0 / 3.0
        case .halfYearly: return 1.0 / 6.0
        case .yearly: return 1.0 / 12.0
        case .custom:
            let days = Double(max(customDays ?? 30, 1))
            return 30.4375 / days
        }
    }

    func nextDate(from date: Date, customDays: Int? = nil, calendar: Calendar = .current) -> Date {
        switch self {
        case .weekly:
            return calendar.date(byAdding: .day, value: 7, to: date) ?? date
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: date) ?? date
        case .halfYearly:
            return calendar.date(byAdding: .month, value: 6, to: date) ?? date
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: date) ?? date
        case .custom:
            return calendar.date(byAdding: .day, value: max(customDays ?? 30, 1), to: date) ?? date
        }
    }
}

enum SubscriptionStatus: String, Codable, CaseIterable, Identifiable {
    case active = "Active"
    case cancelled = "Cancelled"
    case expired = "Expired"

    var id: String { rawValue }
}

enum CurrencyCode: String, Codable, CaseIterable, Identifiable {
    case inr = "INR"
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .inr: return "₹"
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        }
    }

    var displayLabel: String {
        switch self {
        case .inr: return "INR (₹)"
        case .usd: return "USD ($)"
        case .eur: return "EUR (€)"
        case .gbp: return "GBP (£)"
        }
    }

    var fullLabel: String {
        switch self {
        case .inr: return "INR (₹) — Indian Rupee"
        case .usd: return "USD ($) — US Dollar"
        case .eur: return "EUR (€) — Euro"
        case .gbp: return "GBP (£) — British Pound"
        }
    }

    var localeIdentifier: String {
        switch self {
        case .inr: return "en_IN"
        case .usd: return "en_US"
        case .eur: return "en_IE"
        case .gbp: return "en_GB"
        }
    }

    func format(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: localeIdentifier)
        let rounded = amount.rounded()
        if abs(amount - rounded) < 0.005 {
            formatter.maximumFractionDigits = 0
            formatter.minimumFractionDigits = 0
            return "\(symbol)\(formatter.string(from: NSNumber(value: Int(rounded))) ?? "\(Int(rounded))")"
        } else {
            formatter.maximumFractionDigits = 2
            formatter.minimumFractionDigits = 2
            return "\(symbol)\(formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.2f", amount))"
        }
    }
}

enum ServiceIconKey: String, Codable, CaseIterable, Identifiable {
    case figma
    case spotify
    case netflix
    case github
    case youtube
    case domain
    case icloud
    case prime
    case adobe
    // Social media & messaging
    case xTwitter
    case instagram
    case linkedin
    case reddit
    case discord
    case telegram
    case whatsapp
    case snapchat
    case tiktok
    case facebook
    case threads
    case twitch
    case pinterest
    case generic

    var id: String { rawValue }

    var label: String {
        switch self {
        case .figma: return "Figma"
        case .spotify: return "Spotify"
        case .netflix: return "Netflix"
        case .github: return "GitHub"
        case .youtube: return "YouTube"
        case .domain: return "Domain"
        case .icloud: return "iCloud+"
        case .prime: return "Prime"
        case .adobe: return "Adobe"
        case .xTwitter: return "X"
        case .instagram: return "Instagram"
        case .linkedin: return "LinkedIn"
        case .reddit: return "Reddit"
        case .discord: return "Discord"
        case .telegram: return "Telegram"
        case .whatsapp: return "WhatsApp"
        case .snapchat: return "Snapchat"
        case .tiktok: return "TikTok"
        case .facebook: return "Facebook"
        case .threads: return "Threads"
        case .twitch: return "Twitch"
        case .pinterest: return "Pinterest"
        case .generic: return "Default"
        }
    }

    static func suggest(for name: String) -> ServiceIconKey {
        let lower = name.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if lower.contains("figma") { return .figma }
        if lower.contains("spotify") { return .spotify }
        if lower.contains("netflix") { return .netflix }
        if lower.contains("github") || lower.contains("copilot") { return .github }
        if lower.contains("youtube") { return .youtube }
        if lower.contains("domain") || lower.contains("dns") || lower.contains("cloudflare") || lower.contains("namecheap") { return .domain }
        if lower.contains("icloud") || lower.contains("apple") { return .icloud }
        if lower.contains("prime") || lower.contains("amazon") { return .prime }
        if lower.contains("adobe") || lower.contains("photoshop") || lower.contains("creative cloud") { return .adobe }
        if lower == "x" || lower.hasPrefix("x ") || lower.contains("twitter") || lower.contains("x premium") { return .xTwitter }
        if lower.contains("instagram") || lower.contains("insta") { return .instagram }
        if lower.contains("linkedin") { return .linkedin }
        if lower.contains("reddit") { return .reddit }
        if lower.contains("discord") || lower.contains("nitro") { return .discord }
        if lower.contains("telegram") { return .telegram }
        if lower.contains("whatsapp") { return .whatsapp }
        if lower.contains("snapchat") || lower.contains("snap+") { return .snapchat }
        if lower.contains("tiktok") || lower.contains("tik tok") { return .tiktok }
        if lower.contains("facebook") || lower.contains("meta verified") { return .facebook }
        if lower.contains("threads") { return .threads }
        if lower.contains("twitch") { return .twitch }
        if lower.contains("pinterest") { return .pinterest }
        return .generic
    }
}

enum AppearanceMode: String, Codable, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var id: String { rawValue }
}

enum UrgencyLevel: Int, Comparable {
    case healthy = 0
    case approaching = 1 // 3–7 days
    case urgent = 2      // 0–2 days
    case overdue = 3     // < 0 days
    case inactive = -1   // cancelled or expired

    static func < (lhs: UrgencyLevel, rhs: UrgencyLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Entities

struct RenewalHistoryEntry: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var amount: Double
    var currency: CurrencyCode
    var note: String?
}

struct ActivityEntry: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var message: String
    var date: Date
}

struct Subscription: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var descriptionText: String
    var category: SubscriptionCategory
    var amount: Double
    var currency: CurrencyCode
    var billingCycle: BillingCycle
    var customIntervalDays: Int?
    var startDate: Date
    var nextRenewalDate: Date
    var status: SubscriptionStatus
    var iconKey: ServiceIconKey
    /// Number of days before renewal to send notifications (e.g. [7, 3, 1, 0])
    var reminderDays: [Int]
    var autoRenews: Bool
    var snoozedUntil: Date?
    var renewalHistory: [RenewalHistoryEntry]

    var monthlyEquivalent: Double {
        amount * billingCycle.monthlyMultiplier(customDays: customIntervalDays)
    }

    var yearlyEquivalent: Double {
        monthlyEquivalent * 12.0
    }

    func daysUntilRenewal(from referenceDate: Date = Date(), calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: referenceDate)
        let target = calendar.startOfDay(for: nextRenewalDate)
        return calendar.dateComponents([.day], from: start, to: target).day ?? 0
    }

    func urgency(from referenceDate: Date = Date()) -> UrgencyLevel {
        guard status == .active else { return .inactive }
        let days = daysUntilRenewal(from: referenceDate)
        if days < 0 { return .overdue }
        if days <= 2 { return .urgent }
        if days <= 7 { return .approaching }
        return .healthy
    }

    func statusBadgeLabel(from referenceDate: Date = Date()) -> String {
        guard status == .active else { return status.rawValue }
        let days = daysUntilRenewal(from: referenceDate)
        if days < -1 { return "Overdue by \(abs(days)) days" }
        if days == -1 { return "Overdue by 1 day" }
        if days == 0 { return "Expires today" }
        if days == 1 { return "Renews tomorrow" }
        if days <= 7 { return "Renews in \(days) days" }
        return "Active"
    }

    func compactCountdownLabel(from referenceDate: Date = Date()) -> String {
        guard status == .active else { return status.rawValue }
        let days = daysUntilRenewal(from: referenceDate)
        if days < 0 { return "Overdue" }
        if days == 0 { return "Today" }
        if days == 1 { return "Tomorrow" }
        return "In \(days) days"
    }

    func formattedAmount(short: Bool = false) -> String {
        let base = currency.format(amount)
        if billingCycle == .custom {
            let days = max(customIntervalDays ?? 30, 1)
            return "\(base) / \(days)d"
        }
        return "\(base) \(short ? billingCycle.shortSuffix : billingCycle.longSuffix)"
    }
}

struct AppSettings: Codable, Equatable {
    var launchAtLogin: Bool = false
    var startInMenuBar: Bool = true
    var showMenuBarBadge: Bool = true
    var openDashboardAtStartup: Bool = false
    var notificationsEnabled: Bool = true
    var defaultReminderDays: [Int] = [7, 3, 1]
    var appearance: AppearanceMode = .system
    var defaultCurrency: CurrencyCode = .inr
}

struct CadencePersistState: Codable {
    var subscriptions: [Subscription]
    var activityLog: [ActivityEntry]
    var settings: AppSettings
    var lastUpdated: Date
}
