import Foundation
import Observation
import ShiftProofCore

struct Employer: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

struct LedgerEntry: Codable, Identifiable, Hashable, Sendable {
    var shift: Shift
    var employerID: UUID
    var id: UUID { shift.id }
}

struct EmployerResult: Identifiable, Hashable, Sendable {
    let employer: Employer
    let result: PayResult
    var id: UUID { employer.id }
}

struct WeekInput: Codable, Hashable, Sendable {
    var bonus: Decimal = 0
    var actualPaid: Decimal?
}

private struct Snapshot: Codable {
    var entries: [LedgerEntry]
    var employers: [Employer]
    var weekInputs: [String: WeekInput]
    var jurisdiction: Jurisdiction
    var defaultRate: Decimal
    var lastEmployerID: UUID?
}

@MainActor
@Observable
final class AppState {
    var entries: [LedgerEntry] = [] { didSet { save() } }
    var employers: [Employer] = [] { didSet { save() } }
    var weekInputs: [String: WeekInput] = [:] { didSet { save() } }
    var jurisdiction: Jurisdiction = .federal { didSet { save() } }
    var defaultRate: Decimal = 20 { didSet { save() } }
    var lastEmployerID: UUID? { didSet { save() } }

    var selectedWeekStart: Date

    private let storageURL: URL

    init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        storageURL = dir.appendingPathComponent("shiftproof.json")

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        selectedWeekStart = calendar.date(byAdding: .day, value: -((weekday - 1 + 7) % 7), to: today) ?? today

