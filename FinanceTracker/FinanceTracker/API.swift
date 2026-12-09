// ./FinanceTracker/FinanceTracker/API.swift

import Foundation



enum API {
    static let baseURL = "http://127.0.0.1:8000"

    enum Default {
        static let ping = "\(baseURL)/health"
    }

    enum Auth {
        static let checkToken = "\(baseURL)/check_token"
        static let sendEmail = "\(baseURL)/request_email_otp"
        static let checkOtp = "\(baseURL)/check_email_otp"
        static let deleteAccount = "\(baseURL)/delete_account"
        static let logout = "\(baseURL)/logout"
    }

    enum Sync {
        static let hashes = "\(baseURL)/sync/hashes"
        static let upload = "\(baseURL)/sync/upload"
        static let download = "\(baseURL)/sync/download"
    }
}
