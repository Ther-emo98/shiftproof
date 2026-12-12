import SwiftUI
import ShiftProofCore

struct ContentView: View {
    @Environment(AppState.self) private var app
    @State private var isAdding = false
    @State private var editingShift: Shift?
    @State private var showSettings = false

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
                        daysCard
                        if !app.result.notes.isEmpty { notesCard }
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
                    .accessibilityLabel("Rules and this week's settings")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { isAdding = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("Add a shift")
                }
            }
            .sheet(isPresented: $isAdding) {
                ShiftEditorView(shift: nil, defaultDate: app.defaultDateForNewShift, defaultRate: app.defaultRate)
            }
            .sheet(item: $editingShift) { shift in
                ShiftEditorView(shift: shift, defaultDate: shift.start, defaultRate: app.defaultRate)
            }
            .sheet(isPresented: $showSettings) {
                WeekSettingsView()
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

            if let actual = app.weekInput.actualPaid, let gap = app.gap {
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
        let dayShifts = app.shifts(on: day)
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
            ForEach(dayShifts) { shift in
                shiftRow(shift)
            }
        }
        .padding(.vertical, 6)
    }

    private func shiftRow(_ shift: Shift) -> some View {
        Button { editingShift = shift } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(DayFormat.time(shift.start, calendar: app.calendar)) – \(DayFormat.time(endOf(shift), calendar: app.calendar))")
                        .font(.subheadline)
                    HStack(spacing: 6) {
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

    private func endOf(_ shift: Shift) -> Date {
        shift.end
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
