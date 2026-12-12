import Foundation
import Observation
import ShiftProofCore

struct WeekInput: Codable, Hashable, Sendable {
    var bonus: Decimal = 0
    var actualPaid: Decimal?
}

private struct Snapshot: Codable {
    var shifts: [Shift]
    var weekInputs: [String: WeekInput]
    var jurisdiction: Jurisdiction
    var defaultRate: Decimal
}

@MainActor
@Observable
final class AppState {
    var shifts: [Shift] = [] { didSet { save() } }
    var weekInputs: [String: WeekInput] = [:] { didSet { save() } }
    var jurisdiction: Jurisdiction = .federal { didSet { save() } }
    var defaultRate: Decimal = 20 { didSet { save() } }
    var selectedWeekStart: Date

    private let storageURL: URL

    init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        storageURL = dir.appendingPathComponent("shiftproof.json")

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let today = calendar.startOfDay(for: Date())
        selectedWeekStart = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        selectedWeekStart = Self.weekStart(containing: today, calendar: calendar)

        load()
        selectedWeekStart = workweekStart(containing: Date())
    }

    // MARK: - Derived

    var calendar: Calendar { jurisdiction.calendar }

    var calculator: PayCalculator { PayCalculator(timeZone: calendar.timeZone) }

    var weekShifts: [Shift] {
        let start = selectedWeekStart
        guard let end = calendar.date(byAdding: .day, value: 7, to: start) else { return [] }
        return shifts
            .filter { $0.start >= start && $0.start < end }
            .sorted { $0.start < $1.start }
    }

    var weekInput: WeekInput { weekInputs[key(for: selectedWeekStart)] ?? WeekInput() }

    var result: PayResult {
        calculator.calculate(
            PayPeriod(shifts: weekShifts, nondiscretionaryBonus: weekInput.bonus, actualPaid: weekInput.actualPaid),
            rules: jurisdiction.rules
        )
    }

    var gap: Decimal? {
        guard let actual = weekInput.actualPaid else { return nil }
        return result.gap(against: actual)
    }

    var isCurrentWeek: Bool {
        workweekStart(containing: Date()) == selectedWeekStart
    }

    var weekLabel: String {
        let end = calendar.date(byAdding: .day, value: 6, to: selectedWeekStart) ?? selectedWeekStart
        return "\(DayFormat.range(selectedWeekStart, calendar: calendar)) – \(DayFormat.range(end, calendar: calendar))"
    }

    var daysInWeek: [Date] {
        Dictionary(grouping: weekShifts) { calendar.startOfDay(for: $0.start) }
            .keys
            .sorted()
    }

    func shifts(on day: Date) -> [Shift] {
        weekShifts.filter { calendar.isDate($0.start, inSameDayAs: day) }
    }

    /// 新增班次时的默认日期：本周默认今天 9:00，其他周默认周一 9:00
    var defaultDateForNewShift: Date {
        if isCurrentWeek {
            let today = calendar.startOfDay(for: Date())
            return calendar.date(byAdding: .hour, value: 9, to: today) ?? Date()
        }
        return calendar.date(byAdding: .hour, value: 9, to: selectedWeekStart) ?? selectedWeekStart
    }

    // MARK: - Actions

    func add(_ shift: Shift) {
        shifts.append(shift)
        defaultRate = shift.baseRate
    }

    func update(_ shift: Shift) {
        guard let index = shifts.firstIndex(where: { $0.id == shift.id }) else { return }
        shifts[index] = shift
        defaultRate = shift.baseRate
    }

    func delete(_ shift: Shift) {
        shifts.removeAll { $0.id == shift.id }
    }

    func setBonus(_ value: Decimal) {
        var input = weekInput
        input.bonus = value
        weekInputs[key(for: selectedWeekStart)] = input
    }

    func setActualPaid(_ value: Decimal?) {
        var input = weekInput
        input.actualPaid = value
        weekInputs[key(for: selectedWeekStart)] = input
    }

    func moveWeek(by weeks: Int) {
        guard let next = calendar.date(byAdding: .day, value: weeks * 7, to: selectedWeekStart) else { return }
        selectedWeekStart = next
    }

    func goToCurrentWeek() {
        selectedWeekStart = workweekStart(containing: Date())
    }

    // MARK: - Persistence

    func workweekStart(containing date: Date) -> Date {
        calculator.workweekStart(containing: date, weekday: 1)
    }

    private func key(for date: Date) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func load() {
        guard let data = try? Data(contentsOf: storageURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        shifts = snapshot.shifts
        weekInputs = snapshot.weekInputs
        jurisdiction = snapshot.jurisdiction
        defaultRate = snapshot.defaultRate
    }

    private func save() {
        let snapshot = Snapshot(
            shifts: shifts,
            weekInputs: weekInputs,
            jurisdiction: jurisdiction,
            defaultRate: defaultRate
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(snapshot) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }

    private static func weekStart(containing date: Date, calendar: Calendar) -> Date {
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day)
        let diff = (weekday - 1 + 7) % 7
        return calendar.date(byAdding: .day, value: -diff, to: day) ?? day
    }
}
