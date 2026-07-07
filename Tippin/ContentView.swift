//
//  ContentView.swift
//  Tippin
//
//  Created by Sade Adeaca on 6/24/26.
//

import Foundation
import PhotosUI
import SwiftData
import SwiftUI

@Model
final class TipRecord {
    var date: Date
    var amount: Double
    var shiftStart: Date?
    var shiftEnd: Date?
    var salesAmount: Double
    var tipOutRate: Double
    var tipOutBasisRawValue: String
    var moodRawValue: String?
    var notes: String

    init(date: Date, amount: Double, shiftStart: Date? = nil, shiftEnd: Date? = nil, salesAmount: Double = 0, tipOutRate: Double = 0, tipOutBasis: TipOutBasis = .tips, mood: ShiftMood = .fun, notes: String = "") {
        self.date = date
        self.amount = amount
        self.shiftStart = shiftStart
        self.shiftEnd = shiftEnd
        self.salesAmount = salesAmount
        self.tipOutRate = tipOutRate
        self.tipOutBasisRawValue = tipOutBasis.rawValue
        self.moodRawValue = mood.rawValue
        self.notes = notes
    }

    var tipOutBasis: TipOutBasis {
        get { TipOutBasis(rawValue: tipOutBasisRawValue) ?? .tips }
        set { tipOutBasisRawValue = newValue.rawValue }
    }

    var mood: ShiftMood {
        get { moodRawValue.flatMap { ShiftMood(rawValue: $0) } ?? .fun }
        set { moodRawValue = newValue.rawValue }
    }
}

struct CalendarDay: Identifiable, Equatable {
    let id = UUID()
    let date: Date?
}

enum AppTheme: String, CaseIterable, Identifiable {
    case green = "Green"
    case blue = "Blue"
    case orange = "Orange"
    case pink = "Pink"
    case purple = "Purple"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .green:
            return .green
        case .blue:
            return .blue
        case .orange:
            return .orange
        case .pink:
            return .pink
        case .purple:
            return .purple
        }
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }

    var iconName: String {
        switch self {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max.fill"
        case .dark:
            return "moon.fill"
        }
    }
}

enum TipOutBasis: String, CaseIterable, Identifiable {
    case tips = "Tip based"
    case sales = "Sales based"

    var id: String { rawValue }
}

enum ShiftMood: String, CaseIterable, Identifiable {
    case angry = "Angry"
    case sad = "Sad"
    case fun = "Fun"
    case money = "Money"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .angry:
            return "exclamationmark.bubble.fill"
        case .sad:
            return "cloud.rain.fill"
        case .fun:
            return "sparkles"
        case .money:
            return "dollarsign.circle.fill"
        }
    }
}

enum HomeTab {
    case calendar
    case dashboard
    case calculator
    case stats
}

enum GrowthPeriod: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"

    var id: String { rawValue }
}

struct TipChartPoint: Identifiable {
    let id = UUID()
    let label: String
    let total: Decimal
}

struct TipStatsSummary {
    let shiftCount: String
    let averagePerShift: String
    let averagePerHour: String
    let averageHoursWorked: String
    let bestWeekday: String
    let bestMonth: String
    let highestEarningShift: String
}

struct TipMonth {
    let month: Date
    let days: [CalendarDay]

    init(containing date: Date, calendar: Calendar = .current) {
        let startOfMonth = calendar.dateInterval(of: .month, for: date)?.start ?? date
        month = startOfMonth

        let range = calendar.range(of: .day, in: .month, for: startOfMonth) ?? 1..<1
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        let leadingBlankCount = (firstWeekday - calendar.firstWeekday + 7) % 7

        var generatedDays = (0..<leadingBlankCount).map { _ in CalendarDay(date: nil) }

        for day in range {
            var components = calendar.dateComponents([.year, .month], from: startOfMonth)
            components.day = day

            if let date = calendar.date(from: components) {
                generatedDays.append(CalendarDay(date: date))
            }
        }

        days = generatedDays
    }
}

struct ContentView: View {
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("displayName") private var displayName = ""
    @AppStorage("userEmail") private var userEmail = ""
    @AppStorage("profilePhotoData") private var profilePhotoData = ""
    @AppStorage("selectedTheme") private var selectedTheme: AppTheme = .green
    @AppStorage("selectedAppearance") private var selectedAppearance: AppAppearance = .system

    var body: some View {
        Group {
            if isSignedIn {
                TipHomeView(displayName: displayName, selectedTheme: $selectedTheme, selectedAppearance: $selectedAppearance, profilePhotoData: $profilePhotoData) {
                    isSignedIn = false
                }
            } else {
                LoginView(selectedTheme: selectedTheme, savedName: displayName, savedEmail: userEmail) { name, email in
                    displayName = name
                    userEmail = email
                    isSignedIn = true
                }
            }
        }
        .tint(selectedTheme.color)
        .preferredColorScheme(selectedAppearance.colorScheme)
    }
}

struct LoginView: View {
    let selectedTheme: AppTheme
    let onSignIn: (String, String) -> Void

    @State private var name: String
    @State private var email: String
    @State private var password = ""

    init(selectedTheme: AppTheme, savedName: String, savedEmail: String, onSignIn: @escaping (String, String) -> Void) {
        self.selectedTheme = selectedTheme
        self.onSignIn = onSignIn
        _name = State(initialValue: savedName)
        _email = State(initialValue: savedEmail)
    }

    private var canSignIn: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && email.contains("@")
            && password.count >= 6
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer(minLength: 28)

                VStack(spacing: 10) {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(selectedTheme.color)

                    Text("Tippin")
                        .font(.largeTitle.weight(.bold))

                    Text("Track every shift from the first tip to the last closeout.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                VStack(spacing: 14) {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.next)
                        .fieldStyle()

                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .fieldStyle()

                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .submitLabel(.go)
                        .fieldStyle()
                        .onSubmit(signIn)
                }

                Button(action: signIn) {
                    Label("Sign in", systemImage: "arrow.right.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canSignIn)

                Spacer()
            }
            .padding(24)
            .frame(maxWidth: 520)
            .background(Color(.systemGroupedBackground))
        }
    }

