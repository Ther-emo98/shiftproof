import SwiftUI
import ShiftProofCore

struct ContentView: View {
    @State private var ruleChoice: RuleChoice = .federal

    private let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        return c
    }()

    enum RuleChoice: String, CaseIterable, Identifiable {
        case federal = "Federal"
        case california = "California"
        case newYork = "New York"

        var id: String { rawValue }

        var rules: PayRules {
            switch self {
            case .federal: .federal
            case .california: .california
            case .newYork: .newYork
            }
        }
    }

    // 演示数据：周一到周五每天 9 小时，$20/时，$100 奖金，实发 $1000
    private var period: PayPeriod {
        let shifts = (5...9).map { day -> Shift in
            let start = calendar.date(from: DateComponents(year: 2026, month: 1, day: day, hour: 9))!
            let end = start.addingTimeInterval(9 * 3600)
            return Shift(start: start, end: end, baseRate: 20)
        }
        return PayPeriod(shifts: shifts, nondiscretionaryBonus: 100, actualPaid: 1000)
    }

    private var result: PayResult {
        PayCalculator(timeZone: calendar.timeZone).calculate(period, rules: ruleChoice.rules)
    }

    private var actualPaid: Decimal { period.actualPaid ?? 0 }
    private var gap: Decimal { result.gap(against: actualPaid) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    jurisdictionPicker
                    headlineCard
                    rateCard
                    hoursCard
                    daysCard
                    if !result.notes.isEmpty { notesCard }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("This week")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Sections

    private var jurisdictionPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("OVERTIME RULES")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Picker("Rules", selection: $ruleChoice) {
                ForEach(RuleChoice.allCases) { choice in
                    Text(choice.rawValue).tag(choice)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var headlineCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("You should have been paid")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(currency(result.total))
                .font(.system(size: 46, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your check").font(.caption).foregroundStyle(.secondary)
                    Text(currency(actualPaid)).font(.headline)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(gap > 0 ? "Short by" : (gap < 0 ? "Overpaid by" : "Balanced"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(currency(abs(gap)))
                        .font(.headline)
                        .foregroundStyle(gap > 0 ? Color.red : Color.green)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var rateCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("REGULAR RATE")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(currency(result.regularRate))
                    .font(.title2.bold())
                Text("/ hour")
                    .foregroundStyle(.secondary)
            }
            Text("奖金和班次津贴都会抬高这个数——而它决定了每一小时加班值多少钱。")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var hoursCard: some View {
        HStack(spacing: 0) {
            hourPill(title: "Regular", hours: result.regularHours, color: .primary)
            Divider().frame(height: 34)
            hourPill(title: "1.5×", hours: result.overtimeHours, color: .orange)
            Divider().frame(height: 34)
            hourPill(title: "2×", hours: result.doubleTimeHours, color: .red)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func hourPill(title: String, hours: Decimal, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(hoursText(hours))
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var daysCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("DAY BY DAY")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)

            ForEach(Array(result.days.enumerated()), id: \.offset) { index, day in
                if index > 0 { Divider() }
                HStack {
                    Text(dayLabel(day.day))
                        .font(.subheadline)
                    if day.isSeventhDay {
                        Text("7th day")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.orange.opacity(0.18), in: Capsule())
                    }
                    Spacer()
                    Text(hoursText(day.hours))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                    if day.overtimeHours > 0 {
                        Text("+OT \(hoursText(day.overtimeHours))")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.orange)
                    }
                }
                .padding(.vertical, 9)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("WHAT'S GOING ON")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ForEach(Array(result.notes.enumerated()), id: \.offset) { _, note in
                HStack(alignment: .top, spacing: 8) {
                    Text("•").foregroundStyle(.secondary)
                    Text(note).font(.footnote)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Formatting

    private func currency(_ value: Decimal) -> String {
        let number = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: number) ?? "$0.00"
    }

    private func hoursText(_ value: Decimal) -> String {
        let d = NSDecimalNumber(decimal: value).doubleValue
        return d == d.rounded() ? "\(Int(d))h" : String(format: "%.1fh", d)
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }
}

#Preview {
    ContentView()
}
