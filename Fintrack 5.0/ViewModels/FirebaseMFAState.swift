import Foundation
#if canImport(FirebaseAuth)
import FirebaseAuth

/// Lightweight wrapper for Firebase phone-based MFA state used by `AuthViewModel`.
struct FirebaseMFAState {
    let resolver: MultiFactorResolver
    let hints: [MultiFactorInfo]
    var selectedHintIndex: Int
    
    var selectedHint: MultiFactorInfo? {
        guard hints.indices.contains(selectedHintIndex) else { return hints.first }
        return hints[selectedHintIndex]
    }
}
#endif


