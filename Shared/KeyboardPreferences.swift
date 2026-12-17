import Foundation
import Security

enum KeyboardPreferences {
    // Both targets use the same default keychain access group. Absence means on.
    private static let disabledFlag: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "works.tvr.morsecode.preferences",
        kSecAttrAccount as String: "hapticsDisabled"
    ]

    static var hapticsEnabled: Bool {
        SecItemCopyMatching(disabledFlag as CFDictionary, nil) == errSecItemNotFound
    }

    static func setHaptics(_ enabled: Bool) -> Bool {
        if enabled {
            let status = SecItemDelete(disabledFlag as CFDictionary)
            return status == errSecSuccess || status == errSecItemNotFound
        }
        var item = disabledFlag
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        item[kSecValueData as String] = Data([1])
        let status = SecItemAdd(item as CFDictionary, nil)
        return status == errSecSuccess || status == errSecDuplicateItem
    }
}
