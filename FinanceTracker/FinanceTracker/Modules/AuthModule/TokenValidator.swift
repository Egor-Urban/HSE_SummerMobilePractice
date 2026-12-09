// ./FinanceTracker/FinanceTracker/Modules/AuthModule/TokenValidator.swift

import Foundation



final class TokenValidator {
    static func isValidFormat(_ token: String) -> Bool {
        token.split(separator: ".").count == 3
    }


    static func isExpired(_ token: String) -> Bool {
        guard let payload = decode_payload(token),
            let exp = payload["exp"] as? TimeInterval
        else {
            return true
        }

        return Date() >= Date(timeIntervalSince1970: exp)
    }


    static func isValid(_ token: String) -> Bool {
        isValidFormat(token) && !isExpired(token)
    }


    private static func decode_payload(_ token: String) -> [String: Any]? {
        let parts = token.split(separator: ".")
        guard parts.count == 3 else {
            return nil
        }
        guard let data = base64_url_decode(String(parts[1])) else {
            return nil
        }

        return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }


    private static func base64_url_decode(_ value: String) -> Data? {
        var base64 =
            value
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }

        return Data(base64Encoded: base64)
    }
}
