//
//  PennyApp.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//

import SwiftUI
import SwiftData

@main
struct PennyApp: App {
    
    @StateObject var viewModel : TransactionViewModel = TransactionViewModel()


    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.colorScheme)
        }
        .modelContainer(for: [Transaction.self])
    }
}
