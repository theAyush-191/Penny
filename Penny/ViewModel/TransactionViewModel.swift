//
//  TransactionViewModel.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//

import SwiftUI
import Foundation
import SwiftData
import Combine


class TransactionViewModel: ObservableObject {
    // MARK: - All Transactions

    // MARK: - CurrentUser
    @Published var currentUser : User =  User(name: "Sir/Ma'am")
    
    @Published var currentCurrency : Currency = Currency.usd
    
    @Published var selectedTheme : Theme = .system

    @Published var spendingLimit: Double = 10000
    
    // MARK: - Get User Teansaction
//    var currentUserTransactions : [Transaction]  {
//        transactions.filter{$0.userId == currentUser.id}
//    }
//    
//    var totalIncome : Double {
//        currentUserTransactions.filter{$0.type == .income}.reduce(0){$0 + $1.amount}
//    }
//    
//    var totalExpense : Double {
//        currentUserTransactions.filter{$0.type == .expense}.reduce(0){$0 + $1.amount}
//    }
//    
//    var totalSavings : Double {
//        currentUserTransactions.filter{$0.type == .savings}.reduce(0){$0 + $1.amount}
//    }
//    
//    var balance : Double {
//        totalIncome - totalExpense - totalSavings
//    }
    
    //MARK: - Theme
    var colorScheme : ColorScheme? {
        switch selectedTheme {
        case .light:
            return .light
        case .dark:
            return .dark
        default:
            return nil
        }
    }
        
    
    // MARK: - Add Transaction
//        func addTransaction(_ transaction: Transaction) {
//            transactions.append(transaction)
//        }
//
//
//        // MARK: - Delete Transaction
//        func deleteTransaction(id: UUID) {
//            transactions.removeAll { $0.id == id }
//        }


        // MARK: - Switch User (for multi-user support)
        func switchUser(to user: User) {
            currentUser = user
        }
    
    //MARK: - Currency Convertor
    
    func convertToBase(amountINR:Double)->String{
        let convertedAmount = amountINR * currentCurrency.rateFromINR
        return  String("\(currentCurrency.symbol)\(String(format: "%.2f", convertedAmount))")
    }
    
    func getGroupedTransactions(
        from transactions: [Transaction],
        userId: UUID,
        filter: filterType,
        search: String
    ) -> [(key: Date, values: [Transaction])] {
        
        let filtered = transactions.filter { transaction in
            
            guard transaction.userId == userId else { return false }
            
            let matchesFilter =
                (filter == .all || transaction.type.rawValue == filter.rawValue)
            
            let matchesSearch =
                search.isEmpty ||
                transaction.title.localizedCaseInsensitiveContains(search) ||
                (transaction.note?.localizedCaseInsensitiveContains(search) ?? false)
            
            return matchesFilter && matchesSearch
        }
        
        let grouped = Dictionary(grouping: filtered) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
        
        return grouped
            .map { (key: $0.key, values: $0.value) }
            .sorted { $0.key > $1.key }
    }
    
}

enum Theme: String, CaseIterable ,Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var id: String { self.rawValue }
}
