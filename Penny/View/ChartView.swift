//
//  ChartView.swift
//  Penny
//
//  Created by Ayush Singh on 04/04/26.
//
import SwiftUI
import Charts
import SwiftData

struct ChartView: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    @Query var transactions:[Transaction]
    
    // MARK: - State
    @Binding var selectedScope: ChartScope
    @State private var chartStyle: ChartStyle = .bar
    @State private var visibleTypes: Set<TransactionType> = Set(TransactionType.allCases)
    @State private var referenceDate: Date = Date()

    enum ChartScope: String, CaseIterable {
        case weekly = "Week", monthly = "Month", yearly = "Year"
    }
    
    enum ChartStyle: String, CaseIterable {
        case bar = "Bar", line = "Line"
    }

    private var dateRangeString: String {
        let calendar = Calendar.current
        switch selectedScope {
        case .weekly:
            let start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: referenceDate))!
            let end = calendar.date(byAdding: .day, value: 6, to: start)!
            return "\(start.formatted(.dateTime.day().month())) - \(end.formatted(.dateTime.day().month().year()))"
        case .monthly:
            return referenceDate.formatted(.dateTime.month(.wide).year())
        case .yearly:
            return referenceDate.formatted(.dateTime.year())
        }
    }
    
    var rate : Double { viewModel.currentCurrency.rateFromINR }
    
    var currentUserTransactions: [Transaction] {
        transactions.filter { $0.userId == viewModel.currentUser.id }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Navigation Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(selectedScope.rawValue + "ly Report")
                        .font(.system(.title3, design: .rounded).bold())
                    Text(dateRangeString)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.blue)
                }
                Spacer()
                
                HStack(spacing: 20) {
                    Button(action: { moveDate(by: -1) }) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title2).foregroundStyle(.gray.opacity(0.5))
                    }
                    Button(action: { moveDate(by: 1) }) {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.title2).foregroundStyle(.gray.opacity(0.5))
                    }
                }
            }
            
            // Selection Pickers
            VStack(spacing: 12) {
//                Picker("Scope", selection: $selectedScope) {
//                    ForEach(ChartScope.allCases, id: \.self) { Text($0.rawValue).tag($0) }
//                }.pickerStyle(.segmented)
                
                Picker("Style", selection: $chartStyle) {
                    ForEach(ChartStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
            }

            // MARK: - Optimized Chart
            Chart {
                renderChartContent()
                
                RuleMark(y: .value("Limit", 2000 * rate))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4]))
                    .foregroundStyle(.primary.opacity(0.2))
            }
            .frame(height: 250)
            .chartLegend(.hidden)
            .chartForegroundStyleScale([
                "Income": Color.green, "Expense": Color.red, "Savings": Color.blue
            ])
            .chartXAxis {
                setupXAxis()
            }.chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            // Shows $10, ₹500, etc. on the axis
                            Text("\(viewModel.currentCurrency.symbol)\(Int(amount))")
                                .font(.caption2)
                        }
                    }
                }
            }
            
            // Custom Filter Chips
            HStack {
                ForEach(TransactionType.allCases, id: \.self) { type in
                    // Renamed to CustomFilterChip to avoid redeclaration errors
                    CustomFilterChip(type: type, isVisible: visibleTypes.contains(type)) {
                        if visibleTypes.contains(type) {
                            if visibleTypes.count > 1 { visibleTypes.remove(type) }
                        } else {
                            visibleTypes.insert(type)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground).opacity(0.5))
        .cornerRadius(24)
    }

    // MARK: - Sub-Expressions (Solves Type-Check Timeout)
    @ChartContentBuilder
    private func renderChartContent() -> some ChartContent {
        let allData = viewModel.getChartData(currentUserTransactions:currentUserTransactions ,scope: selectedScope, for: referenceDate)
        let filteredData = allData.filter { visibleTypes.contains($0.label) }
        

        
        ForEach(filteredData) { item in
            if chartStyle == .bar {
                BarMark(
                    x: .value("Date", item.date, unit: selectedScope == .yearly ? .month : .day),
                    y: .value("Amount", item.value * rate)
                )
                .foregroundStyle(by: .value("Type", item.label.rawValue))
                .position(by: .value("Type", item.label.rawValue))
                .cornerRadius(4)
            } else {
                AreaMark(
                    x: .value("Date", item.date, unit: selectedScope == .yearly ? .month : .day),
                    y: .value("Amount", item.value * rate)
                )
                .foregroundStyle(item.label.color.opacity(0.1))
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Date", item.date, unit: selectedScope == .yearly ? .month : .day),
                    y: .value("Amount", item.value * rate)
                )
                .foregroundStyle(by: .value("Type", item.label.rawValue))
                .lineStyle(StrokeStyle(lineWidth: 3))
                .interpolationMethod(.catmullRom)
            }
        }
    }

    private func moveDate(by value: Int) {
        let calendar = Calendar.current
        switch selectedScope {
        case .weekly: referenceDate = calendar.date(byAdding: .weekOfYear, value: value, to: referenceDate)!
        case .monthly: referenceDate = calendar.date(byAdding: .month, value: value, to: referenceDate)!
        case .yearly: referenceDate = calendar.date(byAdding: .year, value: value, to: referenceDate)!
        }
    }
    
    @AxisContentBuilder
    private func setupXAxis() -> some AxisContent {
        switch selectedScope {
        case .weekly:
            AxisMarks(values: .stride(by: .day)) { _ in AxisValueLabel(format: .dateTime.weekday(.abbreviated)) }
        case .monthly:
            AxisMarks(values: .stride(by: .day, count: 5)) { _ in
                AxisGridLine(); AxisTick(); AxisValueLabel(format: .dateTime.day())
            }
        case .yearly:
            AxisMarks(values: .stride(by: .month)) { _ in AxisValueLabel(format: .dateTime.month(.narrow)) }
        }
    }
}

// MARK: - Supporting Views
struct CustomFilterChip: View {
    let type: TransactionType
    let isVisible: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Circle().fill(isVisible ? type.color : .gray.opacity(0.3)).frame(width: 8, height: 8)
                Text(type.rawValue)
                    .font(.caption.bold())
                    .foregroundStyle(isVisible ? .primary : .secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isVisible ? type.color.opacity(0.15) : Color.gray.opacity(0.1))
            .clipShape(Capsule())
        }
    }
}

//#Preview {
//    let vm = TransactionViewModel()
//    ChartView(viewModel: vm,)
//}


