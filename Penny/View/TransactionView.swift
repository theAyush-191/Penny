//
//  TransactionView.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//

import SwiftUI
import SwiftData

struct TransactionsView: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    @State private var showAddSheet = false
    @State var selectedFilter: filterType = .all
    @State private var searchText = ""
    @Query var transactions: [Transaction]
    @Environment(\.modelContext) private var context

    // MARK: - Logic (Filtered & Grouped by Date)
    private var groupedTransactions: [(key: Date, values: [Transaction])] {
        viewModel.getGroupedTransactions(
            from: transactions,
            userId: viewModel.currentUser.id,
            filter: selectedFilter,
            search: searchText
        )
    }

    var body: some View {
            VStack(spacing: 0) {
                
                // MARK: - HEADER & SEARCH BAR
                VStack(alignment: .leading, spacing: 15) {
                    Text("Transactions")
                        .font(.system(.largeTitle, design: .rounded).bold())
                    
                    // Search Bar UI
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search by name or note...", text: $searchText)
                            .textFieldStyle(.plain)
                        
                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.top)

                // MARK: - FILTER CHIPS
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(filterType.allCases, id: \.self) { filter in
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedFilter = filter
                                }
                            } label: {
                                Text(filter.rawValue)
                                    .font(.subheadline.bold())
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                                    .background(selectedFilter == filter ? Color.primary : Color.gray.opacity(0.1))
                                    .foregroundColor(selectedFilter == filter ? Color(.systemBackground) : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 15)
                }

                // MARK: - LIST / EMPTY STATE
                if groupedTransactions.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundStyle(.gray.opacity(0.3))
                        Text(searchText.isEmpty ? "No transactions yet" : "No results for \"\(searchText)\"")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(groupedTransactions, id: \.key) { section in
                            Section(
                                header: Text(
                                    section.key.formatted(date: .abbreviated, time: .omitted)
                                )
                                .font(.caption.bold())
                            ) {
                                ForEach(section.values) { transaction in
                                    TransactionCard(data: transaction).environmentObject(viewModel)
                                        .listRowSeparator(.hidden)
                                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                        .swipeActions(edge: .trailing) {
                                            Button(role: .destructive) {
                                                context.delete(transaction)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                floatingAddButton
            }
            .sheet(isPresented: $showAddSheet) {
                AddTransactionView().environmentObject(viewModel)
            }
    }
    
    private var floatingAddButton: some View {
        Button { showAddSheet = true } label: {
            Image(systemName: "plus")
                .font(.title2.bold())
                .foregroundColor(Color(.systemBackground))
                .frame(width: 60, height: 60)
                .background(Color.primary)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        }
        .padding(25)
    }
}

// MARK: - UPDATED TRANSACTION CARD (Receipt Method)

struct TransactionCard: View {
    @EnvironmentObject var vm: TransactionViewModel
    var data: Transaction
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(data.type.color.opacity(0.1))
                    .frame(width: 48, height: 48)
                
                Image(systemName: data.type.icon)
                    .foregroundColor(data.type.color)
                    .font(.system(size: 18, weight: .bold))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(data.title)
                    .font(.headline)
                
                Text(data.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // RECEIPT LOGIC: Shows exactly what was paid at the time
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(data.currency.symbol)\(Int(data.amount))")
                    .font(.system(.headline, design: .rounded).bold())
                    .foregroundColor(data.type.color)
                
                // Optional: Show the INR equivalent in small text if it's a foreign currency
                if data.currency != .inr {
                    Text("≈ ₹\(Int(data.amountInINR))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground).opacity(0.5))
        .cornerRadius(16)
    }
}

extension TransactionType{
    var icon: String {
        switch self {
        case .income:
            return "arrow.down"
        case .expense:
            return "arrow.up"
        case .savings:
            return "lock.fill"
        }
    }
}

enum filterType:String,CaseIterable{
    case all = "All"
    case income = "Income"
    case expense = "Expense"
    case savings = "Savings"
}
#Preview {
    TransactionsView().environmentObject(TransactionViewModel())
}

