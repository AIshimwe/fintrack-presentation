//
//  AdaptiveRootView.swift
//  FinTrack
//
//  Uses a sidebar-based layout on large screens and tabs on compact screens.
//

import SwiftUI

struct AdaptiveRootView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.appStyle) private var appStyle
    @EnvironmentObject var notificationVM: NotificationCenterViewModel
    var body: some View {
        Group {
            if useSidebarLayout {
                NavigationSplitView {
                    List {
                        NavigationLink {
                            HomePage()
                        } label: {
                            Label(TranslationKeys.Dashboard.home.localized, systemImage: "house.fill")
                        }
                        
                        NavigationLink {
                            TransactionsPage()
                        } label: {
                            Label(TranslationKeys.Dashboard.transactions.localized, systemImage: "list.bullet")
                        }
                        
                        NavigationLink {
                            BudgetPage()
                        } label: {
                            Label(TranslationKeys.Dashboard.budget.localized, systemImage: "chart.pie.fill")
                        }
                        
                        NavigationLink {
                            StatsPage()
                        } label: {
                            Label(TranslationKeys.Dashboard.stats.localized, systemImage: "chart.bar.fill")
                        }
                        
                        NavigationLink {
                            ProfilePage()
                        } label: {
                            Label(TranslationKeys.Dashboard.profile.localized, systemImage: "person.fill")
                        }
                    }
                    .listStyle(.sidebar)
                    .navigationTitle("FinTrack")
                } detail: {
                    NavigationStack {
                        HomePage()
                    }
                }
                .accentColor(appStyle.tabBarIconSelected)
            } else {
                MainTabView()
            }
        }
        .sheet(isPresented: $notificationVM.isPresented) {
            NotificationCenterView()
                .environmentObject(notificationVM)
                .environment(\.appStyle, appStyle)
        }
    }

    private var useSidebarLayout: Bool {
        #if targetEnvironment(macCatalyst)
        return true
        #else
        return horizontalSizeClass == .regular
        #endif
    }
}
