//
//  AnalyticsView.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//
import SwiftUI
import Charts
import SwiftData

struct AnalyticsView: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    @Query var transactions:[Transaction]
    @State private var selectedScope: ChartView.ChartScope = .weekly

    private var dateRangeSubtitle: String {
        let calendar = Calendar.current
        let now = Date()

        switch selectedScope {
        case .weekly:
            guard
                let start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)),
                let end = calendar.date(byAdding: .day, value: 6, to: start)
            else { return "" }

            return "\(start.formatted(.dateTime.day().month())) - \(end.formatted(.dateTime.day().month().year()))"

        case .monthly:
            return now.formatted(.dateTime.month(.wide).year())

        case .yearly:
            return "Full Year \(now.formatted(.dateTime.year()))"
        }
    }

    private var topCategories: [(category: String, amount: Double)] {
        viewModel.getTopCategories(
            from: transactions,
            userId: viewModel.currentUser.id,
            scope: selectedScope
        )
    }

    private var totalExpenseForScope: Double {
        topCategories.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 25) {

                Picker("Timeframe", selection: $selectedScope) {
                    ForEach(ChartView.ChartScope.allCases, id: \.self) { scope in
                        Text(scope.rawValue).tag(scope)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top)

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Spending Trend")
                            .font(.headline)
                        Text(dateRangeSubtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)

                    ChartView(selectedScope: $selectedScope)
                        .padding(15)
                        .background(Color(.secondarySystemBackground).opacity(0.5))
                        .cornerRadius(24)
                        .padding(.horizontal)
                }

                VStack(alignment: .leading, spacing: 16) {

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Category Breakdown")
                                .font(.headline)
                            Text("Distribution by category")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(selectedScope.rawValue)
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal)

                    VStack(spacing: 20) {

                        if topCategories.isEmpty {
                            ContentUnavailableView(
                                "No Data",
                                systemImage: "chart.pie",
                                description: Text("No expenses found for this period.")
                            )
                            .frame(height: 200)
                        } else {

                            Chart(topCategories, id: \.category) { item in
                                SectorMark(
                                    angle: .value("Amount", item.amount),
                                    innerRadius: .ratio(0.65),
                                    angularInset: 2
                                )
                                .cornerRadius(8)
                                .foregroundStyle(by: .value("Category", item.category))
                            }
                            .frame(height: 180)
                            .chartLegend(position: .bottom)

                            VStack(spacing: 12) {
                                ForEach(topCategories.prefix(5), id: \.category) { item in
                                    CategoryAnalyticsRow(
                                        title: item.category,
                                        amount: item.amount,
                                        total: totalExpenseForScope
                                    )
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground).opacity(0.3))
                    .cornerRadius(24)
                    .padding(.horizontal)
                }

                InsightSection(transactions: transactions, scope: selectedScope)
                    .padding(.horizontal)
            }
            .padding(.bottom, 30)
        }
        .navigationTitle("Analytics")
    }
}

struct InsightSection: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    var transactions: [Transaction]
    var scope: ChartView.ChartScope

    var body: some View {

        let topCategories = viewModel.getTopCategories(
            from: transactions,
            userId: viewModel.currentUser.id,
            scope: scope
        )

        let topCategory = topCategories.first?.category ?? "N/A"
        let topAmount = topCategories.first?.amount ?? 0

        VStack(alignment: .leading, spacing: 12) {

            Label("\(scope.rawValue) Insight", systemImage: "lightbulb.fill")
                .font(.headline)
                .foregroundColor(.orange)

            if topAmount > 0 {
                Text("Your highest spending is **\(topCategory)** at **\(viewModel.convertToBase(amountINR: topAmount))**.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                Text("Start logging transactions to see insights.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(20)
    }
}

struct CategoryAnalyticsRow: View {
    @EnvironmentObject var vm: TransactionViewModel
    let title: String
    let amount: Double
    let total: Double

    var percentage: Int {
        total > 0 ? Int((amount / total) * 100) : 0
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())

                ProgressView(value: amount, total: total)
                    .tint(.primary)
                    .scaleEffect(x: 1, y: 0.5)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(vm.convertToBase(amountINR: amount))")
                    .font(.subheadline.bold())

                Text("\(percentage)%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    AnalyticsView()
        .environmentObject(TransactionViewModel())
}
