import Foundation

/// 一个司法辖区的加班规则。规则是数据，不是代码分支，方便每年更新。
public struct PayRules: Codable, Hashable, Sendable {
    public var name: String
    /// 周加班线，超过部分 1.5 倍
    public var weeklyOvertimeThreshold: Decimal?
    /// 日加班线，超过部分 1.5 倍
    public var dailyOvertimeThreshold: Decimal?
    /// 日双倍线，超过部分 2 倍
    public var dailyDoubleTimeThreshold: Decimal?
    /// 连续工作第 7 天是否全天 1.5 倍（加州）
    public var seventhDayPremium: Bool
    /// 第 7 天超过多少小时按 2 倍
    public var seventhDayDoubleTimeThreshold: Decimal?
    /// 一周从周几开始（1 = 周日）
    public var workweekStartWeekday: Int

    public init(
        name: String,
        weeklyOvertimeThreshold: Decimal? = 40,
        dailyOvertimeThreshold: Decimal? = nil,
        dailyDoubleTimeThreshold: Decimal? = nil,
        seventhDayPremium: Bool = false,
        seventhDayDoubleTimeThreshold: Decimal? = nil,
        workweekStartWeekday: Int = 1
    ) {
        self.name = name
        self.weeklyOvertimeThreshold = weeklyOvertimeThreshold
        self.dailyOvertimeThreshold = dailyOvertimeThreshold
        self.dailyDoubleTimeThreshold = dailyDoubleTimeThreshold
        self.seventhDayPremium = seventhDayPremium
        self.seventhDayDoubleTimeThreshold = seventhDayDoubleTimeThreshold
        self.workweekStartWeekday = workweekStartWeekday
    }

    /// 美国联邦 FLSA：只按周算，无日加班
    public static let federal = PayRules(name: "US Federal (FLSA)")

    /// 加州：日 8 小时 1.5 倍、12 小时 2 倍、第 7 天全天 1.5 倍
    public static let california = PayRules(
        name: "California",
        weeklyOvertimeThreshold: 40,
        dailyOvertimeThreshold: 8,
        dailyDoubleTimeThreshold: 12,
        seventhDayPremium: true,
        seventhDayDoubleTimeThreshold: 8
    )

    /// 纽约：只按周算，无日加班
    public static let newYork = PayRules(name: "New York")
}
