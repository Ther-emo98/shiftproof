import SwiftUI
import ShiftProofCore

struct WeekSettingsView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    @State private var showAddEmployer = false
    @State private var draftName = ""
    @State private var renamingEmployer: Employer?
    @State private var renameText = ""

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
                    ForEach(app.employers) { employer in
                        HStack {
                            Text(employer.name)
                            Spacer()
                            Button {
                                renamingEmployer = employer
                                renameText = employer.name
                            } label: {
                                Image(systemName: "pencil")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.borderless)

                            if app.employers.count > 1 {
                                Button(role: .destructive) {
                                    app.deleteEmployer(employer.id)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                    Button {
                        draftName = ""
                        showAddEmployer = true
                    } label: {
                        Label("Add employer", systemImage: "plus")
                    }
                } header: {
                    Text("Employers")
                } footer: {
                    Text("打两份工时，每家单独算加班——这是法律要求，也决定了你到底少没少拿。")
                }

                if app.activeEmployers.isEmpty {
                    Section("This week") {
                        Text("本周还没有班次。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    ForEach(app.activeEmployers) { employer in
                        Section {
                            HStack {
                                Text("Bonus")
                                Spacer()
                                Text("$").foregroundStyle(.secondary)
                                TextField("0", text: bonusBinding(employer.id))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 90)
                            }
                            HStack {
                                Text("Actual check")
                                Spacer()
                                Text("$").foregroundStyle(.secondary)
                                TextField("not yet", text: actualBinding(employer.id))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 90)
                            }
                            if app.weekInput(for: employer.id).actualPaid != nil {
                                Button("Clear check") { app.setActualPaid(nil, for: employer.id) }
                                    .font(.footnote)
                            }
                        } header: {
                            Text("This week · \(employer.name)")
                        } footer: {
                            if employer.id == app.activeEmployers.last?.id {
                                Text("奖金会抬高 regular rate，从而抬高每一小时加班的价值——最容易被算错的地方。")
                            }
                        }
                    }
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
            .alert("New employer", isPresented: $showAddEmployer) {
                TextField("Name", text: $draftName)
                Button("Add") { app.addEmployer(named: draftName) }
                Button("Cancel", role: .cancel) {}
            }
            .alert(
                "Rename employer",
                isPresented: Binding(
                    get: { renamingEmployer != nil },
                    set: { if !$0 { renamingEmployer = nil } }
                )
            ) {
                TextField("Name", text: $renameText)
                Button("Save") {
                    if let employer = renamingEmployer {
                        app.renameEmployer(employer.id, to: renameText)
                    }
                    renamingEmployer = nil
                }
                Button("Cancel", role: .cancel) { renamingEmployer = nil }
            }
        }
    }

    // MARK: - Bindings

    private func bonusBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: {
                let value = app.weekInput(for: id).bonus
                return value == 0 ? "" : "\(value)"
            },
            set: { app.setBonus(parse($0), for: id) }
        )
    }

    private func actualBinding(_ id: UUID) -> Binding<String> {
        Binding(
            get: {
                guard let value = app.weekInput(for: id).actualPaid else { return "" }
                return "\(value)"
            },
            set: { text in
                let trimmed = text.trimmingCharacters(in: .whitespaces)
                app.setActualPaid(trimmed.isEmpty ? nil : parse(trimmed), for: id)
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
