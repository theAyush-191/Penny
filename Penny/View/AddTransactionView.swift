//
//  AddTransactionView.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//
import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: TransactionViewModel
    @Environment(\.modelContext) private var context
    
    @State private var amount: String = ""
    @State private var note: String = ""
    @State private var selectedCategory: String = ""
    @State private var customCategory: String = ""
    @State private var type: TransactionType = .expense
    @State private var transactionDate = Date()
    
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    
    @FocusState private var isAmountFocused: Bool
    @FocusState private var isNoteFocused: Bool
    @FocusState private var isCustomCategoryFocused: Bool
    
    // Categorized Data Structure
    private let categoryMap: [TransactionType: [String]] = [
        .expense: ["Food", "Transport", "Shopping", "Bills", "Health", "Travel", "Entertainment", "Gifts", "Other"],
        .income: ["Salary", "Freelance", "Investment", "Bonus", "Rental", "Other"],
        .savings: ["Emergency", "Retirement", "House", "Car", "Vacation", "Other"]
    ]
    
    var currentCategories: [String] {
        categoryMap[type] ?? []
    }

    var isValid: Bool {
        guard let amt = Double(amount), amt > 0 else { return false }
        let title = selectedCategory == "Other" ? customCategory : selectedCategory
        return !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {

            ScrollView {
                VStack(spacing: 24) {
                    // MARK: HERO AMOUNT INPUT
                    VStack(spacing: 8) {
                        Text("Amount")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(viewModel.currentCurrency.symbol).font(.title.bold())
                            TextField("0", text: $amount)
                                .font(.system(size: 54, weight: .bold, design: .rounded))
                                .keyboardType(.decimalPad)
                                .fixedSize().focused($isAmountFocused)
                        }
                        
                        if viewModel.currentCurrency != .inr, let val = Double(amount) {
                            HStack(spacing: 5) {
                                Image(systemName: "arrow.left.and.right.circle.fill")
                                Text("Will be recorded as ₹\(Int(val * viewModel.currentCurrency.exchangeRateToINR))")
                            }
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                            .padding(.top, -10)
                        }
                    }
                    .padding(.vertical, 10)
                    
                   
                    

                    // MARK: TYPE PICKER
                    Picker("Transaction Type", selection: $type) {
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: type) { _ in

                        selectedCategory = ""
                        customCategory = ""
                    }

                    VStack(alignment: .leading, spacing: 25) {
                        
                        // MARK: DATE SECTION
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Date & Time", systemImage: "calendar")
                                .font(.headline)
                            
                            HStack {
                                DatePicker("", selection: $transactionDate, in: ...Date())
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                Spacer()
                                Button("Today") { transactionDate = Date() }
                                    .font(.caption.bold())
                                    .foregroundColor(.blue)
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        }
                        
                        // MARK: ADAPTIVE CATEGORY GRID
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Select Category", systemImage: "square.grid.2x2")
                                .font(.headline)
                            

                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 10) {
                                ForEach(currentCategories, id: \.self) { cat in
                                    Text(cat)
                                        .font(.caption.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(selectedCategory == cat ? type.color : Color.gray.opacity(0.1))
                                        .foregroundColor(selectedCategory == cat ? .white : .primary)
                                        .cornerRadius(10)
                                        .onTapGesture {
                                            withAnimation(.spring()) { selectedCategory = cat }
                                        }
                                }
                            }
                            
                            if selectedCategory == "Other" {
                                TextField("Category Name", text: $customCategory)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(12)
                                    .transition(.scale.combined(with: .opacity)).focused($isCustomCategoryFocused)
                            }
                        }

                        // MARK: NOTE SECTION
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Note", systemImage: "note.text")
                                .font(.headline)
                            TextField("Optional description...", text: $note)
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12).focused($isNoteFocused)
                        }
                    }
                    .padding(.horizontal)

                    // MARK: SAVE BUTTON
                    Button(action: save) {
                        Text("Save Transaction")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isValid ? Color.primary : Color.gray)
                            .cornerRadius(16)
                    }
                    .disabled(!isValid)
                    .padding(.horizontal)
                }
                .padding(.bottom, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }.alert("Transaction Failed", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .simultaneousGesture(
                TapGesture().onEnded {
                    hideKeyboard()
                }
            )
        
    }
    private func hideKeyboard() {
        isAmountFocused = false
        isNoteFocused = false
        isCustomCategoryFocused = false
    }
    
    private func save() {
        if let finalAmount = Double(amount) {
            let title = (selectedCategory == "Other" ? customCategory : selectedCategory)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let inrValue = finalAmount * viewModel.currentCurrency.exchangeRateToINR
            
            let newTransaction = Transaction(
                userId: viewModel.currentUser.id,
                title: title,
                amount: finalAmount,
                currency: viewModel.currentCurrency,
                amountInINR: inrValue,
                type: type,
                note: note.isEmpty ? nil : note,
                date: transactionDate
            )
            do {
                context.insert(newTransaction)
                try context.save()
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                       showErrorAlert = true
            }

        }
    }
}
#Preview {
   
    AddTransactionView().environmentObject(TransactionViewModel())
}
