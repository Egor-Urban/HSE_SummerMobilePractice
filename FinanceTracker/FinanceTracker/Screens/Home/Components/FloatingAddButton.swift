// ./FinanceTracker/FinanceTracker/Screens/Home/Components/FloatingAddButton.swift

import SwiftUI



struct FloatingAddButton: View {
    let action: () -> Void


    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(AppTheme.Color.textPrimary)
                .frame(width: 64, height: 64)
                .clipShape(Circle())
                .glassEffect()
                .overlay(
                    Circle()
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        }
    }
}