    private func signIn() {
        guard canSignIn else {
            return
        }

        onSignIn(
            name.trimmingCharacters(in: .whitespacesAndNewlines),
            email.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}

struct TipHomeView: View {
    let displayName: String
    @Binding var selectedTheme: AppTheme
    @Binding var selectedAppearance: AppAppearance
    @Binding var profilePhotoData: String
    let onSignOut: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TipRecord.date) private var tipRecords: [TipRecord]

    @State private var selectedDate = Date()
    @State private var visibleMonth = Date()
    @State private var tipText = ""
    @State private var shiftStart = Date()
    @State private var shiftEnd = Date()
    @State private var salesText = ""
    @State private var tipOutPercentText = ""
    @State private var tipOutBasis: TipOutBasis = .tips
    @State private var shiftMood: ShiftMood = .fun
    @State private var shiftNotes = ""
    @State private var selectedTab: HomeTab = .calendar
    @State private var selectedGrowthPeriod: GrowthPeriod = .week
    @State private var statsStartDate = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
    @State private var statsEndDate = Date()
    @State private var isShowingLineGraph = false
    @State private var isShowingSettings = false
    @State private var isShowingShiftEditor = false
    @State private var saveErrorMessage: String?

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)
    private let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                calendarPage
                    .navigationTitle("Tippin")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { profileToolbar }
            }
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(HomeTab.calendar)

            NavigationStack {
                DashboardPageView(
                    selectedPeriod: $selectedGrowthPeriod,
                    isShowingLineGraph: $isShowingLineGraph,
                    points: chartPoints(for: selectedGrowthPeriod),
                    total: totalTips,
                    selectedTheme: selectedTheme,
                    formattedCurrency: formattedCurrency
                )
                .navigationTitle("Dashboard")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { profileToolbar }
            }
            .tabItem {
                Label("Dashboard", systemImage: "chart.bar.xaxis")
            }
            .tag(HomeTab.dashboard)

            NavigationStack {
                TipOutCalculatorView(selectedTheme: selectedTheme)
                    .navigationTitle("Calculator")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { profileToolbar }
            }
            .tabItem {
                Label("Calculator", systemImage: "percent")
            }
            .tag(HomeTab.calculator)

            NavigationStack {
                StatsPageView(
                    summary: statsSummary,
                    hasShifts: !statsRecords.isEmpty,
                    selectedTheme: selectedTheme,
                    startDate: $statsStartDate,
                    endDate: $statsEndDate
                ) {
                    selectedTab = .calendar
                }
                .navigationTitle("Stats")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { profileToolbar }
            }
            .tabItem {
                Label("Stats", systemImage: "number.square")
            }
            .tag(HomeTab.stats)
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(selectedTheme: $selectedTheme, selectedAppearance: $selectedAppearance, profilePhotoData: $profilePhotoData)
        }
        .sheet(isPresented: $isShowingShiftEditor) {
            ShiftEditorView(
                selectedDateTitle: selectedDateTitle,
                selectedTipSummary: selectedTipSummary,
                tipText: $tipText,
                shiftStart: $shiftStart,
                shiftEnd: $shiftEnd,
                salesText: $salesText,
                tipOutPercentText: $tipOutPercentText,
                tipOutBasis: $tipOutBasis,
                shiftMood: $shiftMood,
                shiftNotes: $shiftNotes,
                currentShiftDurationText: currentShiftDurationText,
                predictedTipOutText: predictedTipOutText,
                predictedTakeHomeText: predictedTakeHomeText,
                hasSavedShift: tipRecord(for: selectedDate) != nil,
                canSave: parsedTipAmount != nil,
                selectedTheme: selectedTheme,
                onSave: saveTip,
                onDelete: clearTip
            )
        }
        .alert("Save Failed", isPresented: Binding(
            get: { saveErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    saveErrorMessage = nil
                }
            }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "Tippin could not save this shift.")
        }
        .onAppear {
            syncTipText(with: selectedDate)
        }
    }

    private var calendarPage: some View {
        ScrollView {
            VStack(spacing: 18) {
                monthHeader

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }

                    ForEach(TipMonth(containing: visibleMonth, calendar: calendar).days) { day in
                        calendarDayCell(day)
                    }
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(selectedTheme.color.opacity(0.2), lineWidth: 1)
                }
                .padding(.horizontal)

                selectedDayEditor
                    .padding(.bottom, 8)
            }
            .padding(.top, 8)
        }
        .background(Color(.systemGroupedBackground))
    }

    @ToolbarContentBuilder
    private var profileToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Text(displayName)

                Button {
                    isShowingSettings = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }

                Button(role: .destructive, action: onSignOut) {
                    Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                }
            } label: {
                ProfilePhotoView(profilePhotoData: profilePhotoData, size: 30, themeColor: selectedTheme.color)
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                moveMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.bordered)
            .clipShape(Circle())

            Spacer()

            Text(monthTitle)
                .font(.title2.weight(.bold))

            Spacer()

            Button {
                moveMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.bordered)
            .clipShape(Circle())
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var selectedDayEditor: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(selectedDateTitle)
                    .font(.headline)

                Text(selectedTipSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if tipRecord(for: selectedDate) != nil {
                    Text(currentShiftDurationText)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(savedTipOutSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Label(savedMoodSummary, systemImage: savedMoodIconName)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if !shiftNotes.isEmpty {
                        Label(shiftNotes, systemImage: "note.text")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }

            Button {
                syncTipText(with: selectedDate)
                isShowingShiftEditor = true
            } label: {
                Label(tipRecord(for: selectedDate) == nil ? "Add shift" : "Edit shift", systemImage: "square.and.pencil")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        let startIndex = calendar.firstWeekday - 1
        return Array(symbols[startIndex...] + symbols[..<startIndex])
    }

    private var monthTitle: String {
        visibleMonth.formatted(.dateTime.month(.wide).year())
    }

    private var selectedDateTitle: String {
        selectedDate.formatted(.dateTime.weekday(.wide).month(.wide).day().year())
    }

    private var selectedTipSummary: String {
        let day = calendar.startOfDay(for: selectedDate)

        guard let record = tipRecord(for: day) else {
            return "No tip added for this day yet."
        }

        return "Take-home tip: \(formattedCurrency(takeHomeTips(for: record)))"
    }

    private var parsedTipAmount: Decimal? {
        decimalValue(from: tipText)
    }

    private var parsedSalesAmount: Decimal {
        decimalValue(from: salesText) ?? 0
    }

    private var parsedTipOutRate: Decimal {
        guard let percent = decimalValue(from: tipOutPercentText) else {
            return 0
        }

        return max(0, min(percent, 100)) / 100
    }

    private var predictedTipOutBase: Decimal {
        tipOutBasis == .sales ? parsedSalesAmount : (parsedTipAmount ?? 0)
    }

    private var predictedTipOutAmount: Decimal {
        predictedTipOutBase * parsedTipOutRate
    }

    private var predictedTakeHomeAmount: Decimal {
        max((parsedTipAmount ?? 0) - predictedTipOutAmount, 0)
    }

    private var predictedTipOutText: String {
        "Estimated tip-out: \(formattedCurrency(predictedTipOutAmount))"
    }

    private var predictedTakeHomeText: String {
        "Predicted take-home: \(formattedCurrency(predictedTakeHomeAmount))"
    }

    private var currentShiftDurationText: String {
        let day = calendar.startOfDay(for: selectedDate)
        let start = shiftTime(on: day, from: shiftStart)
        let end = adjustedShiftEnd(start: start, end: shiftTime(on: day, from: shiftEnd))
        let hours = end.timeIntervalSince(start) / 3600

        return "Shift length: \(formattedHours(hours))"
    }

    private var savedTipOutSummary: String {
        guard let record = tipRecord(for: selectedDate), record.tipOutRate > 0 else {
            return "No tip-out saved"
        }

        return "Tip-out: \(formattedCurrency(tipOutAmount(for: record))) · \(record.tipOutBasis.rawValue)"
    }

    private var savedMoodSummary: String {
        guard let record = tipRecord(for: selectedDate) else {
            return "Mood not saved"
        }

        return "Shift mood: \(record.mood.rawValue)"
    }

    private var savedMoodIconName: String {
        tipRecord(for: selectedDate)?.mood.iconName ?? "sparkles"
    }

    private var totalTips: Decimal {
        tipRecords.reduce(0) { total, record in
            total + takeHomeTips(for: record)
        }
    }

    private var statsRecords: [TipRecord] {
        let start = min(calendar.startOfDay(for: statsStartDate), calendar.startOfDay(for: statsEndDate))
        let end = max(calendar.startOfDay(for: statsStartDate), calendar.startOfDay(for: statsEndDate))
        let inclusiveEnd = calendar.date(byAdding: .day, value: 1, to: end) ?? end

        return tipRecords.filter { record in
            record.date >= start && record.date < inclusiveEnd
        }
    }

    private var statsSummary: TipStatsSummary {
        summary(for: statsRecords)
    }

    private func summary(for records: [TipRecord]) -> TipStatsSummary {
        guard !records.isEmpty else {
            return TipStatsSummary(
                shiftCount: "0",
                averagePerShift: "$0.00",
                averagePerHour: "Add hours to unlock",
                averageHoursWorked: "No shift times yet",
                bestWeekday: "No shifts in range",
                bestMonth: "No shifts in range",
                highestEarningShift: "No shifts in range"
            )
        }

        let total = totalTips(for: records)
        let averagePerShift = total / Decimal(records.count)

        return TipStatsSummary(
            shiftCount: "\(records.count)",
            averagePerShift: formattedCurrency(averagePerShift),
            averagePerHour: averagePerHourText(for: records),
            averageHoursWorked: averageHoursWorkedText(for: records),
            bestWeekday: bestWeekdayText(for: records),
            bestMonth: bestMonthText(for: records),
            highestEarningShift: highestEarningShiftText(for: records)
        )
    }

    private func chartPoints(for period: GrowthPeriod) -> [TipChartPoint] {
        switch period {
        case .week:
            return weekChartPoints()
        case .month:
            return monthChartPoints()
        case .year:
            return yearChartPoints()
        }
    }

    private func weekChartPoints() -> [TipChartPoint] {
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start else {
            return []
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "E"

        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: weekStart) else {
                return nil
            }

            return TipChartPoint(label: formatter.string(from: date), total: totalForDay(date))
        }
    }

    private func monthChartPoints() -> [TipChartPoint] {
        let visibleMonthStart = calendar.dateInterval(of: .month, for: visibleMonth)?.start ?? visibleMonth
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        return stride(from: 5, through: 0, by: -1).compactMap { offset in
            guard let month = calendar.date(byAdding: .month, value: -offset, to: visibleMonthStart),
                  let interval = calendar.dateInterval(of: .month, for: month) else {
                return nil
            }

            return TipChartPoint(label: formatter.string(from: month), total: totalForInterval(interval))
        }
    }

    private func yearChartPoints() -> [TipChartPoint] {
        let yearStart = calendar.dateInterval(of: .year, for: selectedDate)?.start ?? selectedDate
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"

        return stride(from: 4, through: 0, by: -1).compactMap { offset in
            guard let year = calendar.date(byAdding: .year, value: -offset, to: yearStart),
                  let interval = calendar.dateInterval(of: .year, for: year) else {
                return nil
            }

            return TipChartPoint(label: formatter.string(from: year), total: totalForInterval(interval))
        }
    }

    private func totalForDay(_ date: Date) -> Decimal {
        guard let record = tipRecord(for: date) else {
            return 0
        }

        return takeHomeTips(for: record)
    }

    private func totalForInterval(_ interval: DateInterval) -> Decimal {
        tipRecords.reduce(0) { total, record in
            interval.contains(record.date) ? total + takeHomeTips(for: record) : total
        }
    }

    private func tipOutAmount(for record: TipRecord) -> Decimal {
        let baseAmount = record.tipOutBasis == .sales ? Decimal(record.salesAmount) : Decimal(record.amount)
        return baseAmount * Decimal(record.tipOutRate)
    }

    private func takeHomeTips(for record: TipRecord) -> Decimal {
        max(Decimal(record.amount) - tipOutAmount(for: record), 0)
    }

    private func totalTips(for records: [TipRecord]) -> Decimal {
        records.reduce(0) { total, record in
            total + takeHomeTips(for: record)
        }
    }

    private func averagePerHourText(for records: [TipRecord]) -> String {
        var totalAmount: Decimal = 0
        var totalHours: Double = 0

        for record in records {
            guard let hours = shiftDurationHours(for: record), hours > 0 else {
                continue
            }

            totalAmount += takeHomeTips(for: record)
            totalHours += hours
        }

        guard totalHours > 0 else {
            return "Add shift times to unlock"
        }

        let average = totalAmount / Decimal(totalHours)
        return "\(formattedCurrency(average))/hr"
    }

    private func averageHoursWorkedText(for records: [TipRecord]) -> String {
        let hours = records.compactMap { shiftDurationHours(for: $0) }

        guard !hours.isEmpty else {
            return "Add shift times to unlock"
        }

        let average = hours.reduce(0, +) / Double(hours.count)
        return formattedHours(average)
    }

    private func shiftDurationHours(for record: TipRecord) -> Double? {
        guard let shiftStart = record.shiftStart, let shiftEnd = record.shiftEnd else {
            return nil
        }

        let duration = shiftEnd.timeIntervalSince(shiftStart)
        return duration > 0 ? duration / 3600 : nil
    }

    private func bestWeekdayText(for records: [TipRecord]) -> String {
        var totals: [Int: Decimal] = [:]

        for record in records {
            let weekday = calendar.component(.weekday, from: record.date)
            totals[weekday, default: 0] += takeHomeTips(for: record)
        }

        guard let best = totals.max(by: { $0.value < $1.value }) else {
            return "No shifts in range"
        }

        let weekdayName = calendar.weekdaySymbols[best.key - 1]
        return "\(weekdayName) · \(formattedCurrency(best.value))"
    }

    private func bestMonthText(for records: [TipRecord]) -> String {
        var totals: [String: (date: Date, total: Decimal)] = [:]

        for record in records {
            let components = calendar.dateComponents([.year, .month], from: record.date)
            let key = "\(components.year ?? 0)-\(components.month ?? 0)"
            let monthDate = calendar.date(from: components) ?? record.date
            let current = totals[key]?.total ?? 0
            totals[key] = (monthDate, current + takeHomeTips(for: record))
        }

        guard let best = totals.values.max(by: { $0.total < $1.total }) else {
            return "No shifts in range"
        }

        return "\(best.date.formatted(.dateTime.month(.wide).year())) · \(formattedCurrency(best.total))"
    }

    private func highestEarningShiftText(for records: [TipRecord]) -> String {
        guard let record = records.max(by: { takeHomeTips(for: $0) < takeHomeTips(for: $1) }) else {
            return "No shifts in range"
        }

        let date = record.date.formatted(.dateTime.month(.abbreviated).day().year())
        return "\(date) · \(formattedCurrency(takeHomeTips(for: record)))"
    }

    private func calendarDayCell(_ day: CalendarDay) -> some View {
        Group {
            if let date = day.date {
                let futureDate = isFutureDate(date)

                Button {
                    guard !futureDate else {
                        return
                    }

                    selectedDate = date
                    visibleMonth = date
                    syncTipText(with: date)
                } label: {
                    VStack(spacing: 5) {
                        Text("\(calendar.component(.day, from: date))")
                            .font(.body.weight(isSelected(date) ? .bold : .regular))

                        Circle()
                            .fill(hasTip(for: date) ? selectedTheme.color : Color.clear)
                            .frame(width: 6, height: 6)
                    }
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(isSelected(date) ? selectedTheme.color.opacity(0.16) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .opacity(futureDate ? 0.62 : 1)
                }
                .buttonStyle(.plain)
                .disabled(futureDate)
                .foregroundStyle(calendarDayForeground(for: date))
            } else {
                Color.clear
                    .frame(minHeight: 46)
            }
        }
    }

    private func moveMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: visibleMonth) else {
            return
        }

        visibleMonth = newMonth
    }

    private func saveTip() {
        guard let amount = parsedTipAmount else {
            return
        }

        let day = calendar.startOfDay(for: selectedDate)
        let doubleAmount = NSDecimalNumber(decimal: amount).doubleValue
        let savedShiftStart = shiftTime(on: day, from: shiftStart)
        let savedShiftEnd = adjustedShiftEnd(start: savedShiftStart, end: shiftTime(on: day, from: shiftEnd))
        let savedSalesAmount = NSDecimalNumber(decimal: parsedSalesAmount).doubleValue
        let savedTipOutRate = NSDecimalNumber(decimal: parsedTipOutRate).doubleValue
        let savedNotes = shiftNotes.trimmingCharacters(in: .whitespacesAndNewlines)

        if let record = tipRecord(for: day) {
            record.amount = doubleAmount
            record.shiftStart = savedShiftStart
            record.shiftEnd = savedShiftEnd
            record.salesAmount = savedSalesAmount
            record.tipOutRate = savedTipOutRate
            record.tipOutBasis = tipOutBasis
            record.mood = shiftMood
            record.notes = savedNotes
        } else {
            modelContext.insert(TipRecord(date: day, amount: doubleAmount, shiftStart: savedShiftStart, shiftEnd: savedShiftEnd, salesAmount: savedSalesAmount, tipOutRate: savedTipOutRate, tipOutBasis: tipOutBasis, mood: shiftMood, notes: savedNotes))
        }

        do {
            try modelContext.save()
            tipText = formattedPlainNumber(amount)
            saveErrorMessage = nil
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func clearTip() {
        guard let record = tipRecord(for: selectedDate) else {
            return
        }

        modelContext.delete(record)

        do {
            try modelContext.save()
            tipText = ""
            salesText = ""
            tipOutPercentText = ""
            tipOutBasis = .tips
            shiftMood = .fun
            shiftNotes = ""
            saveErrorMessage = nil
            syncShiftTimes(with: selectedDate)
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func syncTipText(with date: Date) {
        if let record = tipRecord(for: date) {
            tipText = formattedPlainNumber(Decimal(record.amount))
            salesText = record.salesAmount > 0 ? formattedPlainNumber(Decimal(record.salesAmount)) : ""
            tipOutPercentText = formattedPlainNumber(Decimal(record.tipOutRate) * 100)
            tipOutBasis = record.tipOutBasis
            shiftMood = record.mood
            shiftNotes = record.notes
        } else {
            tipText = ""
            salesText = ""
            tipOutPercentText = ""
            tipOutBasis = .tips
            shiftMood = .fun
            shiftNotes = ""
        }

        syncShiftTimes(with: date)
    }

    private func hasTip(for date: Date) -> Bool {
        tipRecord(for: date) != nil
    }

    private func tipRecord(for date: Date) -> TipRecord? {
        let day = calendar.startOfDay(for: date)

        return tipRecords.first { record in
            calendar.isDate(record.date, inSameDayAs: day)
        }
    }

    private func syncShiftTimes(with date: Date) {
        if let record = tipRecord(for: date), let savedStart = record.shiftStart, let savedEnd = record.shiftEnd {
            shiftStart = savedStart
            shiftEnd = savedEnd
            return
        }

        let day = calendar.startOfDay(for: date)
        shiftStart = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: day) ?? day
        shiftEnd = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: day) ?? day
    }

    private func shiftTime(on day: Date, from time: Date) -> Date {
        let components = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: components.hour ?? 0, minute: components.minute ?? 0, second: 0, of: day) ?? day
    }

    private func adjustedShiftEnd(start: Date, end: Date) -> Date {
        if end > start {
            return end
        }

        return calendar.date(byAdding: .day, value: 1, to: end) ?? end
    }

    private func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }

    private func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    private func isFutureDate(_ date: Date) -> Bool {
        calendar.startOfDay(for: date) > calendar.startOfDay(for: Date())
    }

    private func calendarDayForeground(for date: Date) -> Color {
        if isFutureDate(date) {
            return .secondary
        }

        return isToday(date) ? selectedTheme.color : .primary
    }

    private func decimalValue(from text: String) -> Decimal? {
        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "%", with: "")
            .replacingOccurrences(of: ",", with: "")

        guard !cleanedText.isEmpty else {
            return nil
        }

        return Decimal(string: cleanedText).flatMap { $0 >= 0 ? $0 : nil }
    }

    private func formattedCurrency(_ amount: Decimal) -> String {
        currencyFormatter.string(from: amount as NSDecimalNumber) ?? "$\(amount)"
    }

    private func formattedPlainNumber(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount)"
    }

    private func formattedHours(_ hours: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 1
        formatter.minimumFractionDigits = 0
        return "\(formatter.string(from: NSNumber(value: hours)) ?? "0") hr"
    }
}

