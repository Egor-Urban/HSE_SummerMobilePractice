// ./FinanceTracker/FinanceTracker/Modules/AuthModule/AuthModule.swift

import Foundation
import OSLog



enum OtpCheckResult {
    case success
    case networkError
}


final class AuthModule {
    private let network: NetworkManager
    private let keychain: KeychainService
    private let nav: NavigationManager
    private struct EmptyBody: Encodable {}
    private struct LogoutResponse: Decodable { let success: Bool }


    init(network: NetworkManager = .shared, keychain: KeychainService = .shared, nav: NavigationManager = .shared) {
        self.network = network
        self.keychain = keychain
        self.nav = nav
    }


    func runStartupFlow() async {
        guard await check_server() else {
            nav.navigate(to: .networkError)

            return
        }
        await check_token()
    }


    func runOtpRequestFlow(email: String) async {
        guard await request_otp(email: email) else {
            nav.navigate(to: .networkError)

            return
        }
        nav.navigate(to: .enterOtp(email: email))
    }


    func runOtpCheckFlow(email: String, otp: String) async -> OtpCheckResult {
        guard await check_otp(email: email, otp: otp) else {
            return .networkError
        }

        nav.navigate(to: .home)

        return .success
    }


    private func check_server() async -> Bool {
        for attempt in 1...3 {
            if await ping() {
                AppLogger.network.info("Server reachable (attempt \(attempt)/3)")

                return true
            }
            AppLogger.network.warning("Ping failed (\(attempt)/3)")
        }
        AppLogger.network.error("Server unreachable after 3 attempts")

        return false
    }


    private func ping() async -> Bool {
        do {
            let response: PingResponse = try await network.get(url: API.Default.ping)

            return response.status == "ok"
        } catch {
            AppLogger.network.error("Ping failed: \(error)")

            return false
        }
    }


    func deleteAccount() async {
        do {
            guard let token = keychain.readToken() else {
                AppLogger.auth.error("deleteAccount: no token in keychain")
                nav.navigate(to: .enterEmail(email: ""))

                return
            }

            let response: DeleteAccountResponse = try await network.delete(url: API.Auth.deleteAccount, token: token)

            if response.success {
                keychain.deleteToken()
                nav.navigate(to: .enterEmail(email: ""))
            }
        } catch NetworkError.unauthorized {
            AppLogger.auth.error("deleteAccount: 401 - token invalid")
            keychain.deleteToken()
            nav.navigate(to: .enterEmail(email: ""))
        } catch NetworkError.serverError(let code) {
            AppLogger.auth.error("deleteAccount: server error \(code)")
        } catch {
            AppLogger.auth.error("deleteAccount: \(error.localizedDescription)")
        }
    }


    func logout() async {
        guard let token = keychain.readToken() else {
            nav.navigate(to: .enterEmail(email: ""))

            return
        }

        do {
            let _: LogoutResponse = try await network.post(url: API.Auth.logout, body: EmptyBody(), token: token)
        } catch {
            AppLogger.auth.error("Logout request failed: \(error)")
        }

        keychain.deleteToken()
        nav.navigate(to: .enterEmail(email: ""))
    }


    private func request_otp(email: String) async -> Bool {
        for attempt in 1...3 {
            if await send_email(email: email) {
                AppLogger.network.info("Email sent (attempt \(attempt)/3)")

                return true
            }
            AppLogger.network.warning("Email sending failed (\(attempt)/3)")
        }
        AppLogger.network.error("Server unreachable after 3 attempts.")

        return false
    }


    private func check_otp(email: String, otp: String) async -> Bool {
        for attempt in 1...3 {
            if await send_otp(email: email, otp: otp) {
                AppLogger.network.info("Otp sent (attempt \(attempt)/3)")

                return true
            }
            AppLogger.network.warning("Otp sending failed (\(attempt)/3)")
        }
        AppLogger.network.error("Server unreachable after 3 attempts.")

        return false
    }


    private func send_otp(email: String, otp: String) async -> Bool {
        do {
            let request = SendOtpRequest(email: email, otp: otp)
            let response: SendOtpResponse = try await network.post(url: API.Auth.checkOtp, body: request)
            let token = response.token
            keychain.saveToken(token)

            return response.status == "ok"
        } catch {
            AppLogger.network.error("Send email failed: \(error)")

            return false
        }
    }


    private func send_email(email: String) async -> Bool {
        do {
            let request = SendEmailRequest(email: email)
            let response: SendEmailResponse = try await network.post(url: API.Auth.sendEmail, body: request)

            return response.status == "ok"
        } catch {
            AppLogger.network.error("Send email failed: \(error)")

            return false
        }
    }


    private func check_token() async {
        guard let token = keychain.readToken() else {
            AppLogger.auth.info("No token stored - login")
            nav.navigate(to: .enterEmail(email: ""))

            return
        }

        AppLogger.auth.info("Token found, validating locally")

        guard TokenValidator.isValid(token) else {
            AppLogger.auth.info("Token invalid/expired locally - delete and login")
            keychain.deleteToken()
            nav.navigate(to: .enterEmail(email: ""))

            return
        }

        AppLogger.auth.info("Local validation passed, checking with server")

        if await verify_token_with_server(token) {
            AppLogger.auth.info("Server confirmed token - home")
            nav.navigate(to: .home)
        } else {
            AppLogger.auth.info("Server rejected token - login")
            nav.navigate(to: .enterEmail(email: ""))
        }
    }


    private func verify_token_with_server(_ token: String) async -> Bool {
        do {
            let response: CheckTokenResponse = try await network.get(url: API.Auth.checkToken, token: token)

            return response.status == "ok"
        } catch {
            AppLogger.auth.error("Token check failed: \(error)")

            return false
        }
    }
}


private struct PingResponse: Decodable {
    let status: String
}


private struct SendEmailRequest: Encodable {
    let email: String
}


private struct SendEmailResponse: Decodable {
    let status: String
}


private struct SendOtpRequest: Encodable {
    let email: String
    let otp: String
}


private struct SendOtpResponse: Decodable {
    let status: String
    let token: String
}


private struct CheckTokenResponse: Decodable {
    let status: String
    let user: User

    struct User: Decodable {
        let id: String
        let email: String
        let type: String
    }
}
