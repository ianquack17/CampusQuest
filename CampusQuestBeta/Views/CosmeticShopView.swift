import SwiftUI

struct CosmeticShopView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    @ObservedObject private var harborManager: HarborManager

    init(viewModel: QuestMapViewModel) {
        self.viewModel = viewModel
        self.harborManager = viewModel.harborManager
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Boat Cosmetics")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)

            ForEach(HarborCosmetic.allCases) { cosmetic in
                cosmeticRow(cosmetic)
            }
        }
        .padding(16)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
    }

    private func cosmeticRow(_ cosmetic: HarborCosmetic) -> some View {
        let owned = harborManager.isPurchased(cosmetic)
        let selected = harborManager.selectedCosmetic == cosmetic

        return HStack(spacing: 13) {
            ZStack {
                Circle()
                    .fill(selected ? AnyShapeStyle(GameTheme.rewardGradient) : AnyShapeStyle(GameTheme.lakerBlue.opacity(0.12)))
                    .frame(width: 52, height: 52)
                Image(systemName: cosmetic.iconName)
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(selected ? .white : GameTheme.lakerBlue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(cosmetic.rawValue)
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(GameTheme.ink)
                Text(cosmetic.flavorText)
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Button {
                if owned {
                    viewModel.selectCosmetic(cosmetic)
                } else {
                    viewModel.purchaseCosmetic(cosmetic)
                }
            } label: {
                Text(buttonTitle(for: cosmetic, owned: owned, selected: selected))
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(buttonColor(owned: owned, selected: selected), in: Capsule())
            }
            .disabled(selected)
        }
        .padding(12)
        .background(selected ? GameTheme.lakerGold.opacity(0.13) : Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(selected ? GameTheme.lakerGold.opacity(0.45) : .gray.opacity(0.12), lineWidth: 1))
    }

    private func buttonTitle(for cosmetic: HarborCosmetic, owned: Bool, selected: Bool) -> String {
        if selected { return "Equipped" }
        if owned { return "Equip" }
        return cosmetic.cost == 0 ? "Free" : "\(cosmetic.cost)"
    }

    private func buttonColor(owned: Bool, selected: Bool) -> Color {
        if selected { return GameTheme.questGreen }
        if owned { return GameTheme.questBlue }
        return GameTheme.lakerBlue
    }
}
