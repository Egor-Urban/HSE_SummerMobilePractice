// ./FinanceTracker/FinanceTracker/Screens/Auth/TermsOfUseScreen.swift

import SwiftUI
import OSLog
import MarkdownUI



struct TermsOfUseScreen: View {
    let email: String


    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text("Terms of use")
                    .font(AppTheme.Font.screenTitle)
                    .multilineTextAlignment(.center)
                    .padding(.top, 60)
                    .padding(.bottom, AppTheme.Spacing.xxxl)

            }
            .padding(.horizontal, AppTheme.Spacing.sm)

            ScrollView {
                Markdown(DataModule.load_file("terms_of_use", "md"))
                    .font(AppTheme.Font.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(AppTheme.Color.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))

            Spacer()

            VStack(spacing: AppTheme.Spacing.md) {
                Button {
                    NavigationManager.shared.navigate(to: .enterEmail(email: email))
                } label: {
                    Text("Back")
                        .font(AppTheme.Font.button)
                        .foregroundColor(AppTheme.Color.surface)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .background(AppTheme.Color.accent)
                        .clipShape(
                            RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                        )
                }
            }
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Color.background)
    }
}