struct ShiftEditorView: View {
    let selectedDateTitle: String
    let selectedTipSummary: String
    @Binding var tipText: String
    @Binding var shiftStart: Date
    @Binding var shiftEnd: Date
    @Binding var salesText: String
    @Binding var tipOutPercentText: String
    @Binding var tipOutBasis: TipOutBasis
    @Binding var shiftMood: ShiftMood
    @Binding var shiftNotes: String
    let currentShiftDurationText: String
    let predictedTipOutText: String
    let predictedTakeHomeText: String
    let hasSavedShift: Bool
    let canSave: Bool
    let selectedTheme: AppTheme
    let onSave: () -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Shift") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedDateTitle)
                            .font(.headline)

                        Text(selectedTipSummary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)

                    DatePicker("Started shift", selection: $shiftStart, displayedComponents: .hourAndMinute)

                    DatePicker("Ended shift", selection: $shiftEnd, displayedComponents: .hourAndMinute)

                    Text(currentShiftDurationText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("How was the shift?") {
                    HStack(spacing: 10) {
                        ForEach(ShiftMood.allCases) { mood in
                            Button {
                                shiftMood = mood
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: mood.iconName)
                                        .font(.title3)

                                    Text(mood.rawValue)
                                        .font(.caption.weight(.semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 72)
                                .foregroundStyle(shiftMood == mood ? .white : .primary)
                                .background(shiftMood == mood ? selectedTheme.color : Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Tips") {
                    TextField("Tip amount", text: $tipText)
                        .keyboardType(.decimalPad)
                }

                Section("Tip-Out Predictor") {
                    Picker("Tip-out basis", selection: $tipOutBasis) {
                        ForEach(TipOutBasis.allCases) { basis in
                            Text(basis.rawValue).tag(basis)
                        }
                    }
                    .pickerStyle(.segmented)

                    if tipOutBasis == .sales {
                        TextField("Total sales", text: $salesText)
                            .keyboardType(.decimalPad)
                    }

                    TextField("Tip-out percent", text: $tipOutPercentText)
                        .keyboardType(.decimalPad)

                    VStack(alignment: .leading, spacing: 6) {
                        Label(predictedTipOutText, systemImage: "minus.circle")
                            .foregroundStyle(.secondary)

                        Label(predictedTakeHomeText, systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .foregroundStyle(selectedTheme.color)
                    }
                    .font(.subheadline)
                    .padding(.vertical, 4)
                }

                Section("Notes") {
                    TextField("Notes about this shift", text: $shiftNotes, axis: .vertical)
                        .lineLimit(3...6)
                }

                if hasSavedShift {
                    Section {
                        Button(role: .destructive) {
                            onDelete()
                            dismiss()
                        } label: {
                            Label("Remove shift", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle(hasSavedShift ? "Edit Shift" : "Add Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
        .tint(selectedTheme.color)
    }
}

struct TipOutCalculatorView: View {
    let selectedTheme: AppTheme

    @State private var tipAmountText = ""
    @State private var salesText = ""
    @State private var tipOutPercentText = ""
    @State private var tipOutBasis: TipOutBasis = .tips

    private let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private var tipAmount: Decimal {
        decimalValue(from: tipAmountText) ?? 0
    }

    private var salesAmount: Decimal {
        decimalValue(from: salesText) ?? 0
    }

    private var tipOutRate: Decimal {
        guard let percent = decimalValue(from: tipOutPercentText) else {
            return 0
        }

        return max(0, min(percent, 100)) / 100
    }

    private var tipOutBase: Decimal {
        tipOutBasis == .sales ? salesAmount : tipAmount
    }

    private var tipOutAmount: Decimal {
        tipOutBase * tipOutRate
    }

    private var takeHomeAmount: Decimal {
        max(tipAmount - tipOutAmount, 0)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(selectedTheme.color.opacity(0.14))

                        Image(systemName: "percent")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(selectedTheme.color)
                    }
                    .frame(width: 54, height: 54)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Tip-Out Calculator")
                            .font(.headline)

                        Text(formattedCurrency(takeHomeAmount))
                            .font(.largeTitle.weight(.bold))
                    }
                }

                VStack(spacing: 12) {
                    TextField("Gross tips", text: $tipAmountText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)

                    Picker("Tip-out basis", selection: $tipOutBasis) {
                        ForEach(TipOutBasis.allCases) { basis in
                            Text(basis.rawValue).tag(basis)
                        }
                    }
                    .pickerStyle(.segmented)

                    if tipOutBasis == .sales {
                        TextField("Total sales", text: $salesText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }

                    TextField("Tip-out percent", text: $tipOutPercentText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(spacing: 10) {
                    CalculatorResultRow(title: "Estimated tip-out", value: formattedCurrency(tipOutAmount), iconName: "minus.circle", themeColor: selectedTheme.color)
                    CalculatorResultRow(title: "Predicted take-home", value: formattedCurrency(takeHomeAmount), iconName: "checkmark.circle.fill", themeColor: selectedTheme.color)
                }

                Button {
                    tipAmountText = ""
                    salesText = ""
                    tipOutPercentText = ""
                    tipOutBasis = .tips
                } label: {
                    Label("Clear calculator", systemImage: "xmark.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(tipAmountText.isEmpty && salesText.isEmpty && tipOutPercentText.isEmpty && tipOutBasis == .tips)
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func decimalValue(from text: String) -> Decimal? {
        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "%", with: "")
            .replacingOccurrences(of: ",", with: "")

        guard !cleanedText.isEmpty else {
            return nil
        }

        return Decimal(string: cleanedText).flatMap { $0 >= 0 ? $0 : nil }
    }

    private func formattedCurrency(_ amount: Decimal) -> String {
        currencyFormatter.string(from: amount as NSDecimalNumber) ?? "$\(amount)"
    }
}

struct CalculatorResultRow: View {
    let title: String
    let value: String
    let iconName: String
    let themeColor: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.headline)
                .foregroundStyle(themeColor)
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.title3.weight(.bold))
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct StatsPageView: View {
    let summary: TipStatsSummary
    let hasShifts: Bool
    let selectedTheme: AppTheme
    @Binding var startDate: Date
    @Binding var endDate: Date
    let onAdd: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(selectedTheme.color.opacity(0.14))

                        Image(systemName: "number.square.fill")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(selectedTheme.color)
                    }
                    .frame(width: 54, height: 54)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Server Stats")
                            .font(.headline)

                        Text("\(summary.shiftCount) shifts tracked")
                            .font(.title3.weight(.bold))
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Time Period")
                        .font(.headline)

                    StatsDatePickerRow(title: "From", date: $startDate)
                    StatsDatePickerRow(title: "To", date: $endDate)
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(spacing: 10) {
                    StatRowView(title: "Average per shift", value: summary.averagePerShift, iconName: "dollarsign.circle", themeColor: selectedTheme.color)
                    StatRowView(title: "Average per hour", value: summary.averagePerHour, iconName: "clock", themeColor: selectedTheme.color)
                    StatRowView(title: "Average hours worked", value: summary.averageHoursWorked, iconName: "timer", themeColor: selectedTheme.color)
                    StatRowView(title: "Best weekday", value: summary.bestWeekday, iconName: "calendar.badge.clock", themeColor: selectedTheme.color)
                    StatRowView(title: "Best month", value: summary.bestMonth, iconName: "calendar", themeColor: selectedTheme.color)
                    StatRowView(title: "Highest earning shift", value: summary.highestEarningShift, iconName: "star.circle", themeColor: selectedTheme.color)
                }

                if !hasShifts {
                    Button(action: onAdd) {
                        Label("Add", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
    }
}

struct StatsDatePickerRow: View {
    let title: String
    @Binding var date: Date

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 48, alignment: .leading)

            Spacer(minLength: 12)

            DatePicker(title, selection: $date, displayedComponents: .date)
                .datePickerStyle(.compact)
                .labelsHidden()
                .fixedSize()
        }
    }
}

struct StatRowView: View {
    let title: String
    let value: String
    let iconName: String
    let themeColor: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.headline)
                .foregroundStyle(themeColor)
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct DashboardPageView: View {
    @Binding var selectedPeriod: GrowthPeriod
    @Binding var isShowingLineGraph: Bool

    let points: [TipChartPoint]
    let total: Decimal
    let selectedTheme: AppTheme
    let formattedCurrency: (Decimal) -> String

    @AppStorage("weeklyGoal") private var weeklyGoal = ""
    @AppStorage("monthlyGoal") private var monthlyGoal = ""
    @AppStorage("yearlyGoal") private var yearlyGoal = ""

    private var activeGoalText: Binding<String> {
        Binding {
            switch selectedPeriod {
            case .week:
                return weeklyGoal
            case .month:
                return monthlyGoal
            case .year:
                return yearlyGoal
            }
        } set: { newValue in
            switch selectedPeriod {
            case .week:
                weeklyGoal = newValue
            case .month:
                monthlyGoal = newValue
            case .year:
                yearlyGoal = newValue
            }
        }
    }

    private var activeGoalAmount: Decimal? {
        decimalValue(from: activeGoalText.wrappedValue)
    }

    private var periodTotal: Decimal {
        switch selectedPeriod {
        case .week:
            return points.reduce(0) { $0 + $1.total }
        case .month, .year:
            return points.last?.total ?? 0
        }
    }

    private var chartGoalValue: Decimal? {
        guard let activeGoalAmount, activeGoalAmount > 0 else {
            return nil
        }

        switch selectedPeriod {
        case .week:
            return activeGoalAmount / Decimal(max(points.count, 1))
        case .month, .year:
            return activeGoalAmount
        }
    }

    private var goalProgress: Double {
        guard let activeGoalAmount, activeGoalAmount > 0 else {
            return 0
        }

        return min(NSDecimalNumber(decimal: periodTotal / activeGoalAmount).doubleValue, 1)
    }

    private var goalStatusText: String {
        guard let activeGoalAmount, activeGoalAmount > 0 else {
            return "Set a \(selectedPeriod.rawValue.lowercased()) goal"
        }

        return "\(formattedCurrency(periodTotal)) of \(formattedCurrency(activeGoalAmount))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(selectedTheme.color.opacity(0.14))

                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(selectedTheme.color)
                    }
                    .frame(width: 54, height: 54)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Money Progress")
                            .font(.headline)

                        Text(formattedCurrency(total))
                            .font(.largeTitle.weight(.bold))
                    }
                }

                Picker("Growth period", selection: $selectedPeriod) {
                    ForEach(GrowthPeriod.allCases) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)

                Toggle(isOn: $isShowingLineGraph) {
                    Label(isShowingLineGraph ? "Line graph" : "Bar chart", systemImage: isShowingLineGraph ? "chart.xyaxis.line" : "chart.bar.fill")
                        .font(.headline)
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                if isShowingLineGraph {
                    TipLineGraphView(
                        points: points,
                        goalValue: chartGoalValue,
                        themeColor: selectedTheme.color,
                        formattedCurrency: formattedCurrency
                    )
                } else {
                    TipProgressChartView(
                        points: points,
                        goalValue: chartGoalValue,
                        themeColor: selectedTheme.color,
                        formattedCurrency: formattedCurrency
                    )
                }

                goalSection
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
    }

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Goal", systemImage: "target")
                    .font(.headline)

                Spacer()

                Text(goalStatusText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            TextField("\(selectedPeriod.rawValue) goal", text: activeGoalText)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)

            ProgressView(value: goalProgress)
                .tint(selectedTheme.color)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func decimalValue(from text: String) -> Decimal? {
        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")

        guard !cleanedText.isEmpty else {
            return nil
        }

        return Decimal(string: cleanedText).flatMap { $0 >= 0 ? $0 : nil }
    }
}

struct TipProgressChartView: View {
    let points: [TipChartPoint]
    let goalValue: Decimal?
    let themeColor: Color
    let formattedCurrency: (Decimal) -> String

    private var maxTotal: Double {
        max(points.map { doubleValue($0.total) }.max() ?? 0, goalValue.map(doubleValue) ?? 0, 1)
    }

    private var hasTips: Bool {
        points.contains { $0.total > 0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Earnings Growth")
                .font(.title3.weight(.bold))

            if let goalValue, goalValue > 0 {
                Label("Goal line: \(formattedCurrency(goalValue))", systemImage: "target")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ZStack(alignment: .topLeading) {
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(points) { point in
                        VStack(spacing: 8) {
                            Text(point.total > 0 ? formattedCurrency(point.total) : "")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.55)
                                .frame(height: 16)

                            GeometryReader { proxy in
                                let barHeight = hasTips ? max(10, proxy.size.height * doubleValue(point.total) / maxTotal) : 28

                                VStack {
                                    Spacer(minLength: 0)

                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(hasTips ? themeColor : Color.secondary.opacity(0.18))
                                        .frame(height: barHeight)
                                }
                            }
                            .frame(height: 220)

                            Text(point.label)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                goalLineOverlay(topPadding: 16, plotHeight: 220)
            }
            .frame(minHeight: 268)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func goalLineOverlay(topPadding: CGFloat, plotHeight: CGFloat) -> some View {
        GeometryReader { proxy in
            if let goalValue, goalValue > 0 {
                let yOffset = topPadding + plotHeight - (plotHeight * min(doubleValue(goalValue) / maxTotal, 1))

                Path { path in
                    path.move(to: CGPoint(x: 0, y: yOffset))
                    path.addLine(to: CGPoint(x: proxy.size.width, y: yOffset))
                }
                .stroke(themeColor.opacity(0.7), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
            }
        }
        .allowsHitTesting(false)
    }

    private func doubleValue(_ decimal: Decimal) -> Double {
        NSDecimalNumber(decimal: decimal).doubleValue
    }
}

struct TipLineGraphView: View {
    let points: [TipChartPoint]
    let goalValue: Decimal?
    let themeColor: Color
    let formattedCurrency: (Decimal) -> String

    private var maxTotal: Double {
        max(points.map { doubleValue($0.total) }.max() ?? 0, goalValue.map(doubleValue) ?? 0, 1)
    }

    private var hasTips: Bool {
        points.contains { $0.total > 0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Money Over Time")
                .font(.title3.weight(.bold))

            if let goalValue, goalValue > 0 {
                Label("Goal line: \(formattedCurrency(goalValue))", systemImage: "target")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .trailing) {
                        Text(formattedCurrency(Decimal(maxTotal)))
                            .font(.caption2.weight(.semibold))

                        Spacer()

                        Text("$0")
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundStyle(.secondary)
                    .frame(width: 58, height: 220)

                    GeometryReader { proxy in
                        let plotPoints = plottedPoints(in: proxy.size)

                        ZStack {
                            Path { path in
                                path.move(to: CGPoint(x: 0, y: 0))
                                path.addLine(to: CGPoint(x: 0, y: proxy.size.height))
                                path.addLine(to: CGPoint(x: proxy.size.width, y: proxy.size.height))
                            }
                            .stroke(Color.secondary.opacity(0.35), lineWidth: 1)

                            Path { path in
                                path.move(to: CGPoint(x: 0, y: proxy.size.height / 2))
                                path.addLine(to: CGPoint(x: proxy.size.width, y: proxy.size.height / 2))
                            }
                            .stroke(Color.secondary.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))

                            if let goalValue, goalValue > 0 {
                                let goalY = proxy.size.height - (proxy.size.height * min(doubleValue(goalValue) / maxTotal, 1))

                                Path { path in
                                    path.move(to: CGPoint(x: 0, y: goalY))
                                    path.addLine(to: CGPoint(x: proxy.size.width, y: goalY))
                                }
                                .stroke(themeColor.opacity(0.7), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                            }

                            if hasTips {
                                Path { path in
                                    guard let firstPoint = plotPoints.first else {
                                        return
                                    }

                                    path.move(to: firstPoint)

                                    for point in plotPoints.dropFirst() {
                                        path.addLine(to: point)
                                    }
                                }
                                .stroke(themeColor, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))

                                ForEach(Array(plotPoints.enumerated()), id: \.offset) { _, point in
                                    Circle()
                                        .fill(themeColor)
                                        .frame(width: 9, height: 9)
                                        .position(point)
                                }
                            }
                        }
                    }
                    .frame(height: 220)
                }

                HStack(spacing: 10) {
                    Color.clear
                        .frame(width: 58)

                    HStack(spacing: 0) {
                        ForEach(points) { point in
                            Text(point.label)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func plottedPoints(in size: CGSize) -> [CGPoint] {
        guard points.count > 1 else {
            return []
        }

        return points.enumerated().map { index, point in
            let xStep = size.width / Double(points.count - 1)
            let x = Double(index) * xStep
            let yRatio = doubleValue(point.total) / maxTotal
            let y = size.height - (size.height * yRatio)
            return CGPoint(x: x, y: y)
        }
    }

    private func doubleValue(_ decimal: Decimal) -> Double {
        NSDecimalNumber(decimal: decimal).doubleValue
    }
}

struct SettingsView: View {
    @Binding var selectedTheme: AppTheme
    @Binding var selectedAppearance: AppAppearance
    @Binding var profilePhotoData: String

    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            List {
                Section("Profile Photo") {
                    HStack(spacing: 14) {
                        ProfilePhotoView(profilePhotoData: profilePhotoData, size: 58, themeColor: selectedTheme.color)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Your photo")
                                .font(.headline)

                            Text(profilePhotoData.isEmpty ? "No photo selected" : "Photo selected")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(profilePhotoData.isEmpty ? "Choose photo" : "Change photo", systemImage: "photo")
                    }

                    if !profilePhotoData.isEmpty {
                        Button(role: .destructive) {
                            profilePhotoData = ""
                            selectedPhotoItem = nil
                        } label: {
                            Label("Remove photo", systemImage: "trash")
                        }
                    }
                }

                Section("Appearance") {
                    ForEach(AppAppearance.allCases) { appearance in
                        Button {
                            selectedAppearance = appearance
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: appearance.iconName)
                                    .foregroundStyle(selectedTheme.color)
                                    .frame(width: 24)

                                Text(appearance.rawValue)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if selectedAppearance == appearance {
                                    Image(systemName: "checkmark")
                                        .font(.headline)
                                        .foregroundStyle(selectedTheme.color)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section("Color Theme") {
                    ForEach(AppTheme.allCases) { theme in
                        Button {
                            selectedTheme = theme
                        } label: {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(theme.color)
                                    .frame(width: 24, height: 24)

                                Text(theme.rawValue)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if selectedTheme == theme {
                                    Image(systemName: "checkmark")
                                        .font(.headline)
                                        .foregroundStyle(theme.color)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .tint(selectedTheme.color)
        .task(id: selectedPhotoItem) {
            await loadSelectedPhoto()
        }
    }

    private func loadSelectedPhoto() async {
        guard let selectedPhotoItem else {
            return
        }

        do {
            if let data = try await selectedPhotoItem.loadTransferable(type: Data.self) {
                profilePhotoData = data.base64EncodedString()
            }
        } catch {
            profilePhotoData = ""
        }
    }
}

struct ProfilePhotoView: View {
    let profilePhotoData: String
    let size: CGFloat
    let themeColor: Color

    var body: some View {
        Group {
            if let image = profileImage {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(themeColor)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        }
    }

    private var profileImage: Image? {
        guard let data = Data(base64Encoded: profilePhotoData), let uiImage = UIImage(data: data) else {
            return nil
        }

        return Image(uiImage: uiImage)
    }
}

private extension View {
    func fieldStyle() -> some View {
        self
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TipRecord.self, inMemory: true)
}

#Preview("Home") {
    @Previewable @State var selectedTheme: AppTheme = .green
    @Previewable @State var selectedAppearance: AppAppearance = .system
    @Previewable @State var profilePhotoData = ""

    TipHomeView(displayName: "Twin", selectedTheme: $selectedTheme, selectedAppearance: $selectedAppearance, profilePhotoData: $profilePhotoData) {}
        .modelContainer(for: TipRecord.self, inMemory: true)
}
#Preview("Dashboard Graph") {
    @Previewable @State var selectedPeriod: GrowthPeriod = .week
    @Previewable @State var isShowingLineGraph = true

    DashboardPageView(
        selectedPeriod: $selectedPeriod,
        isShowingLineGraph: $isShowingLineGraph,
        points: [
            TipChartPoint(label: "Sun", total: 80),
            TipChartPoint(label: "Mon", total: 120),
            TipChartPoint(label: "Tue", total: 95),
            TipChartPoint(label: "Wed", total: 180),
            TipChartPoint(label: "Thu", total: 150),
            TipChartPoint(label: "Fri", total: 240),
            TipChartPoint(label: "Sat", total: 210)
        ],
        total: 1075,
        selectedTheme: .green,
        formattedCurrency: { amount in
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            return formatter.string(from: amount as NSDecimalNumber) ?? "$\(amount)"
        }
    )
}

