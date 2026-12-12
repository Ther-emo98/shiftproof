import SwiftUI
import ShiftProofCore

struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ContentView: View {
    @Environment(AppState.self) private var app
    @State private var isAdding = false
    @State private var editingEntry: LedgerEntry?
    @State private var showSettings = false
    @State private var shareItem: ShareItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    weekNavigator

                    if app.weekShifts.isEmpty {
                        emptyState
                    } else {
                        summaryCard
                        hoursCard
                        if app.activeEmployers.count > 1 { employersCard }
                        daysCard
                        if !app.result.notes.isEmpty { notesCard }
                        exportButton
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("ShiftProof")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                    .accessibilityLabel("Rules, employers and your check")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { isAdding = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("Add a shift")
                }
            }
            .sheet(isPresented: $isAdding) {
                ShiftEditorView(
                    entry: nil,
                    defaultDate: app.defaultDateForNewShift,
                    defaultRate: app.defaultRate,
                    employers: app.employers,
                    defaultEmployerID: app.currentEmployerID
                )
            }
            .sheet(item: $editingEntry) { entry in
                ShiftEditorView(
                    entry: entry,
                    defaultDate: entry.shift.start,
                    defaultRate: app.defaultRate,
                    employers: app.employers,
                    defaultEmployerID: entry.employerID
                )
            }
            .sheet(isPresented: $showSettings) {
                WeekSettingsView()
            }
            .sheet(item: $shareItem) { item in
                ShareSheet(url: item.url)
                    .presentationDetents([.medium, .large])
            }
            .onAppear {
                #if DEBUG
                // 回归测试用：xcrun simctl launch <udid> app.shiftproof.ios -exportPDF
                if ProcessInfo.processInfo.arguments.contains("-exportPDF"),
                   let item = makeShareItem() {
                    print("PDF_URL: \(item.url.path)")
                }
                #endif
            }
        }
    }

    // MARK: - Week navigation

    private var weekNavigator: some View {
        HStack(spacing: 8) {
            Button { app.moveWeek(by: -1) } label: {
                Image(systemName: "chevron.left")
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 40, height: 34)
            }
            .buttonStyle(.borderless)

            VStack(spacing: 1) {
                Text(app.isCurrentWeek ? "This week" : "Week")
                    .font(.subheadline.weight(.semibold))
                Text(app.weekLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { if !app.isCurrentWeek { app.goToCurrentWeek() } }

            Button { app.moveWeek(by: 1) } label: {
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 40, height: 34)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 2)
    }

    // MARK: - Summary

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("You should have been paid")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(Money.string(app.result.total))
                .font(.system(size: 46, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.55)
                .lineLimit(1)

            Divider()

            if let actual = app.actualPaid, let gap = app.gap {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your check").font(.caption).foregroundStyle(.secondary)
                        Text(Money.string(actual)).font(.headline)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(gap > 0 ? "Short by" : (gap < 0 ? "Overpaid by" : "Balanced"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(Money.string(abs(gap)))
                            .font(.headline)
                            .foregroundStyle(gap > 0 ? Color.red : Color.green)
                    }
                }
            } else {
                Button { showSettings = true } label: {
                    HStack {
                        Text("Compare to your check")
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var hoursCard: some View {
        HStack(spacing: 0) {
            hourPill(title: "Regular", hours: app.result.regularHours, color: .primary)
            Divider().frame(height: 34)
            hourPill(title: "1.5×", hours: app.result.overtimeHours, color: .orange)
            Divider().frame(height: 34)
            hourPill(title: "2×", hours: app.result.doubleTimeHours, color: .red)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func hourPill(title: String, hours: Decimal, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(Hours.string(hours))
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Employers

    private var employersCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("BY EMPLOYER")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)

            ForEach(Array(app.resultsByEmployer.enumerated()), id: \.element.id) { index, item in
                if index > 0 { Divider() }
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.employer.name).font(.subheadline)
                        Text("\(Hours.string(item.result.totalHours)) · \(Hours.string(item.result.overtimeHours)) OT")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let actual = app.weekInput(for: item.employer.id).actualPaid {
                            Text("check \(Money.string(actual))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Text(Money.string(item.result.total))
                        .font(.subheadline.monospacedDigit())
                }
                .padding(.vertical, 9)
            }

            Text("加班按雇主分别认定：两家各 30 小时不产生加班，合并成 60 小时才算就错了。")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.top, 8)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Days

    private var daysCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("DAY BY DAY")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.bottom, 6)

            ForEach(Array(app.daysInWeek.enumerated()), id: \.offset) { index, day in
                if index > 0 { Divider().padding(.vertical, 4) }
                daySection(for: day)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func daySection(for day: Date) -> some View {
        let entries = app.shifts(on: day)
        let dayResult = app.result.days.first { app.calendar.isDate($0.day, inSameDayAs: day) }
        return VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(DayFormat.weekdayDay(day, calendar: app.calendar))
                    .font(.subheadline.weight(.medium))
                if dayResult?.isSeventhDay == true {
                    Text("7th day")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.orange.opacity(0.18), in: Capsule())
                }
                Spacer()
                if let dayResult, dayResult.overtimeHours > 0 {
                    Text("+\(Hours.string(dayResult.overtimeHours)) OT")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.orange)
                }
            }
            ForEach(entries) { entry in
                shiftRow(entry)
            }
        }
        .padding(.vertical, 6)
    }

    private func shiftRow(_ entry: LedgerEntry) -> some View {
        let shift = entry.shift
        let showEmployer = app.activeEmployers.count > 1
        return Button { editingEntry = entry } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(DayFormat.time(shift.start, calendar: app.calendar)) – \(DayFormat.time(shift.end, calendar: app.calendar))")
                        .font(.subheadline)
                    HStack(spacing: 6) {
                        if showEmployer, let employer = app.employer(for: entry.employerID) {
                            Text(employer.name)
                                .padding(.horizontal, 5).padding(.vertical, 1)
                                .background(Color.accentColor.opacity(0.12), in: Capsule())
                        }
                        Text("\(Money.string(shift.baseRate))/h")
                        if shift.differentialPerHour != 0 { Text("+ \(Money.string(shift.differentialPerHour))") }
                        if shift.unpaidBreakMinutes > 0 { Text("· \(shift.unpaidBreakMinutes)m break") }
                        if shift.tips != 0 { Text("· \(Money.string(shift.tips)) tips") }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(Hours.string(shift.workedHours))
                        .font(.subheadline.monospacedDigit())
                    Text(Money.string(shift.workedHours * shift.effectiveRate))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) { app.delete(shift) } label: {
                Label("Delete shift", systemImage: "trash")
            }
        }
    }

    // MARK: - Notes

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("WHAT'S GOING ON")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ForEach(Array(app.result.notes.enumerated()), id: \.offset) { _, note in
                HStack(alignment: .top, spacing: 8) {
                    Text("•").foregroundStyle(.secondary)
                    Text(note).font(.footnote)
                }
            }
            Text("Regular rate \(Money.string(app.result.regularRate)) / hour")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 2)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Export

    private var exportButton: some View {
        Button {
            shareItem = makeShareItem()
        } label: {
            HStack {
                Image(systemName: "square.and.arrow.up")
                Text("Export PDF statement")
                Spacer()
            }
            .font(.subheadline.weight(.medium))
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private func makeShareItem() -> ShareItem? {
        let sections = app.resultsByEmployer.map { item -> PayStatementPDF.Section in
            let entries = app.weekEntries.filter { $0.employerID == item.employer.id }
            let byDay = Dictionary(grouping: entries) { app.calendar.startOfDay(for: $0.shift.start) }
            let rows = byDay.keys.sorted().map { day -> PayStatementPDF.Row in
                let dayEntries = byDay[day] ?? []
                let hours = dayEntries.reduce(Decimal.zero) { $0 + $1.shift.workedHours }
                let pay = dayEntries.reduce(Decimal.zero) { $0 + $1.shift.workedHours * $1.shift.effectiveRate }
                let overtime = item.result.days
                    .first { app.calendar.isDate($0.day, inSameDayAs: day) }?
                    .overtimeHours ?? 0
                return PayStatementPDF.Row(day: day, hours: hours, pay: pay, overtimeHours: overtime)
            }
            return PayStatementPDF.Section(
                employerName: item.employer.name,
                rows: rows,
                result: item.result,
                actualPaid: app.weekInput(for: item.employer.id).actualPaid
            )
        }

        guard let url = PayStatementPDF.render(
            weekLabel: app.weekLabel,
            rulesName: app.jurisdiction.title,
            sections: sections,
            total: app.result,
            actualTotal: app.actualPaid
        ) else { return nil }

        return ShareItem(url: url)
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "clock.badge.checkmark")
                .font(.system(size: 44))
                .foregroundStyle(.tint)
            Text("No shifts this week")
                .font(.headline)
            Text("Add the hours you worked. We'll run the overtime math and tell you what the check should say.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                isAdding = true
            } label: {
                Text("Add your first shift")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.accentColor, in: Capsule())
                    .foregroundStyle(.white)
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .padding(.horizontal, 24)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    ContentView()
        .environment(AppState())
}
