import Foundation

/// 一个班次。所有金额为税前、按小时计价。
public struct Shift: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var start: Date
    public var end: Date
    /// 用餐休息分钟数（完全脱离工作才不计薪）
    public var unpaidBreakMinutes: Int
    /// 基础时薪
    public var baseRate: Decimal
    /// 班次津贴（夜班/高温等），按小时计，计入 regular rate
    public var differentialPerHour: Decimal
    /// 小费，单独记账，不并入 regular rate
    public var tips: Decimal

    public init(
        id: UUID = UUID(),
        start: Date,
        end: Date,
        unpaidBreakMinutes: Int = 0,
        baseRate: Decimal,
        differentialPerHour: Decimal = 0,
        tips: Decimal = 0
    ) {
        self.id = id
        self.start = start
        self.end = end
        self.unpaidBreakMinutes = unpaidBreakMinutes
        self.baseRate = baseRate
        self.differentialPerHour = differentialPerHour
        self.tips = tips
    }

    /// 计薪工时（分钟精度）
    public var workedHours: Decimal {
        let minutes = Int(end.timeIntervalSince(start) / 60) - unpaidBreakMinutes
        return Decimal(max(0, minutes)) / 60
    }

    /// 该班次的小时费率（不含小费）
    public var effectiveRate: Decimal {
        baseRate + differentialPerHour
    }
}

/// 一个发薪周期。跨月/跨周由调用方切分。
public struct PayPeriod: Codable, Hashable, Sendable {
    public var shifts: [Shift]
    /// 非酌情奖金（产量奖、出勤奖等），必须计入 regular rate
    public var nondiscretionaryBonus: Decimal
    /// 用户实发工资，用于计算差额；nil 表示只看应得
    public var actualPaid: Decimal?

    public init(shifts: [Shift], nondiscretionaryBonus: Decimal = 0, actualPaid: Decimal? = nil) {
        self.shifts = shifts
        self.nondiscretionaryBonus = nondiscretionaryBonus
        self.actualPaid = actualPaid
    }
}

/// 计算结果。金额保留 2 位小数。
public struct PayResult: Codable, Hashable, Sendable {
    public var totalHours: Decimal
    public var regularHours: Decimal
    public var overtimeHours: Decimal
    public var doubleTimeHours: Decimal
    /// regular rate =（班次收入 + 非酌情奖金）/ 总工时
    public var regularRate: Decimal
    public var straightTimePay: Decimal
    public var overtimePremium: Decimal
    public var doubleTimePremium: Decimal
    public var bonus: Decimal
    public var tips: Decimal
    public var total: Decimal
    public var notes: [String]
    /// 逐日拆解，UI 用来回答"差在哪一天"
    public var days: [DayResult]

    /// 与实发工资的差额。正数 = 少发了。
    public func gap(against actual: Decimal) -> Decimal {
        (total - actual).rounded(scale: 2)
    }

    public static let empty = PayResult(
        totalHours: 0, regularHours: 0, overtimeHours: 0, doubleTimeHours: 0,
        regularRate: 0, straightTimePay: 0, overtimePremium: 0, doubleTimePremium: 0,
        bonus: 0, tips: 0, total: 0, notes: [], days: []
    )

    /// 合并多个发薪周期（例如同一周在两个雇主处打工）。
    /// 每个雇主的加班必须独立计算，合并发生在算完之后，而不是把工时加在一起再算。
    public static func merged(_ results: [PayResult]) -> PayResult {
        guard let first = results.first else { return .empty }
        if results.count == 1 { return first }

        var merged = first
        for result in results.dropFirst() {
            merged.totalHours += result.totalHours
            merged.regularHours += result.regularHours
            merged.overtimeHours += result.overtimeHours
            merged.doubleTimeHours += result.doubleTimeHours
            merged.straightTimePay += result.straightTimePay
            merged.overtimePremium += result.overtimePremium
            merged.doubleTimePremium += result.doubleTimePremium
            merged.bonus += result.bonus
            merged.tips += result.tips
            merged.total += result.total
        }

        merged.regularRate = merged.totalHours > 0
            ? (merged.straightTimePay + merged.bonus) / merged.totalHours
            : 0
        merged.days = results.flatMap(\.days).sorted { $0.day < $1.day }
        merged.notes = uniqued(results.flatMap(\.notes))
        return merged.roundedCopy()
    }

    private func roundedCopy() -> PayResult {
        var copy = self
        copy.totalHours = totalHours.rounded(scale: 2)
        copy.regularHours = regularHours.rounded(scale: 2)
        copy.overtimeHours = overtimeHours.rounded(scale: 2)
        copy.doubleTimeHours = doubleTimeHours.rounded(scale: 2)
        copy.regularRate = regularRate.rounded(scale: 4)
        copy.straightTimePay = straightTimePay.rounded()
        copy.overtimePremium = overtimePremium.rounded()
        copy.doubleTimePremium = doubleTimePremium.rounded()
        copy.bonus = bonus.rounded()
        copy.tips = tips.rounded()
        copy.total = total.rounded()
        return copy
    }

    private static func uniqued(_ values: [String]) -> [String] {
        var seen = Set<String>()
        return values.filter { seen.insert($0).inserted }
    }
}

extension Decimal {
    public func rounded(scale: Int = 2) -> Decimal {
        var result = Decimal()
        var value = self
        NSDecimalRound(&result, &value, scale, .plain)
        return result
    }
}
