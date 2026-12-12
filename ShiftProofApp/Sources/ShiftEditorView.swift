import SwiftUI
import ShiftProofCore

struct ShiftEditorView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    private let existing: Shift?

    @State private var start: Date
    @State private var end: Date
    @State private var breakMinutes: Int
    @State private var rateText: String
    @State private var differentialText: String
    @State private var tipsText: String
    @State private var errorMessage: String?

    init(shift: Shift?, defaultDate: Date, defaultRate: Decimal) {
        existing = shift
        let base = shift?.start ?? defaultDate
        _start = State(initialValue: base)
        _end = State(initialValue: shift?.end ?? base.addingTimeInterval(8 * 3600))
        _breakMinutes = State(initialValue: shift?.unpaidBreakMinutes ?? 0)
        _rateText = State(initialValue: Self.text(shift?.baseRate ?? defaultRate))
        _differentialText = State(initialValue: shift.map { Self.text($0.differentialPerHour) } ?? "")
        _tipsText = State(initialValue: shift.map { Self.text($0.tips) } ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("When") {
                    DatePicker("Start", selection: $start, displayedComponents: [.date, .hourAndMinute])
                    DatePicker("End", selection: $end, displayedComponents: [.date, .hourAndMinute])
                    if crossesMidnight {
                        Text("结束时间早于开始时间，将按跨夜班处理（+1 天）。")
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
                    HStack {
                        Text("Worked")
                        Spacer()
                        Text(Hours.string(preview.workedHours))
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Straight pay")
                        Spacer()
                        Text(Money.string(preview.workedHours * preview.effectiveRate))
                            .foregroundStyle(.secondary)
                    }
                }

                if existing != nil {
                    Section {
                        Button(role: .destructive) {
                            if let existing { app.delete(existing) }
                            dismiss()
                        } label: {
                            Text("Delete shift")
                                .frame(maxWidth: .infinity)
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red).font(.footnote)
                    }
                }
            }
            .navigationTitle(existing == nil ? "New shift" : "Edit shift")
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

    // MARK: - Preview & parse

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
            id: existing?.id ?? UUID(),
            start: start,
            end: effectiveEnd,
            unpaidBreakMinutes: breakMinutes,
            baseRate: parsedRate,
            differentialPerHour: parse(differentialText),
            tips: parse(tipsText)
        )
        if existing == nil {
            app.add(shift)
        } else {
            app.update(shift)
        }
        dismiss()
    }
}

#Preview {
    ShiftEditorView(shift: nil, defaultDate: Date(), defaultRate: 20)
        .environment(AppState())
}
