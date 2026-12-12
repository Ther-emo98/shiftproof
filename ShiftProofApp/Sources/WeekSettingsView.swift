import SwiftUI
import ShiftProofCore

struct WeekSettingsView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var app = app

        NavigationStack {
            Form {
                Section {
                    Picker("Rules", selection: $app.jurisdiction) {
                        ForEach(Jurisdiction.allCases) { jurisdiction in
                            Text(jurisdiction.title).tag(jurisdiction)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Overtime rules")
                } footer: {
                    Text(app.jurisdiction.subtitle)
                }

                Section {
                    HStack {
                        Text("Bonus")
                        Spacer()
                        Text("$").foregroundStyle(.secondary)
                        TextField("0", text: bonusBinding)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                    }
                } header: {
                    Text("This week")
                } footer: {
                    Text("非酌情奖金会抬高 regular rate，从而抬高每一小时加班的价值——这是最容易被算错的地方。")
                }

                Section {
                    HStack {
                        Text("Actual check")
                        Spacer()
                        Text("$").foregroundStyle(.secondary)
                        TextField("not yet", text: actualBinding)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                    }
                    if app.weekInput.actualPaid != nil {
                        Button("Clear") { app.setActualPaid(nil) }
                            .font(.footnote)
                    }
                } footer: {
                    Text("填上实发金额，首页会直接告诉你少了多少。")
                }

                Section {
                    LabeledContent("Regular rate", value: Money.string(app.result.regularRate))
                    LabeledContent("Total hours", value: Hours.string(app.result.totalHours))
                } footer: {
                    Text("所有数据只存在这台设备上，不上传、不需要账号。")
                }
            }
            .navigationTitle("Rules & check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var bonusBinding: Binding<String> {
        Binding(
            get: { app.weekInput.bonus == 0 ? "" : "\(app.weekInput.bonus)" },
            set: { app.setBonus(parse($0)) }
        )
    }

    private var actualBinding: Binding<String> {
        Binding(
            get: {
                guard let value = app.weekInput.actualPaid else { return "" }
                return "\(value)"
            },
            set: { text in
                let trimmed = text.trimmingCharacters(in: .whitespaces)
                app.setActualPaid(trimmed.isEmpty ? nil : parse(trimmed))
            }
        )
    }

    private func parse(_ text: String) -> Decimal {
        let cleaned = text.replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        guard !cleaned.isEmpty else { return 0 }
        return Decimal(string: cleaned, locale: Locale(identifier: "en_US_POSIX")) ?? 0
    }
}

#Preview {
    WeekSettingsView()
        .environment(AppState())
}
