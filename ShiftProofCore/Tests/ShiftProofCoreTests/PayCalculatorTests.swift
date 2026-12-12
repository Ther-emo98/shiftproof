import XCTest
@testable import ShiftProofCore

final class PayCalculatorTests: XCTestCase {

    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        return c
    }()

    private func date(_ day: Int, _ hour: Int = 9, month: Int = 1, year: Int = 2026) -> Date {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = hour
        return calendar.date(from: comps)!
    }

    /// 生成某天 09:00 开始、钟面跨度 spanHours 小时、含 breakMinutes 分钟不计薪用餐的班次
    private func shift(
        day: Int,
        hours spanHours: Double,
        rate: Decimal = 20,
        breakMinutes: Int = 0,
        differential: Decimal = 0
    ) -> Shift {
        let start = date(day, 9)
        let end = start.addingTimeInterval(spanHours * 3600)
        return Shift(start: start, end: end, unpaidBreakMinutes: breakMinutes, baseRate: rate, differentialPerHour: differential)
    }

    private func assertMoney(_ actual: Decimal, _ expected: Double, _ message: String, line: UInt = #line) {
        XCTAssertEqual(NSDecimalNumber(decimal: actual).doubleValue, expected, accuracy: 0.01, message, line: line)
    }

    private func calculate(_ shifts: [Shift], rules: PayRules, bonus: Decimal = 0) -> PayResult {
        PayCalculator(timeZone: calendar.timeZone)
            .calculate(PayPeriod(shifts: shifts, nondiscretionaryBonus: bonus), rules: rules)
    }

    // 用例 1：联邦标准 —— 45h @ $20 = 950
    func testFederalStandardOvertime() {
        let result = calculate((5...9).map { shift(day: $0, hours: 9) }, rules: .federal)
        XCTAssertEqual(result.totalHours, 45)
        XCTAssertEqual(result.overtimeHours, 5)
        assertMoney(result.total, 950.00, "40×20 + 5×30")
    }

    // 用例 2：含非酌情奖金 —— regular rate 被抬高
    func testBonusRaisesRegularRate() {
        let result = calculate((5...9).map { shift(day: $0, hours: 9) }, rules: .federal, bonus: 100)
        assertMoney(result.regularRate, 22.2222, "1000 / 45")
        assertMoney(result.overtimePremium, 55.56, "5 × 22.2222 × 0.5")
        assertMoney(result.total, 1055.56, "1000 + 55.56")
    }

    // 用例 3：加州日加班 —— 4 天 × 10h = 880
    func testCaliforniaDailyOvertime() {
        let result = calculate((5...8).map { shift(day: $0, hours: 10) }, rules: .california)
        XCTAssertEqual(result.overtimeHours, 8)
        XCTAssertEqual(result.doubleTimeHours, 0)
        assertMoney(result.total, 880.00, "32×20 + 8×30")
    }

    // 用例 4：加州双倍 —— 单日 13h = 320
    func testCaliforniaDoubleTime() {
        let result = calculate([shift(day: 5, hours: 13)], rules: .california)
        XCTAssertEqual(result.overtimeHours, 4)
        XCTAssertEqual(result.doubleTimeHours, 1)
        assertMoney(result.total, 320.00, "8×20 + 4×30 + 1×40")
    }

    // 用例 5：加州连续第 7 天 —— 7 天 × 8h = 1280
    func testCaliforniaSeventhConsecutiveDay() {
        let result = calculate((4...10).map { shift(day: $0, hours: 8) }, rules: .california)
        let seventh = result.days.last
        XCTAssertTrue(seventh?.isSeventhDay ?? false, "第 7 天应被标记")
        XCTAssertEqual(result.overtimeHours, 16, "前 6 天 48h 中 8h 周加班 + 第 7 天 8h 全加班")
        assertMoney(result.total, 1280.00, "1120 + 16×10")
    }

    // 用例 6：纽约无日加班 —— 5 天 × 10h = 1100
    func testNewYorkHasNoDailyOvertime() {
        let result = calculate((5...9).map { shift(day: $0, hours: 10) }, rules: .newYork)
        XCTAssertEqual(result.overtimeHours, 10)
        assertMoney(result.total, 1100.00, "40×20 + 10×30")
    }

    // 用例 7：用餐休息扣除 —— 8h 班次含 30 分钟休息 = 150
    func testUnpaidMealBreakDeducted() {
        let result = calculate([shift(day: 5, hours: 8, breakMinutes: 30)], rules: .federal)
        XCTAssertEqual(result.totalHours, 7.5)
        assertMoney(result.total, 150.00, "7.5×20")
    }

    // 用例 8：短休不得自动扣除 —— 8h 全计薪 = 160
    func testShortBreaksArePaid() {
        let result = calculate([shift(day: 5, hours: 8)], rules: .federal)
        XCTAssertEqual(result.totalHours, 8)
        assertMoney(result.total, 160.00, "8×20")
    }

    // 用例 9：班次津贴计入基数
    func testShiftDifferentialIncludedInRegularRate() {
        let result = calculate(
            (5...9).map { shift(day: $0, hours: 9, differential: 2) },
            rules: .federal
        )
        assertMoney(result.regularRate, 22.00, "20 + 2")
        assertMoney(result.total, 1045.00, "990 + 5×11")
    }

    // 用例 10：跨夜班按自然日拆分 —— 22:00–06:00 应拆成 2h + 6h
    func testOvernightShiftSplitsAcrossDays() {
        let start = calendar.date(from: DateComponents(year: 2026, month: 1, day: 5, hour: 22))!
        let end = calendar.date(from: DateComponents(year: 2026, month: 1, day: 6, hour: 6))!
        let shift = Shift(start: start, end: end, baseRate: 20)

        let result = calculate([shift], rules: .california)
        XCTAssertEqual(result.days.count, 2, "跨夜班应落在两天")
        XCTAssertEqual(result.days[0].hours, 2)
        XCTAssertEqual(result.days[1].hours, 6)
        assertMoney(result.total, 160.00, "8h × 20")
    }

    // 用例 11：多雇主——加班必须按雇主分开算
    func testMultipleEmployersDoNotPoolOvertime() {
        let jobA = PayPeriod(shifts: (5...7).map { shift(day: $0, hours: 10) })   // 30h
        let jobB = PayPeriod(shifts: (8...9).map { shift(day: $0, hours: 10) })   // 20h
        let calculator = PayCalculator(timeZone: calendar.timeZone)

        let separate = calculator.calculate([jobA, jobB], rules: .federal)
        XCTAssertEqual(separate.totalHours, 50)
        XCTAssertEqual(separate.overtimeHours, 0, "两家各自都不到 40 小时，不应产生加班")
        assertMoney(separate.total, 1000.00, "50h × 20")

        let pooled = calculator.calculate(
            PayPeriod(shifts: jobA.shifts + jobB.shifts), rules: .federal
        )
        XCTAssertEqual(pooled.overtimeHours, 10)
        assertMoney(pooled.total, 1100.00, "错误做法：合并后多算 100")
    }

    // 用例 12：合并后的 regular rate 是加权平均
    func testMergedRegularRateIsWeighted() {
        let jobA = PayPeriod(shifts: [shift(day: 5, hours: 10, rate: 20)])   // 200
        let jobB = PayPeriod(shifts: [shift(day: 6, hours: 10, rate: 30)])   // 300
        let result = PayCalculator(timeZone: calendar.timeZone)
            .calculate([jobA, jobB], rules: .federal)
        assertMoney(result.regularRate, 25.00, "500 / 20")
        assertMoney(result.total, 500.00, "200 + 300")
    }

    // 用例 13：差额计算
    func testGapAgainstActualPay() {
        let result = calculate((5...9).map { shift(day: $0, hours: 9) }, rules: .federal)
        assertMoney(result.gap(against: 900), 50.00, "应得 950，实发 900")
    }
}
