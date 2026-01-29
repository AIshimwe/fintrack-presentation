//
//  AppTheme.swift
//  FinTrack
//
//  Created by Agasaro Auca on 21/08/2025.
//

//
//  AppTheme.swift
//  FinTrack
//

import SwiftUI

struct AppTheme {
    // MARK: - Primary Colors
    let primary: Color
    let accent: Color
    
    // MARK: - Background Colors
    let background: Color
    let surface: Color
    let cardBackground: Color
    let headerBackground: Color
    
    // MARK: - Tab Bar Colors
    let tabBarBackground: Color
    let tabBarIconDefault: Color
    let tabBarIconSelected: Color
    let tabBarBorder: Color
    
    // MARK: - Text Colors
    let textPrimary: Color
    let textSecondary: Color
    let textTertiary: Color
    
    // MARK: - Semantic Colors
    let success: Color
    let warning: Color
    let error: Color
    let income: Color
    let expense: Color
    
    // MARK: - Typography
    let fontFamily: String
    let fontDisplay: String
}

extension AppTheme {
    static let light = AppTheme(
        // Primary Colors - Enhanced Banking App Theme
        primary: Color(hex: "#2563EB"),     // Enhanced blue for better contrast
        accent: Color(hex: "#3B82F6"),      // Lighter blue accent
        
        // Background Colors
        background: Color(hex: "#FAFAFA"),  // Very light gray background
        surface: Color.white,               // Pure white for cards
        cardBackground: Color.white,        // White for card backgrounds
        headerBackground: Color(hex: "#1E40AF"), // Darker blue header background
        
        // Tab Bar Colors
        tabBarBackground: Color.white,      // White tab bar
        tabBarIconDefault: Color(hex: "#9CA3AF"),  // Gray icons
        tabBarIconSelected: Color(hex: "#2563EB"), // Blue selected
        tabBarBorder: Color(hex: "#E5E7EB"),  // Light border
        
        // Text Colors
        textPrimary: Color(hex: "#111827"), // Darker text for better readability
        textSecondary: Color(hex: "#6B7280"), // Medium gray for secondary text
        textTertiary: Color(hex: "#9CA3AF"),  // Light gray for tertiary text
        
        // Semantic Colors
        success: Color(hex: "#10B981"),     // Modern green for success
        warning: Color(hex: "#F59E0B"),     // Amber for warnings
        error: Color(hex: "#EF4444"),       // Modern red for errors
        income: Color(hex: "#10B981"),      // Green for income
        expense: Color(hex: "#EF4444"),     // Red for expenses
        
        // Typography
        fontFamily: "Poppins",
        fontDisplay: "Poppins"
    )
    
    static let dark = AppTheme(
        // Primary Colors - Enhanced Dark Theme
        primary: Color(hex: "#3B82F6"),     // Lighter blue for dark mode
        accent: Color(hex: "#60A5FA"),      // Even lighter blue accent
        
        // Background Colors
        background: Color(hex: "#0F172A"),  // Very dark background
        surface: Color(hex: "#1E293B"),     // Dark surface for cards
        cardBackground: Color(hex: "#1E293B"), // Dark card backgrounds
        headerBackground: Color(hex: "#1E40AF"), // Dark blue header background
        
        // Tab Bar Colors
        tabBarBackground: Color(hex: "#1E293B"),  // Dark surface
        tabBarIconDefault: Color(hex: "#64748B"), // Gray icons for dark
        tabBarIconSelected: Color(hex: "#60A5FA"), // Light blue selected
        tabBarBorder: Color(hex: "#334155"),  // Subtle border
        
        // Text Colors
        textPrimary: Color(hex: "#F8FAFC"), // Very light text for dark backgrounds
        textSecondary: Color(hex: "#CBD5E1"), // Light gray for secondary text
        textTertiary: Color(hex: "#94A3B8"),  // Medium gray for tertiary text
        
        // Semantic Colors
        success: Color(hex: "#10B981"),     // Modern green for success
        warning: Color(hex: "#F59E0B"),     // Amber for warnings
        error: Color(hex: "#EF4444"),       // Modern red for errors
        income: Color(hex: "#10B981"),      // Green for income
        expense: Color(hex: "#EF4444"),     // Red for expenses
        
        // Typography
        fontFamily: "Poppins",
        fontDisplay: "Poppins"
    )
}

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
