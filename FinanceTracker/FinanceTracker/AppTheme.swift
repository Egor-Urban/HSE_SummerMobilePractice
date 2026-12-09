// ./FinanceTracker/FinanceTracker/AppTheme.swift

import SwiftUI



enum AppTheme {
    enum Color {
        static let accent = SwiftUI.Color(red: 0.31, green: 0.78, blue: 0.69)

        static let background = SwiftUI.Color(.systemBackground)
        static let surface = SwiftUI.Color(.secondarySystemBackground)

        static let textPrimary = SwiftUI.Color.primary
        static let textSecondary = SwiftUI.Color.secondary

        static let separator = SwiftUI.Color(.separator)

        static let success = SwiftUI.Color.green
        static let danger = SwiftUI.Color.red
        static let warning = SwiftUI.Color.yellow
    }


    enum Font {
        static let screenTitle = SwiftUI.Font.system(size: 32, weight: .medium)
        static let sectionTitle = SwiftUI.Font.system(size: 28, weight: .semibold)
        static let body = SwiftUI.Font.system(size: 17)
        static let button = SwiftUI.Font.system(size: 16, weight: .medium)
        static let caption = SwiftUI.Font.system(size: 14)
        static let icon = SwiftUI.Font.system(size: 64)
    }


    enum Spacing {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 30
        static let xxxl: CGFloat = 48
    }


    enum Radius {
        static let standard: CGFloat = 24
    }
}
