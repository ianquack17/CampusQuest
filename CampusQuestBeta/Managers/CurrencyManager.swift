import Foundation

/// Local wallet for Harbor Tokens. Kept separate so future rewards, shops, or backend sync
/// can use the same currency API without knowing about discoveries or quests.
final class CurrencyManager: ObservableObject {
    @Published private(set) var harborTokens: Int

    private let harborTokensKey = "harborTokens"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.harborTokens = userDefaults.integer(forKey: harborTokensKey)
    }

    func awardHarborTokens(_ amount: Int) {
        guard amount > 0 else { return }
        harborTokens += amount
        persist()
    }

    @discardableResult
    func spendHarborTokens(_ amount: Int) -> Bool {
        guard amount >= 0, harborTokens >= amount else { return false }
        harborTokens -= amount
        persist()
        return true
    }

    func resetBalance() {
        harborTokens = 0
        userDefaults.removeObject(forKey: harborTokensKey)
    }

    private func persist() {
        userDefaults.set(harborTokens, forKey: harborTokensKey)
    }
}
