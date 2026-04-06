//
//  RootView.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//
import SwiftUI
import SwiftData

struct MainTabsView: View {

    @Environment(\.modelContext) var context

    var body: some View {
        TabView {

            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            NavigationStack {
                TransactionsView()
            }
            .tabItem {
                Label("History", systemImage: "list.bullet")
            }

            NavigationStack {
                AnalyticsView()
            }
            .tabItem {
                Label("Stats", systemImage: "chart.bar.fill")
            }

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .task {
            let descriptor = FetchDescriptor<Transaction>()
            let existing = (try? context.fetch(descriptor)) ?? []

            guard existing.isEmpty else { return }

            let userIdKey = "sampleUserId"

            let userId: UUID = {
                if let saved = UserDefaults.standard.string(forKey: userIdKey),
                   let uuid = UUID(uuidString: saved) {
                    return uuid
                } else {
                    let newId = UUID()
                    UserDefaults.standard.set(newId.uuidString, forKey: userIdKey)
                    return newId
                }
            }()

            SampleDataSeeder.seedYear(
                context: context,
                userId: userId
            )
        }
    }
}

#Preview {
    MainTabsView().environmentObject(TransactionViewModel())
}
