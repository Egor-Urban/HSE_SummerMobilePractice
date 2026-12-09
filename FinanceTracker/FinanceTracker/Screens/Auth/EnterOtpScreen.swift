// ./FinanceTracker/FinanceTracker/Screens/Auth/EnterOtpScreen.swift

import SwiftUI
import OSLog



struct EnterOtpScreen: View {
    @State private var code = ""
    @State private var invalidEmail: Bool = false
    @FocusState private var isTextFieldFocused: Bool
    @State private var remainingSeconds = 60
    @State private var timer: Timer?
    @State private var showNetworkError = false


    private let auth = AuthModule()
    let email: String


    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text("Check your email and\nenter the code")
                    .font(AppTheme.Font.screenTitle)
                    .multilineTextAlignment(.center)
                    .padding(.top, 60)
                    .padding(.bottom, AppTheme.Spacing.xxxl)
            }
            .padding(.horizontal, AppTheme.Spacing.sm)


            TextField("123456", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .multilineTextAlignment(.center)
                .font(.system(size: 24, weight: .medium, design: .monospaced))
                .frame(width: 140)
                .padding()
                .background(AppTheme.Color.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
                .onChange(of: code) { _, newValue in
                    code = String(newValue.filter(\.isNumber).prefix(6))
                }
                .onAppear {
                    start_timer()
                }
                .onDisappear {
                    timer?.invalidate()
                }

            Spacer()

            VStack(spacing: AppTheme.Spacing.md) {
                HStack(spacing: AppTheme.Spacing.md) {
                    Button {
                        NavigationManager.shared.navigate(to: .enterEmail(email: ""))
                    } label: {
                        Text("Use a different email")
                            .font(AppTheme.Font.button)
                            .foregroundColor(.primary)
                            .padding(.horizontal, AppTheme.Spacing.lg)
                            .padding(.vertical, AppTheme.Spacing.md)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(
                        .regular,
                        in: RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                    )

                    Spacer()


                    Button {
                        resend_code(email: email)
                    } label: {
                        Text(
                            remainingSeconds > 0
                                ? "\(remainingSeconds)s"
                                : "Resend"
                        )
                        .font(AppTheme.Font.button)
                        .foregroundColor(.primary)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .padding(.vertical, AppTheme.Spacing.md)
                    }
                    .buttonStyle(.plain)
                    .disabled(remainingSeconds > 0)
                    .glassEffect(
                        .regular,
                        in: RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                    )
                    .opacity(remainingSeconds > 0 ? 0.6 : 1)
                }

                Button {
                    check_code()
                } label: {
                    Text("Check code")
                        .font(AppTheme.Font.button)
                        .foregroundColor(AppTheme.Color.surface)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .background(
                            code.count < 6
                                ? AppTheme.Color.textSecondary
                                : AppTheme.Color.accent
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: AppTheme.Radius.standard)
                        )
                }
                .disabled(code.count < 6)

            }
            .padding(
                .bottom,
                isTextFieldFocused
                    ? AppTheme.Spacing.sm
                    : AppTheme.Spacing.xl
            )
            .padding(.horizontal, AppTheme.Spacing.sm)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Color.background)
        .onTapGesture {
            isTextFieldFocused = false
        }
        .alert("Network Error", isPresented: $showNetworkError) {
            Button("Retry") {
                check_code()
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Unable to connect to the server. Please try again.")
        }
    }


    private func check_code() {
        Task {
            let result = await auth.runOtpCheckFlow(email: email, otp: code)

            if result == .networkError {
                showNetworkError = true
            }
        }
    }


    private func start_timer() {
        timer?.invalidate()
        remainingSeconds = 60
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                timer.invalidate()
            }
        }
    }


    private func resend_code(email: String) {
        Task {
            await auth.runOtpRequestFlow(email: email)
        }

        code = ""
        start_timer()
    }

}
