// ./FinanceTracker/FinanceTracker/Screens/Auth/EnterEmailScreen.swift

import SwiftUI
import OSLog



struct EnterEmailScreen: View {
    @State private var email: String
    @State private var invalidEmail: Bool = false
    @FocusState private var isTextFieldFocused: Bool


    private let auth = AuthModule()
    let email_arg: String


    init(email_arg: String) {
        self.email_arg = email_arg
        self._email = State(initialValue: email_arg)
    }


    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text("Sign in with your\nemail address")
                    .font(AppTheme.Font.screenTitle)
                    .multilineTextAlignment(.center)
                    .padding(.top, 60)
                    .padding(.bottom, AppTheme.Spacing.xxxl)

                TextField("Email", text: $email)
                    .font(AppTheme.Font.button)
                    .disableAutocorrection(true)
                    .focused($isTextFieldFocused)
                    .padding(
                        EdgeInsets(top: AppTheme.Spacing.lg, leading: AppTheme.Spacing.md, bottom: AppTheme.Spacing.lg, trailing: AppTheme.Spacing.md)
                    )
                    .background(AppTheme.Color.surface)
                    .clipShape(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                    )
                    .onAppear {
                        isTextFieldFocused = true
                    }
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: email) { oldValue, newValue in
                        if EmailValidator.isValid(newValue) {
                            invalidEmail = false
                        } else {
                            invalidEmail = true
                        }
                    }


                if invalidEmail {
                    Text("Invalid email")
                        .font(AppTheme.Font.caption)
                        .foregroundStyle(AppTheme.Color.danger)
                        .multilineTextAlignment(.center)
                        .padding(.top, 10)
                        .padding(.bottom, AppTheme.Spacing.xxxl)
                }

            }
            .padding(.horizontal, AppTheme.Spacing.sm)

            Spacer()

            VStack(spacing: AppTheme.Spacing.md) {
                (Text("I agree to the ") + Text("terms of use").foregroundColor(AppTheme.Color.accent))
                    .font(AppTheme.Font.caption)
                    .foregroundColor(AppTheme.Color.textSecondary)
                    .onTapGesture {
                        NavigationManager.shared.navigate(to: .termsOfUse(email: email))
                    }

                Button {
                    send_code()
                } label: {
                    Text("Send code")
                        .font(AppTheme.Font.button)
                        .foregroundColor(AppTheme.Color.surface)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .background(
                            invalidEmail || email.isEmpty
                                ? AppTheme.Color.textSecondary
                                : AppTheme.Color.accent
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                        )
                }
                .disabled(invalidEmail || email.isEmpty)
            }
            .padding(.bottom, AppTheme.Spacing.xl)
            .padding(.horizontal, AppTheme.Spacing.sm)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Color.background)
        .onTapGesture {
            isTextFieldFocused = false
        }
    }


    private func send_code() {
        Task {
            await auth.runOtpRequestFlow(email: email)
        }
    }
}
