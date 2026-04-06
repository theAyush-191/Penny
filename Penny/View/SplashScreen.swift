//
//  SplashScreen.swift
//  Penny
//
//  Created by Ayush Singh on 03/04/26.
//

import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var opacity: Double = 0.0
    @EnvironmentObject var viewModel:TransactionViewModel
    
    var body: some View {
        
        if isActive {
            MainTabsView() // your main TabView
        } else {
            
            ZStack {
                
                // Background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    
                    // App Icon
                    Image(systemName: "indianrupeesign.circle.fill")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundStyle(.green)
                        .scaleEffect(opacity)
                        .animation(.easeOut(duration: 1), value: opacity)
                    
                    // App Name
                    Text("FinTrack")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                        .opacity(opacity)
                        .animation(.easeOut(duration: 1.2), value: opacity)
                    
                    // Tagline
                    Text("Your money, simplified")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .opacity(opacity)
                        .animation(.easeOut(duration: 1.4), value: opacity)
                    
                    // Loading indicator
                    ProgressView()
                        .tint(.green)
                        .padding(.top, 20)
                        .opacity(opacity)
                }
            }
            .onAppear {
                
                opacity = 1.0
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        isActive = true
                    }
                }

            }
        }
    }
}

#Preview {
    SplashView().environmentObject(TransactionViewModel())
}
