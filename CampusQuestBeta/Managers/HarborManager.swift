import Foundation

/// Local-only Harbor shop state. This is where future Harbor features can plug in without
/// mixing shop ownership with currency accounting or discovery unlocks.
final class HarborManager: ObservableObject {
    @Published private(set) var purchasedCosmetics: Set<HarborCosmetic>
    @Published private(set) var selectedCosmetic: HarborCosmetic
    @Published var feedbackMessage: String?

    let harborLocation = HarborLocation.kirkhof

    private let purchasedCosmeticsKey = "purchasedHarborCosmetics"
    private let selectedCosmeticKey = "selectedHarborCosmetic"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        let savedCosmetics = userDefaults.stringArray(forKey: purchasedCosmeticsKey) ?? []
        var purchased = Set(savedCosmetics.compactMap(HarborCosmetic.init(rawValue:)))
        purchased.insert(.starterCanoe)
        self.purchasedCosmetics = purchased
        self.selectedCosmetic = HarborCosmetic(rawValue: userDefaults.string(forKey: selectedCosmeticKey) ?? "") ?? .starterCanoe
    }

    func isPurchased(_ cosmetic: HarborCosmetic) -> Bool {
        purchasedCosmetics.contains(cosmetic)
    }

    @discardableResult
    func purchase(_ cosmetic: HarborCosmetic, currencyManager: CurrencyManager) -> Bool {
        guard !isPurchased(cosmetic) else {
            feedbackMessage = "Already owned"
            return false
        }

        guard currencyManager.spendHarborTokens(cosmetic.cost) else {
            feedbackMessage = "Not enough Harbor Tokens"
            return false
        }

        purchasedCosmetics.insert(cosmetic)
        persistPurchasedCosmetics()
        feedbackMessage = "Purchased \(cosmetic.rawValue)"
        return true
    }

    func select(_ cosmetic: HarborCosmetic) {
        guard isPurchased(cosmetic) else { return }
        selectedCosmetic = cosmetic
        userDefaults.set(cosmetic.rawValue, forKey: selectedCosmeticKey)
        feedbackMessage = "Selected \(cosmetic.rawValue)"
    }

    func resetProgress() {
        purchasedCosmetics = [.starterCanoe]
        selectedCosmetic = .starterCanoe
        feedbackMessage = nil
        userDefaults.removeObject(forKey: purchasedCosmeticsKey)
        userDefaults.removeObject(forKey: selectedCosmeticKey)
    }

    private func persistPurchasedCosmetics() {
        userDefaults.set(purchasedCosmetics.map(\.rawValue), forKey: purchasedCosmeticsKey)
    }
}
