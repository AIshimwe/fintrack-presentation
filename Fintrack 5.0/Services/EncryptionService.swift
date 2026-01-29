//
//  EncryptionService.swift
//  FinTrack 5.0
//
//  Provides AES-GCM encryption/decryption for local JSON payloads (backups, exports).
//

import Foundation
import CryptoKit

/// Encrypts and decrypts Data payloads using AES-GCM with symmetric keys stored in Keychain.
final class EncryptionService {
    static let shared = EncryptionService()
    
    private let keychain = KeychainService.shared
    private let keyIdentifier = "fintrack_local_encryption_key"
    private var cachedKey: SymmetricKey?
    
    private init() {}
    
    // MARK: - Public API
    
    func encrypt(_ data: Data) throws -> Data {
        let key = try loadOrCreateKey()
        let sealedBox = try AES.GCM.seal(data, using: key)
        let combined = sealedBox.combined ?? Data()
        guard !combined.isEmpty else { throw EncryptionError.encryptionFailed }
        return combined
    }
    
    func decrypt(_ data: Data) throws -> Data {
        let key = try loadOrCreateKey()
        let sealedBox = try AES.GCM.SealedBox(combined: data)
        return try AES.GCM.open(sealedBox, using: key)
    }
    
    // MARK: - Key Management
    
    private func loadOrCreateKey() throws -> SymmetricKey {
        if let cachedKey { return cachedKey }
        if let stored = try keychain.loadData(key: keyIdentifier) {
            let key = SymmetricKey(data: stored)
            cachedKey = key
            return key
        }
        let key = SymmetricKey(size: .bits256)
        let rawKey = key.withUnsafeBytes { Data(Array($0)) }
        try keychain.save(key: keyIdentifier, data: rawKey)
        cachedKey = key
        return key
    }
}

enum EncryptionError: Error {
    case encryptionFailed
}













