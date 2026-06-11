import SwiftUI

struct ExplorationDiscoveryToastView: View {
    let event: ExplorationDiscoveryEvent

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(GameTheme.questGreen)
                    .frame(width: 48, height: 48)
                Image(systemName: event.districtCompleted ? "flag.checkered.circle.fill" : "map.fill")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(event.districtCompleted ? "District Fully Charted" : "New Tile Discovered")
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                Text("\(event.districtName) • +\(event.xpEarned) XP • \(event.updatedPercentageText) explored")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(.white.opacity(0.78))
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(GameTheme.lakerBlue.opacity(0.94), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.22), lineWidth: 1))
        .shadow(color: GameTheme.lakerBlue.opacity(0.28), radius: 18, x: 0, y: 10)
        .padding(.horizontal, 16)
    }
}
