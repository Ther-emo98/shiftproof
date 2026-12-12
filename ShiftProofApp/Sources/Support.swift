import Foundation
import ShiftProofCore

enum Jurisdiction: String, Codable, CaseIterable, Identifiable {
    case federal
    case california
    case newYork

    var id: String { rawValue }

    var title: String {
        switch self {
        case .federal: "Federal"
        case .california: "California"
        case .newYork: "New York"
        }
    }

    var subtitle: String {
        switch self {
        case .federal: "1.5× after 40 hours a week"
        case .california: "1.5× after 8 a day, 2× after 12"
        case .newYork: "1.5× after 40 hours a week"
        }
    }

    var rules: PayRules {
        switch self {
        case .federal: .federal
        case .california: .california
        case .newYork: .newYork
        }
    }

    /// 判定"哪一天"用的时区，必须跟辖区一致
    var timeZoneID: String {
        switch self {
        case .california: "America/Los_Angeles"
        case .newYork, .federal: "America/New_York"
        }
    }

    var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: timeZoneID) ?? .current
        return c
    }
}

enum Money {
    static func string(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "$0.00"
    }
}

enum Hours {
    static func string(_ value: Decimal) -> String {
        let d = NSDecimalNumber(decimal: value).doubleValue
        if abs(d - d.rounded()) < 0.001 { return "\(Int(d.rounded()))h" }
        return String(format: "%.1fh", d)
    }
}

enum DayFormat {
    static func weekdayDay(_ date: Date, calendar: Calendar) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEE, MMM d"
        return f.string(from: date)
    }

    static func time(_ date: Date, calendar: Calendar) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "h:mm a"
        return f.string(from: date)
    }

    static func range(_ date: Date, calendar: Calendar) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }
}
