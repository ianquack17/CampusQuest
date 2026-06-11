import SwiftUI

struct ExplorationView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.88, green: 0.96, blue: 1.0), Color(red: 0.96, green: 1.0, blue: 0.90)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        hero
                        districtProgress
                        recentTiles
                        achievements
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .black))
                }
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Campus Map")
                        .font(.system(.title2, design: .rounded, weight: .black))
                    Text("\(viewModel.explorationProgressSummary.discoveredTiles) of \(viewModel.explorationProgressSummary.totalTiles) tiles revealed")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                ZStack {
                    Circle().stroke(.white.opacity(0.22), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: viewModel.explorationProgressSummary.completionPercentage)
                        .stroke(GameTheme.lakerGold, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(viewModel.explorationProgressSummary.percentageText)
                        .font(.system(.headline, design: .rounded, weight: .black))
                }
                .frame(width: 72, height: 72)
            }

            HStack(spacing: 10) {
                ExplorationMetric(title: "Found", value: "\(viewModel.explorationProgressSummary.discoveredTiles)", icon: "map.fill")
                ExplorationMetric(title: "Left", value: "\(viewModel.explorationProgressSummary.remainingTiles)", icon: "questionmark.diamond.fill")
                ExplorationMetric(title: "XP", value: "\(viewModel.explorationProgressSummary.totalXP)", icon: "sparkles")
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(GameTheme.heroGradient, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: GameTheme.lakerBlue.opacity(0.3), radius: 22, x: 0, y: 12)
    }

    private var districtProgress: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("District Exploration")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)

            ForEach(viewModel.districtExplorationProgress()) { progress in
                VStack(spacing: 7) {
                    HStack {
                        Text(progress.district.name)
                            .font(.system(.subheadline, design: .rounded, weight: .black))
                            .foregroundStyle(GameTheme.ink)
                        Spacer()
                        Text("\(progress.discoveredTiles)/\(progress.totalTiles) • \(progress.percentageText)")
                            .font(.system(.caption, design: .rounded, weight: .black))
                            .foregroundStyle(.secondary)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(GameTheme.lakerBlue.opacity(0.12))
                            Capsule()
                                .fill(GameTheme.questGreen)
                                .frame(width: max(8, proxy.size.width * progress.completionPercentage))
                        }
                    }
                    .frame(height: 9)
                }
                .padding(13)
                .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
        }
        .padding(16)
        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var recentTiles: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Tiles")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)

            if viewModel.explorationRecentEvents.isEmpty {
                Text("Walk around campus to start revealing the map.")
                    .font(.system(.callout, design: .rounded, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            } else {
                ForEach(viewModel.explorationRecentEvents) { event in
                    HStack(spacing: 11) {
                        Image(systemName: event.districtCompleted ? "flag.checkered" : "map")
                            .foregroundStyle(GameTheme.lakerBlue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.districtName)
                                .font(.system(.subheadline, design: .rounded, weight: .black))
                                .foregroundStyle(GameTheme.ink)
                            Text("+\(event.xpEarned) XP • Campus \(event.updatedPercentageText)")
                                .font(.system(.caption, design: .rounded, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var achievements: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Achievements")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)

            ForEach(viewModel.achievements) { achievement in
                let isUnlocked = viewModel.isAchievementUnlocked(achievement)
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(isUnlocked ? GameTheme.lakerGold : .gray.opacity(0.18))
                            .frame(width: 46, height: 46)
                        Image(systemName: achievement.iconName)
                            .foregroundStyle(isUnlocked ? .white : .gray)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(achievement.title)
                            .font(.system(.subheadline, design: .rounded, weight: .black))
                            .foregroundStyle(GameTheme.ink)
                        Text(achievement.description)
                            .font(.system(.caption, design: .rounded, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(isUnlocked ? "Unlocked" : "Locked")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(isUnlocked ? GameTheme.questGreen : .secondary)
                }
                .padding(14)
                .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
        }
        .padding(16)
        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

private struct ExplorationMetric: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
            VStack(alignment: .leading, spacing: 2) {
                Text(title.uppercased())
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                Text(value)
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
