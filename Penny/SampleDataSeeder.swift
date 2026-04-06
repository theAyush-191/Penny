//
//  SampleDataSeeder.swift
//  Penny
//
//  Created by Ayush Singh on 06/04/26.
//


import SwiftData
import Foundation

struct SampleDataSeeder {

    static func seedYear(context: ModelContext, userId: UUID) {

        let calendar = Calendar.current
        let now = Date()

        func date(_ daysAgo: Int) -> Date {
            calendar.date(byAdding: .day, value: -daysAgo, to: now)!
        }

        var transactions: [Transaction] = []

        func add(_ title: String, _ amount: Double, _ type: TransactionType, _ daysAgo: Int, _ currency: Currency = .inr) {
            transactions.append(
                Transaction(
                    userId: userId,
                    title: title,
                    amount: amount,
                    currency: currency,
                    amountInINR: amount * currency.exchangeRateToINR,
                    type: type,
                    note: nil,
                    date: date(daysAgo)
                )
            )
        }

        // Income
        for month in 0..<12 {
            add("Salary", 50000, .income, month * 30)
        }

        // Fixed expenses
        for month in 0..<12 {
            add("Rent", 15000, .expense, month * 30 + 2)
            add("Electricity", 2500, .expense, month * 30 + 5)
            add("Internet", 1200, .expense, month * 30 + 6)
            add("Subscriptions", 800, .expense, month * 30 + 7)
        }

        // Groceries
        for week in 0..<52 {
            add("Groceries", Double(Int.random(in: 2500...4000)), .expense, week * 7)
        }

        // Random lifestyle
        for _ in 0..<40 {
            add("Dining Out", Double(Int.random(in: 500...2000)), .expense, Int.random(in: 1...350))
        }

        for _ in 0..<60 {
            add("Transport", Double(Int.random(in: 100...800)), .expense, Int.random(in: 1...365))
        }

        for _ in 0..<15 {
            add("Shopping", Double(Int.random(in: 2000...15000)), .expense, Int.random(in: 10...360))
        }

        // Savings
        for month in 0..<12 {
            add("SIP Investment", 8000, .savings, month * 30 + 10)
        }

        // Big purchases
        add("Laptop", 75000, .expense, 200)
        add("Phone", 55000, .expense, 120)
        add("Flight Ticket", 12000, .expense, 80)
        add("Vacation", 30000, .expense, 30)

        add("Netflix", 15, .expense, 15, .usd)

        transactions.forEach { context.insert($0) }
    }
}