import Foundation

/// 按日拆解，供 UI 展示"哪一天被少算了"
public struct DayResult: Codable, Hashable, Sendable {
    public var day: Date
    public var hours: Decimal
    public var regularHours: Decimal
    public var overtimeHours: Decimal
    public var doubleTimeHours: Decimal
    public var isSeventhDay: Bool
}

public struct PayCalculator: Sendable {
    public let calendar: Calendar

    public init(timeZone: TimeZone = TimeZone(identifier: "America/Los_Angeles")!) {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = timeZone
        self.calendar = c
    }

    // MARK: - Public

    /// 多个独立的发薪周期（多雇主）分别计算后合并。
    /// 注意：加班按雇主分别认定，不能把不同雇主的工时相加再判断 40 小时。
    public func calculate(_ periods: [PayPeriod], rules: PayRules) -> PayResult {
        PayResult.merged(periods.map { calculate($0, rules: rules) })
    }

    public func calculate(_ period: PayPeriod, rules: PayRules) -> PayResult {
        guard !period.shifts.isEmpty else {
            return PayResult(
                totalHours: 0, regularHours: 0, overtimeHours: 0, doubleTimeHours: 0,
                regularRate: 0, straightTimePay: 0, overtimePremium: 0, doubleTimePremium: 0,
                bonus: period.nondiscretionaryBonus, tips: 0, total: 0, notes: [], days: []
            )
        }

        // 1. 按自然日归集
        var hoursByDay: [Date: Decimal] = [:]
        var payByDay: [Date: Decimal] = [:]
        var tips: Decimal = 0

        for shift in period.shifts {
            // 跨零点的班次按自然日切开：夜班的小时数必须落在实际工作的那一天
            for segment in segments(of: shift) {
                hoursByDay[segment.day, default: 0] += segment.hours
                payByDay[segment.day, default: 0] += segment.hours * shift.effectiveRate
            }
            tips += shift.tips
        }

        let days = hoursByDay.keys.sorted()
        var notes: [String] = []
        var dayResults: [DayResult] = []

        var regularTotal: Decimal = 0
        var overtimeTotal: Decimal = 0
        var doubleTimeTotal: Decimal = 0

        var runLength = 0
        var previousDay: Date?
        var currentWorkweek: Date?

        // 2. 逐日判定日加班 / 第 7 天
        for day in days {
            let week = workweekStart(for: day, weekday: rules.workweekStartWeekday)
            if week != currentWorkweek {
                currentWorkweek = week
                runLength = 1
            } else if let prev = previousDay,
                      calendar.dateComponents([.day], from: prev, to: day).day == 1 {
                runLength += 1
            } else {
                runLength = 1
            }
            previousDay = day

            let hours = hoursByDay[day] ?? 0
            let isSeventh = rules.seventhDayPremium && runLength == 7

            var regular = hours
            var ot: Decimal = 0
            var dt: Decimal = 0

            if isSeventh {
                let threshold = rules.seventhDayDoubleTimeThreshold ?? 8
                dt = max(0, hours - threshold)
                ot = min(hours, threshold)
                regular = 0
            } else if let dailyThreshold = rules.dailyOvertimeThreshold, hours > dailyThreshold {
                if let doubleThreshold = rules.dailyDoubleTimeThreshold, hours > doubleThreshold {
                    dt = hours - doubleThreshold
                    ot = max(0, doubleThreshold - dailyThreshold)
                } else {
                    ot = hours - dailyThreshold
                }
                regular = hours - ot - dt
            }

            regularTotal += regular
            overtimeTotal += ot
            doubleTimeTotal += dt

            dayResults.append(DayResult(
                day: day, hours: hours,
                regularHours: regular, overtimeHours: ot,
                doubleTimeHours: dt, isSeventhDay: isSeventh
            ))
        }

        // 3. 周加班：把超出周阈值的"正常工时"升级为 1.5 倍
        if let weeklyThreshold = rules.weeklyOvertimeThreshold, regularTotal > weeklyThreshold {
            let excess = regularTotal - weeklyThreshold
            regularTotal = weeklyThreshold
            overtimeTotal += excess
            notes.append("每周超过 \(weeklyThreshold) 小时的 \(excess) 小时按 1.5 倍计。")
        }

        let totalHours = days.reduce(Decimal.zero) { $0 + (hoursByDay[$1] ?? 0) }
        let straightPay = days.reduce(Decimal.zero) { $0 + (payByDay[$1] ?? 0) }
        let bonus = period.nondiscretionaryBonus

        // 4. regular rate：奖金与津贴都会抬高每一小时加班的价值
        let regularRate = totalHours > 0 ? (straightPay + bonus) / totalHours : 0

        let overtimePremium = overtimeTotal * regularRate * Decimal(1) / 2
        let doubleTimePremium = doubleTimeTotal * regularRate

        let total = straightPay + bonus + overtimePremium + doubleTimePremium + tips

        if bonus > 0 {
            notes.append("非酌情奖金 \(bonus.rounded()) 已计入基数，regular rate = \(regularRate.rounded(scale: 4))。")
        }
        if dayResults.contains(where: { $0.isSeventhDay }) {
            notes.append("检测到连续第 7 天上班，当天工时享 1.5 倍（超过 8 小时部分 2 倍）。")
        }
        if dayResults.contains(where: { $0.doubleTimeHours > 0 }) {
            notes.append("存在单日超过 12 小时的双倍工资时段。")
        }

        return PayResult(
            totalHours: totalHours.rounded(scale: 2),
            regularHours: regularTotal.rounded(scale: 2),
            overtimeHours: overtimeTotal.rounded(scale: 2),
            doubleTimeHours: doubleTimeTotal.rounded(scale: 2),
            regularRate: regularRate.rounded(scale: 4),
            straightTimePay: straightPay.rounded(),
            overtimePremium: overtimePremium.rounded(),
            doubleTimePremium: doubleTimePremium.rounded(),
            bonus: bonus.rounded(),
            tips: tips.rounded(),
            total: total.rounded(),
            notes: notes,
            days: dayResults
        )
    }

    // MARK: - Helpers

    /// 把一个班次按自然日切段。跨夜班返回多段，用餐休息从第一段扣除。
    private func segments(of shift: Shift) -> [(day: Date, hours: Decimal)] {
        guard shift.end > shift.start else { return [] }

        var result: [(day: Date, hours: Decimal)] = []
        var cursor = shift.start

        while cursor < shift.end {
            let dayStart = calendar.startOfDay(for: cursor)
            let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? shift.end
            let segmentEnd = min(nextDay, shift.end)
            let minutes = Int(segmentEnd.timeIntervalSince(cursor) / 60)
            if minutes > 0 {
                result.append((dayStart, Decimal(minutes) / 60))
            }
            cursor = segmentEnd
        }

        if shift.unpaidBreakMinutes > 0, !result.isEmpty {
            let deduction = Decimal(shift.unpaidBreakMinutes) / 60
            let first = result[0]
            result[0] = (first.day, max(0, first.hours - deduction))
        }

        return result
    }

    /// 包含指定日期的那一周的起点（按 workweekStartWeekday）
    public func workweekStart(containing date: Date, weekday: Int = 1) -> Date {
        workweekStart(for: date, weekday: weekday)
    }

    private func workweekStart(for date: Date, weekday: Int) -> Date {
        let day = calendar.startOfDay(for: date)
        let current = calendar.component(.weekday, from: day)
        let diff = (current - weekday + 7) % 7
        return calendar.date(byAdding: .day, value: -diff, to: day) ?? day
    }
}
