// ./FinanceTracker/FinanceTracker/Modules/AuthModule/EmailValidator.swift

import Foundation



final class EmailValidator {
    static func isValidFormat(_ email: String) -> Bool {
        let regex = /^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$/

        return email.wholeMatch(of: regex) != nil
    }


    static func isValid(_ email: String) -> Bool {
        isValidFormat(email)
    }
}
