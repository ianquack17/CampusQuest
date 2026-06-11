import SwiftUI

struct DistrictCardView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    let district: District

    private var controllingTeam: Team? { viewModel.controllingTeam(for: district) }
    private var totals: [Team: Int] { viewModel.influenceTotals(for: district) }
    private var explorationProgress: DistrictExplorationProgress? { viewModel.explorationProgress(for: district) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(district.name)
                        .font(.system(.headline, design: .rounded, weight: .black))
                        .foregroundStyle(GameTheme.ink)
                    Text(controllingTeam?.rawValue ?? "Unclaimed")
                        .font(.system(.caption, design: .rounded, weight: .black))
                        .foregroundStyle(controllingTeam?.color ?? .gray)
                }
                Spacer()
                if let controllingTeam {
                    Image(systemName: controllingTeam.iconName)
                        .font(.title3)
                        .foregroundStyle(controllingTeam.color)
                }
            }

            Text(district.description)
                .font(.system(.caption, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)

            if let explorationProgress {
                explorationRow(explorationProgress)
            }

            VStack(spacing: 9) {
                ForEach(Team.allCases) { team in
                    influenceRow(team)
                }
            }
        }
        .padding(16)
        .background(.white.opacity(0.93), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke((controllingTeam?.color ?? .gray).opacity(0.15), lineWidth: 1))
        .shadow(color: .black.opacity(0.07), radius: 12, x: 0, y: 8)
    }

    private func explorationRow(_ progress: DistrictExplorationProgress) -> some View {
        VStack(spacing: 5) {
            HStack {
                Label("Explored", systemImage: "map.fill")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(GameTheme.questGreen)
                Spacer()
                Text("\(progress.discoveredTiles)/\(progress.totalTiles) • \(progress.percentageText)")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(GameTheme.questGreen.opacity(0.12))
                    Capsule()
                        .fill(GameTheme.questGreen)
                        .frame(width: max(6, proxy.size.width * progress.completionPercentage))
                }
            }
            .frame(height: 7)
        }
        .padding(10)
        .background(GameTheme.questGreen.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func influenceRow(_ team: Team) -> some View {
        let influence = totals[team] ?? 0
        let percent = viewModel.controlPercent(for: team, in: district)

        return VStack(spacing: 4) {
            HStack {
                Label(team.rawValue, systemImage: team.iconName)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(team.color)
                Spacer()
                Text("\(influence)")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(team.color.opacity(0.12))
                    Capsule().fill(team.color).frame(width: max(6, proxy.size.width * percent))
                }
            }
            .frame(height: 7)
        }
    }
}