        load()
        if employers.isEmpty {
            employers = [Employer(name: "My job")]
        }
        if lastEmployerID == nil || !employers.contains(where: { $0.id == lastEmployerID }) {
            lastEmployerID = employers.first?.id
        }
        selectedWeekStart = workweekStart(containing: Date())
    }

    // MARK: - Derived

    var calendar: Calendar { jurisdiction.calendar }

    var calculator: PayCalculator { PayCalculator(timeZone: calendar.timeZone) }

    var currentEmployerID: UUID {
        if let lastEmployerID, employers.contains(where: { $0.id == lastEmployerID }) {
            return lastEmployerID
        }
        return employers.first?.id ?? UUID()
    }

    var weekEntries: [LedgerEntry] {
        let start = selectedWeekStart
        guard let end = calendar.date(byAdding: .day, value: 7, to: start) else { return [] }
        return entries
            .filter { $0.shift.start >= start && $0.shift.start < end }
            .sorted { $0.shift.start < $1.shift.start }
    }

    var weekShifts: [Shift] { weekEntries.map(\.shift) }

    func employer(for id: UUID) -> Employer? {
        employers.first { $0.id == id }
    }

    /// 本周有排班的雇主，按名称排序
    var activeEmployers: [Employer] {
        let ids = Set(weekEntries.map(\.employerID))
        return employers.filter { ids.contains($0.id) }.sorted { $0.name < $1.name }
    }

    var resultsByEmployer: [EmployerResult] {
        let grouped = Dictionary(grouping: weekEntries, by: \.employerID)
        return grouped.compactMap { id, items -> EmployerResult? in
            guard let emp = employer(for: id) else { return nil }
            let input = weekInput(for: id)
            let period = PayPeriod(
                shifts: items.map(\.shift),
                nondiscretionaryBonus: input.bonus,
                actualPaid: input.actualPaid
            )
            return EmployerResult(
                employer: emp,
                result: calculator.calculate(period, rules: jurisdiction.rules)
            )
        }
        .sorted { $0.employer.name < $1.employer.name }
    }

    var result: PayResult {
        PayResult.merged(resultsByEmployer.map(\.result))
    }

    var actualPaid: Decimal? {
        let values = activeEmployers.compactMap { weekInput(for: $0.id).actualPaid }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +)
    }

    var gap: Decimal? {
        guard let actual = actualPaid else { return nil }
        return result.gap(against: actual)
    }

    var isCurrentWeek: Bool { workweekStart(containing: Date()) == selectedWeekStart }

    var weekLabel: String {
        let end = calendar.date(byAdding: .day, value: 6, to: selectedWeekStart) ?? selectedWeekStart
        return "\(DayFormat.range(selectedWeekStart, calendar: calendar)) – \(DayFormat.range(end, calendar: calendar))"
    }

    var daysInWeek: [Date] {
        Dictionary(grouping: weekShifts) { calendar.startOfDay(for: $0.start) }
            .keys.sorted()
    }

    func shifts(on day: Date) -> [LedgerEntry] {
        weekEntries.filter { calendar.isDate($0.shift.start, inSameDayAs: day) }
    }

    var defaultDateForNewShift: Date {
        if isCurrentWeek {
            let today = calendar.startOfDay(for: Date())
            return calendar.date(byAdding: .hour, value: 9, to: today) ?? Date()
        }
        return calendar.date(byAdding: .hour, value: 9, to: selectedWeekStart) ?? selectedWeekStart
    }

    // MARK: - Week inputs

    func weekInput(for employerID: UUID) -> WeekInput {
        weekInputs[key(for: selectedWeekStart, employerID: employerID)] ?? WeekInput()
    }

    func setBonus(_ value: Decimal, for employerID: UUID) {
        var input = weekInput(for: employerID)
        input.bonus = value
        weekInputs[key(for: selectedWeekStart, employerID: employerID)] = input
    }

    func setActualPaid(_ value: Decimal?, for employerID: UUID) {
        var input = weekInput(for: employerID)
        input.actualPaid = value
        weekInputs[key(for: selectedWeekStart, employerID: employerID)] = input
    }

    // MARK: - Shifts

    func add(_ shift: Shift, employerID: UUID) {
        entries.append(LedgerEntry(shift: shift, employerID: employerID))
        defaultRate = shift.baseRate
        lastEmployerID = employerID
    }

    func update(_ shift: Shift, employerID: UUID) {
        guard let index = entries.firstIndex(where: { $0.shift.id == shift.id }) else { return }
        entries[index] = LedgerEntry(shift: shift, employerID: employerID)
        defaultRate = shift.baseRate
        lastEmployerID = employerID
    }

    func delete(_ shift: Shift) {
        entries.removeAll { $0.shift.id == shift.id }
    }

    // MARK: - Employers

    func addEmployer(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let employer = Employer(name: trimmed)
        employers.append(employer)
        lastEmployerID = employer.id
    }

    func renameEmployer(_ id: UUID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, let index = employers.firstIndex(where: { $0.id == id }) else { return }
        employers[index].name = trimmed
    }

    func deleteEmployer(_ id: UUID) {
        guard employers.count > 1 else { return }
        entries.removeAll { $0.employerID == id }
        employers.removeAll { $0.id == id }
        if lastEmployerID == id { lastEmployerID = employers.first?.id }
    }

    // MARK: - Navigation

    func moveWeek(by weeks: Int) {
        guard let next = calendar.date(byAdding: .day, value: weeks * 7, to: selectedWeekStart) else { return }
        selectedWeekStart = next
    }

    func goToCurrentWeek() {
        selectedWeekStart = workweekStart(containing: Date())
    }

    func workweekStart(containing date: Date) -> Date {
        calculator.workweekStart(containing: date, weekday: 1)
    }

    // MARK: - Persistence

    private func key(for date: Date, employerID: UUID) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date) + "|" + employerID.uuidString
    }

    private func load() {
        guard let data = try? Data(contentsOf: storageURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        entries = snapshot.entries
        employers = snapshot.employers
        weekInputs = snapshot.weekInputs
        jurisdiction = snapshot.jurisdiction
        defaultRate = snapshot.defaultRate
        lastEmployerID = snapshot.lastEmployerID
    }

    private func save() {
        let snapshot = Snapshot(
            entries: entries,
            employers: employers,
            weekInputs: weekInputs,
            jurisdiction: jurisdiction,
            defaultRate: defaultRate,
            lastEmployerID: lastEmployerID
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(snapshot) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }
}
