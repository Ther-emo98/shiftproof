import SwiftUI
import ShiftProofCore

struct ShiftEditorView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    private let existingID: UUID?
    private let employers: [Employer]

    @State private var employerID: UUID
    @State private var start: Date
    @State private var end: Date
    @State private var breakMinutes: Int
    @State private var rateText: String
    @State private var differentialText: String
    @State private var tipsText: String
    @State private var errorMessage: String?

    init(
        entry: LedgerEntry?,
        defaultDate: Date,
        defaultRate: Decimal,
        employers: [Employer],
        defaultEmployerID: UUID
    ) {
        existingID = entry?.shift.id
        self.employers = employers
        _employerID = State(initialValue: entry?.employerID ?? defaultEmployerID)

        let base = entry?.shift.start ?? defaultDate
        _start = State(initialValue: base)
        _end = State(initialValue: entry?.shift.end ?? base.addingTimeInterval(8 * 3600))
        _breakMinutes = State(initialValue: entry?.shift.unpaidBreakMinutes ?? 0)
        _rateText = State(initialValue: Self.text(entry?.shift.baseRate ?? defaultRate))
        _differentialText = State(initialValue: entry.map { Self.text($0.shift.differentialPerHour) } ?? "")
        _tipsText = State(initialValue: entry.map { Self.text($0.shift.tips) } ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                if employers.count > 1 {
                    Section("Employer") {
                        Picker("Employer", selection: $employerID) {
                            ForEach(employers) { employer in
                                Text(employer.name).tag(employer.id)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }

                Section("When") {
                    DatePicker("Start", selection: $start, displayedComponents: [.date, .hourAndMinute])
                    DatePicker("End", selection: $end, displayedComponents: [.date, .hourAndMinute])
                    if crossesMidnight {
                        Text("结束时间早于开始时间，按跨夜班处理（+1 天）。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Stepper("Unpaid break: \(breakMinutes) min", value: $breakMinutes, in: 0...240, step: 15)
                } footer: {
                    Text("只有完全脱离工作的用餐时间才不计薪。20 分钟以内的短休必须计入工时。")
                }

                Section("Pay") {
                    HStack {
                        Text("Hourly rate")
                        Spacer()
                        currencyField($rateText)
                    }
                    HStack {
                        Text("Shift differential")
                        Spacer()
                        currencyField($differentialText, placeholder: "0")
                    }
                    HStack {
                        Text("Tips")
                        Spacer()
                        currencyField($tipsText, placeholder: "0")
                    }
                }

                Section {
                    LabeledContent("Worked", value: Hours.string(preview.workedHours))
                    LabeledContent("Straight pay", value: Money.string(preview.workedHours * preview.effectiveRate))
                }

                if existingID != nil {
                    Section {
                        Button(role: .destructive) {
                            if let shift = existingShift { app.delete(shift) }
                            dismiss()
                        } label: {
                            Text("Delete shift").frame(maxWidth: .infinity)
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red).font(.footnote)
                    }
                }
            }
            .navigationTitle(existingID == nil ? "New shift" : "Edit shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(parsedRate <= 0)
                }
            }
        }
    }

    // MARK: - Derived

    private var existingShift: Shift? {
        guard let existingID else { return nil }
        return app.entries.first { $0.shift.id == existingID }?.shift
    }

    private var effectiveEnd: Date {
        end > start ? end : end.addingTimeInterval(24 * 3600)
    }

    private var crossesMidnight: Bool { end <= start }

    private var preview: Shift {
        Shift(
            start: start,
            end: effectiveEnd,
            unpaidBreakMinutes: breakMinutes,
            baseRate: parsedRate,
            differentialPerHour: parse(differentialText),
            tips: parse(tipsText)
        )
    }

    private var parsedRate: Decimal { parse(rateText) }

    private func parse(_ text: String) -> Decimal {
        let cleaned = text.replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        guard !cleaned.isEmpty else { return 0 }
        return Decimal(string: cleaned, locale: Locale(identifier: "en_US_POSIX")) ?? 0
    }

    private static func text(_ value: Decimal) -> String {
        guard value != 0 else { return "" }
        let d = NSDecimalNumber(decimal: value).doubleValue
        return d == d.rounded() ? String(Int(d)) : String(format: "%.2f", d)
    }

    private func currencyField(_ text: Binding<String>, placeholder: String = "0") -> some View {
        HStack(spacing: 2) {
            Text("$").foregroundStyle(.secondary)
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
        }
    }

    private func save() {
        guard parsedRate > 0 else {
            errorMessage = "时薪必须大于 0。"
            return
        }
        let shift = Shift(
            id: existingID ?? UUID(),
            start: start,
            end: effectiveEnd,
            unpaidBreakMinutes: breakMinutes,
            baseRate: parsedRate,
            differentialPerHour: parse(differentialText),
            tips: parse(tipsText)
        )
        if existingID == nil {
            app.add(shift, employerID: employerID)
        } else {
            app.update(shift, employerID: employerID)
        }
        dismiss()
    }
}
