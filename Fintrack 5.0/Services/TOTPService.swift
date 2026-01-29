//
//  TOTPService.swift
//  FinTrack
//
//  Minimal RFC 6238 TOTP implementation using HMAC-SHA1.
//

import Foundation
import CryptoKit

final class TOTPService {
    static let shared = TOTPService()
    private init() {}

    func generateTOTP(secretBase32: String, time: Date = Date(), digits: Int = 6, period: Int = 30) -> String? {
        guard let keyData = base32Decode(secretBase32) else { return nil }
        let counter = UInt64(floor(time.timeIntervalSince1970 / Double(period)))
        var bigEndianCounter = counter.bigEndian
        let counterData = Data(bytes: &bigEndianCounter, count: MemoryLayout<UInt64>.size)

        let hmac = HMAC<Insecure.SHA1>.authenticationCode(for: counterData, using: SymmetricKey(data: keyData))
        let hash = Data(hmac)

        guard let offset = hash.last.map({ Int($0 & 0x0f) }), hash.count >= offset + 4 else { return nil }
        let truncatedHash = hash.subdata(in: offset..<(offset + 4))
        var number = UInt32(bigEndian: truncatedHash.withUnsafeBytes { $0.load(as: UInt32.self) })
        number &= 0x7fffffff
        let otp = number % UInt32(pow(10, Float(digits)))
        return String(format: "%0*u", digits, otp)
    }

    func verifyTOTP(secretBase32: String, code: String, time: Date = Date(), digits: Int = 6, period: Int = 30, allowedDriftSteps: Int = 1) -> Bool {
        let stepsToCheck = (-allowedDriftSteps...allowedDriftSteps)
        for step in stepsToCheck {
            let t = time.addingTimeInterval(Double(step * period))
            if generateTOTP(secretBase32: secretBase32, time: t, digits: digits, period: period) == code {
                return true
            }
        }
        return false
    }

    func generateSecret(bytes: Int = 20) -> String {
        var data = Data(count: bytes)
        _ = data.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, bytes, $0.baseAddress!) }
        return base32Encode(data)
    }

    // MARK: - Base32 Crockford/RFC4648
    private let base32Alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")

    private func base32Encode(_ data: Data) -> String {
        var output = ""
        var buffer = 0
        var bitsLeft = 0
        for byte in data {
            buffer = (buffer << 8) | Int(byte)
            bitsLeft += 8
            while bitsLeft >= 5 {
                let index = (buffer >> (bitsLeft - 5)) & 0x1f
                output.append(base32Alphabet[index])
                bitsLeft -= 5
            }
        }
        if bitsLeft > 0 {
            let index = (buffer << (5 - bitsLeft)) & 0x1f
            output.append(base32Alphabet[index])
        }
        return output
    }

    private func base32Decode(_ string: String) -> Data? {
        let cleaned = string.replacingOccurrences(of: "=", with: "").uppercased()
        let map: [Character: Int] = Dictionary(uniqueKeysWithValues: base32Alphabet.enumerated().map { ($0.element, $0.offset) })
        var buffer = 0
        var bitsLeft = 0
        var data = Data()
        for c in cleaned {
            guard let val = map[c] else { return nil }
            buffer = (buffer << 5) | val
            bitsLeft += 5
            if bitsLeft >= 8 {
                let byte = UInt8((buffer >> (bitsLeft - 8)) & 0xff)
                data.append(byte)
                bitsLeft -= 8
            }
        }
        return data
    }
}

























