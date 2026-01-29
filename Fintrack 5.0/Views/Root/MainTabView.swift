//
//  MainTabView.swift
//  FinTrack
//
//  Created by Agasaro Auca on 30/07/2025.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var notificationVM: NotificationCenterViewModel
    @Environment(\.appStyle) var appStyle
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        TabView {
            NavigationStack {
                HomePage()
            }
                .tabItem {
                    Image(systemName: "house.fill")
                    Text(TranslationKeys.Dashboard.home.localized)
                }
            
            TransactionsPage()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text(TranslationKeys.Dashboard.transactions.localized)
                }
            
            BudgetPage()
                .tabItem {
                    Image(systemName: "chart.pie.fill")
                    Text(TranslationKeys.Dashboard.budget.localized)
                }
            
            StatsPage()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text(TranslationKeys.Dashboard.stats.localized)
                }
            
            ProfilePage()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text(TranslationKeys.Dashboard.profile.localized)
                }
        }
        .accentColor(appStyle.tabBarIconSelected)
        .sheet(isPresented: $notificationVM.isPresented) {
            NotificationCenterView()
                .environmentObject(notificationVM)
                .environment(\.appStyle, appStyle)
        }
        .onAppear {
            configureTabBarAppearance()
        }
        .onChange(of: colorScheme) {
            // Reconfigure tab bar when color scheme changes
            configureTabBarAppearance()
        }
        .onChange(of: authVM.prefersDarkMode) {
            // Reconfigure when user manually toggles dark mode
            configureTabBarAppearance()
        }
    }
    
    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        
        // Background with subtle border
        appearance.backgroundColor = UIColor(appStyle.tabBarBackground)
        appearance.shadowColor = UIColor(appStyle.tabBarBorder)
        
        // Normal (unselected) state
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(appStyle.tabBarIconDefault)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(appStyle.tabBarIconDefault),
            .font: UIFont(name: "Poppins-Medium", size: 11) ?? UIFont.systemFont(ofSize: 11, weight: .medium)
        ]
        
        // Selected state
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(appStyle.tabBarIconSelected)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(appStyle.tabBarIconSelected),
            .font: UIFont(name: "Poppins-SemiBold", size: 11) ?? UIFont.systemFont(ofSize: 11, weight: .semibold)
        ]
        
        // Apply appearance
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        // Force immediate update
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.forEach { window in
                window.allSubviews.forEach { subview in
                    if let tabBar = subview as? UITabBar {
                        tabBar.standardAppearance = appearance
                        tabBar.scrollEdgeAppearance = appearance
                    }
                }
            }
        }
    }
}

// Helper extension to get all subviews
extension UIView {
    var allSubviews: [UIView] {
        var subs = subviews
        for subview in subviews {
            subs.append(contentsOf: subview.allSubviews)
        }
        return subs
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
        .environment(\.appStyle, .light)
}
