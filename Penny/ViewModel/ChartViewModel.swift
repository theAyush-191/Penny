//
//  ChartViewModel.swift
//  Penny
//
//  Created by Ayush Singh on 04/04/26.
//
import Foundation

extension TransactionViewModel {
    // Groups expenses by title/category for the Home Dashboard Pie Chart
    func getTopCategories(
        from transactions: [Transaction],
        userId: UUID
    ) -> [(category: String, amount: Double)] {
        let expenses = transactions.filter {
                $0.userId == userId && $0.type == .expense
            }
        let grouped = Dictionary(grouping: expenses, by: { $0.title })
        
        let result = grouped.map { (key, value) in
            (category: key, amount: value.reduce(0) { $0 + $1.amount })
        }
        
        return result.sorted { $0.amount > $1.amount }
    }

    func getTopCategories(
        from transactions: [Transaction],
        userId: UUID,
        scope: ChartView.ChartScope
    ) -> [(category: String, amount: Double)] {
        let calendar = Calendar.current
        let now = Date()
        
        // 1. Filter transactions by the chosen timeframe
        let filteredByTime = transactions.filter { transaction in
            
            guard transaction.userId == userId else { return false }
            
            switch scope {
            case .weekly:
                return calendar.isDate(transaction.date, equalTo: now, toGranularity: .weekOfYear)
            case .monthly:
                return calendar.isDate(transaction.date, equalTo: now, toGranularity: .month)
            case .yearly:
                return calendar.isDate(transaction.date, equalTo: now, toGranularity: .year)
            }
        }
        
        // 2. Filter for expenses and group
        let expenses = filteredByTime.filter { $0.type == .expense }
        let grouped = Dictionary(grouping: expenses, by: { $0.title })
        
        return grouped.map { (category: $0.key, amount: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.amount > $1.amount }
    }

    func getComparisonData(
        from transactions: [Transaction],
        userId: UUID,
        scope: ChartView.ChartScope
    ) -> (current: Double, previous: Double, percent: Double) {
        let calendar = Calendar.current
        let now = Date()
        
        let currentTotal: Double
        let previousTotal: Double
        
        switch scope {
        case .weekly:
            // Define current week range (Sun-Sat)
            let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
            guard let startOfThisWeek = calendar.date(from: components) else { return (0, 0, 0) }
            
            currentTotal = transactions
                .filter { $0.userId == userId && $0.date >= startOfThisWeek && $0.type == .expense }
                .reduce(0) { $0 + $1.amount }
            
            // Define last week range
            let startOfLastWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: startOfThisWeek)!
            previousTotal = transactions
                .filter { $0.userId == userId && $0.date >= startOfLastWeek && $0.date < startOfThisWeek && $0.type == .expense }
                .reduce(0) { $0 + $1.amount }
                
        case .monthly:
            let startOfThisMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            currentTotal = transactions
                .filter { $0.userId == userId && $0.date >= startOfThisMonth && $0.type == .expense }
                .reduce(0) { $0 + $1.amount }
            
            let startOfLastMonth = calendar.date(byAdding: .month, value: -1, to: startOfThisMonth)!
            previousTotal = transactions
                .filter { $0.userId == userId && $0.date >= startOfLastMonth && $0.date < startOfThisMonth && $0.type == .expense }
                .reduce(0) { $0 + $1.amount }
        default:
            return (0, 0, 0)
        }
        
        let diff = currentTotal - previousTotal
        // Calculate percentage change
        let percent = previousTotal != 0 ? (diff / previousTotal) * 100 : 0
        
        return (currentTotal, previousTotal, percent)
    }


    func getChartData( currentUserTransactions: [Transaction] ,scope: ChartView.ChartScope, for refDate: Date) -> [ChartModel] {
        let calendar = Calendar.current
        
        switch scope {
        case .weekly:
            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: refDate))!
            let range = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: startOfWeek) }
            return fetchDailyInternal( currentUserTransactions:currentUserTransactions ,for: range, types: TransactionType.allCases)
            
        case .monthly:
            let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: refDate))!
            let daysInMonth = calendar.range(of: .day, in: .month, for: refDate)!.count
            let range = (0..<daysInMonth).compactMap { calendar.date(byAdding: .day, value: $0, to: startOfMonth) }
            return fetchDailyInternal( currentUserTransactions: currentUserTransactions ,for: range, types: TransactionType.allCases)
            
        case .yearly:
            let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: refDate))!
            var yearlyData: [ChartModel] = []
            for m in 0..<12 {
                let monthDate = calendar.date(byAdding: .month, value: m, to: startOfYear)!
                let monthTransactions = currentUserTransactions.filter { calendar.isDate($0.date, equalTo: monthDate, toGranularity: .month) }
                for type in TransactionType.allCases {
                    let total = monthTransactions.filter { $0.type == type }.reduce(0) { $0 + $1.amount }
                    yearlyData.append(ChartModel(label: type, value: total, date: monthDate))
                }
            }
            return yearlyData
        }
    }
    
    // Changed name to ensure it's distinct and defined inside this extension
    private func fetchDailyInternal( currentUserTransactions: [Transaction] ,for range: [Date], types: [TransactionType]) -> [ChartModel] {
        let calendar = Calendar.current
        return range.flatMap { date in
            types.map { type in
                let total = currentUserTransactions
                    .filter { calendar.isDate($0.date, inSameDayAs: date) && $0.type == type }
                    .reduce(0) { $0 + $1.amount }
                return ChartModel(label: type, value: total, date: date)
            }
        }
    }
}
