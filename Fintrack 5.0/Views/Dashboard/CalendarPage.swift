//
//  CalendarPage.swift
//  FinTrack
//
//  Calendar view integrated into the main app navigation
//

import SwiftUI

struct CalendarPage: View {
    @EnvironmentObject var transactionVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        NavigationStack {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                CalendarView()
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    CalendarPage()
        .environmentObject(TransactionViewModel())
        .environmentObject(CurrencyManager.shared)
        .environment(\.appStyle, .light)
}
















