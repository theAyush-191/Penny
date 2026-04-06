//
//  UserDataModel.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//

import Foundation
import SwiftUI
import SwiftData

struct User:Identifiable{
    var id : UUID = UUID()
    var name : String
}



@Model
class Transaction {
    @Attribute(.unique) var id: UUID
    var userId: UUID
    var title: String
    var amount: Double
    var currencyRaw: String
    var amountInINR: Double
    var typeRaw: String
    var note: String?
    var date: Date

    init(
        id: UUID = UUID(),
        userId: UUID,
        title: String,
        amount: Double,
        currency: Currency,
        amountInINR: Double,
        type: TransactionType,
        note: String?,
        date: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.title = title
        self.amount = amount
        self.currencyRaw = currency.rawValue
        self.amountInINR = amount * currency.exchangeRateToINR
        self.typeRaw = type.rawValue
        self.note = note
        self.date = date
    }
}


extension Transaction {
    var currency: Currency {
        Currency(rawValue: currencyRaw) ?? .inr
    }
    
    var type: TransactionType {
        TransactionType(rawValue: typeRaw) ?? .expense
    }
}


enum TransactionType:String, CaseIterable{
    case income = "Income"
    case expense = "Expense"
    case savings = "Savings"
    
    var color: Color {
        switch self {
        case .income:
            return .green
        case .expense:
            return .red
        case .savings:
            return .blue
        }
    }
}


enum Currency: String, CaseIterable, Identifiable {
    case inr = "INR (₹)"
    case usd = "USD ($)"
    case eur = "EUR (€)"
    
    var id: String { self.rawValue }
    
    var symbol: String {
        switch self {
        case .inr: return "₹"
        case .usd: return "$"
        case .eur: return "€"
        }
    }

    var exchangeRateToINR: Double {
        switch self {
        case .inr: return 1.0
        case .usd: return 83.0
        case .eur: return 90.0
        }
    }

    var rateFromINR: Double {
        return 1.0 / exchangeRateToINR
    }
}


// MARK: - Sample Data Container
//
//struct SampleData {
//
//    static let sampleUser = User(
//        id: UUID(uuidString: "A1B2C3D4-E5F6-1111-2222-333344445555")!,
//        name: "Ayush Singh"
//    )
//
//    static let sampleTransactions: [Transaction] = {
//        let calendar = Calendar.current
//        let now = Date()
//        var list: [Transaction] = []
//
//        func date(daysAgo: Int) -> Date {
//            calendar.date(byAdding: .day, value: -daysAgo, to: now)!
//        }
//
//        // Helper to create a transaction with Snapshot logic automatically
//        func createTx(title: String, amount: Double, type: TransactionType, daysAgo: Int, curr: Currency = .inr) -> Transaction {
//            Transaction(
//                userId: sampleUser.id,
//                title: title,
//                amount: amount,
//                currency: curr,
//                amountInINR: amount * curr.exchangeRateToINR, // This is the "Snapshot"
//                type: type,
//                date: date(daysAgo: daysAgo)
//            )
//        }
//
//        // Month 0 (Current Month)
//        list.append(contentsOf: [
//            createTx(title: "Salary", amount: 50000, type: .income, daysAgo: 3),
//            createTx(title: "Rent", amount: 15000, type: .expense, daysAgo: 2),
//            // Example of a USD transaction in the history
//            createTx(title: "Netflix US", amount: 15, type: .expense, daysAgo: 1, curr: .usd),
//            createTx(title: "SIP Investment", amount: 5000, type: .savings, daysAgo: 0)
//        ])
//
//        // Add more older data (using the helper)
//        list.append(createTx(title: "Dining", amount: 1200, type: .expense, daysAgo: 25))
//        list.append(createTx(title: "Stocks", amount: 8000, type: .savings, daysAgo: 50))
//        list.append(createTx(title: "New Laptop", amount: 85000, type: .expense, daysAgo: 235))
//
//        return list.sorted { $0.date < $1.date }
//    }()
//}
