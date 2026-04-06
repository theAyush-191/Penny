//
//  SettingView.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    
    // State variables for interactive elements
    @State private var isNotificationsEnabled = true
    @State private var isFaceIDEnabled = true
    @State private var selectedTheme = "System"
    
    @State private var editedName: String = ""
    @State private var limitInput: String = ""
    @State private var isEditingName = false
    
    @FocusState private var isNameFocused: Bool
    @FocusState private var isLimitFocused: Bool
    
//    var currency : Currency{
//        return viewModel.currentCurrency
//    }
//    @State private var selectedCurrency : Currency = currency
    
    var body: some View {
            List {
                // MARK: - PROFILE SECTION
                Section {
                    HStack(spacing: 15) {
                        Circle()
                            .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(viewModel.currentUser.name.prefix(1))
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                            )
                        
                        VStack(alignment: .leading, spacing: 2) {

//                            Text("Premium Member")
//                                .font(.caption)
//                                .foregroundColor(.blue)
                            
                            if isEditingName {
                                TextField("Enter name", text: $editedName).focused($isNameFocused)

                                HStack(spacing:8){
                                    Button("Save") {
                                        let trimmed = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
                                        guard !trimmed.isEmpty else { return }
                                        
                                        viewModel.currentUser.name = trimmed
                                        isEditingName = false
                                        hideKeyboard()
                                    }
                                    .foregroundColor(.blue)
                                    
                                    Button("Cancel") {
                                        editedName = viewModel.currentUser.name
                                        isEditingName = false
                                    }
                                    .foregroundColor(.red)}

                            } else {
                                Text(viewModel.currentUser.name)
                                    .font(.headline)
                                Button("Edit Name") {
                                    isEditingName = true
                                }
                                .font(.caption)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - APP PREFERENCES
                Section("Preferences") {
//                    SettingsNavigationRow(title: "Currency", subtitle: "INR (₹)", icon: "indianrupeesign.circle.fill", iconColor: .green)
                    
                    Picker(selection: $viewModel.currentCurrency) {
                        ForEach(Currency.allCases){ currency in
                            Text(currency.rawValue).tag(currency)
                        }
                    } label: {
                        SettingsIconLabel(title: "Currency", icon: viewModel.currentCurrency.icon, iconColor: .green)
                    }

                    
                    Picker(selection: $viewModel.selectedTheme) {
                        ForEach(Theme.allCases){ theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    } label: {
                        SettingsIconLabel(title: "Theme", icon: "paintbrush.fill", iconColor: .purple)
                    }
                }
                
                Section("Budget") {

                    HStack {
                        Text("Monthly Limit")
                        Spacer()

                        TextField("Enter limit", text: $limitInput)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing).focused($isLimitFocused)
                    }

                    Button("Save Limit") {
                        viewModel.spendingLimit = (Double(limitInput) ?? 0) * viewModel.currentCurrency.exchangeRateToINR
                        hideKeyboard()
                    }
                }
                
                // MARK: - SECURITY & ALERTS
                Section("Security & Notifications") {
                    Toggle(isOn: $isNotificationsEnabled) {
                        SettingsIconLabel(title: "Daily Reminders", icon: "bell.fill", iconColor: .red)
                    }
                    
                    Toggle(isOn: $isFaceIDEnabled) {
                        SettingsIconLabel(title: "Face ID", icon: "faceid", iconColor: .blue)
                    }
                }

                // MARK: - DATA MANAGEMENT
                Section("Data") {
                    Button(role: .destructive) {
                        // Action to clear data
                    } label: {
                        SettingsIconLabel(title: "Clear All Data", icon: "trash.fill", iconColor: .red)
                    }
                    
                    SettingsNavigationRow(title: "Export Data", subtitle: "CSV / PDF", icon: "square.and.arrow.up.fill", iconColor: .gray)
                }

                // MARK: - ABOUT SECTION
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("About Penny")
                            .font(.headline)
                        Text("Penny is a lightweight finance companion designed to help you build better money habits through simple tracking and smart insights.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                } footer: {
                    VStack(spacing: 4) {
                        Text("Version 1.0.4 (2026)")
                        Text("Made with ❤️ for Ayush's Portfolio")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                editedName = viewModel.currentUser.name
                limitInput = viewModel.spendingLimit == 0 ? "" : String(viewModel.spendingLimit)
            }.scrollDismissesKeyboard(.interactively)
        
    }
    
    private func hideKeyboard() {
        isNameFocused = false
        isLimitFocused = false
    }
}

// MARK: - SUPPORTING COMPONENTS

struct SettingsIconLabel: View {
    let title: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.footnote.bold())
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(iconColor)
                .cornerRadius(6)
            
            Text(title)
                .font(.body)
        }
    }
}

struct SettingsNavigationRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        NavigationLink(destination: Text(title)) {
            HStack {
                SettingsIconLabel(title: title, icon: icon, iconColor: iconColor)
                Spacer()
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
}

extension Currency {
    var icon : String {
        switch self {
        case .eur: return "eurosign.circle.fill"
        case .usd: return "dollarsign.circle.fill"
        case .inr: return "indianrupeesign.circle.fill"
        }
    }
}

#Preview {
    SettingsView().environmentObject(TransactionViewModel())
}
