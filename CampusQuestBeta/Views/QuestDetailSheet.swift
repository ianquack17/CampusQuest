import SwiftUI

struct QuestDetailSheet: View {
    @ObservedObject var viewModel: QuestMapViewModel
    let quest: Quest

    private var status: QuestStatus { viewModel.status(for: quest) }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(.white.opacity(0.45))
                .frame(width: 48, height: 5)
                .padding(.top, 10)
                .padding(.bottom, 16)

            VStack(spacing: 18) {
                header
                statRow
                statusPanel
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(
            ZStack {
                LinearGradient(
                    colors: [statusColor.opacity(0.2), Color(red: 0.94, green: 0.97, blue: 1.0), .white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Circle()
                    .fill(statusColor.opacity(0.14))
                    .frame(width: 260, height: 260)
                    .blur(radius: 28)
                    .offset(x: 120, y: -170)
            }
            .ignoresSafeArea()
        )
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    private var header: some View {
        VStack(spacing: 12) {
            QuestIconView(status: status, size: 112)

            VStack(spacing: 7) {
                Label(quest.category.rawValue.uppercased(), systemImage: quest.category.iconName)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(statusColor.opacity(0.12), in: Capsule())

                Text(quest.title)
                    .font(.system(.title2, design: .rounded, weight: .black))
                    .foregroundStyle(GameTheme.ink)
                    .multilineTextAlignment(.center)

                Text(quest.description)
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            DetailChip(icon: "bolt.fill", title: "Reward", value: "\(quest.points) XP", color: GameTheme.lakerGold)
            DetailChip(icon: "location.fill", title: "Distance", value: viewModel.distanceText(for: quest), color: GameTheme.questBlue)
            DetailChip(icon: "flag.checkered", title: "Status", value: status.title, color: statusColor)
        }
    }

    private var statusPanel: some View {
        VStack(spacing: 14) {
            Text(statusMessage)
                .font(.system(.callout, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if viewModel.canComplete(quest) {
                Button {
                    viewModel.completeSelectedQuest()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")
                        Text("Complete Quest")
                    }
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(GameTheme.rewardGradient, in: Capsule())
                    .shadow(color: GameTheme.questOrange.opacity(0.32), radius: 16, x: 0, y: 8)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(statusColor.opacity(0.18), lineWidth: 1)
        )
    }

    private var statusMessage: String {
        switch status {
        case .undiscovered:
            return "A campus signal is hidden here. Get closer to reveal the quest."
        case .discovered:
            return "Quest discovered. Move within \(Int(quest.completionRadius)) meters to claim it."
        case .available:
            return "You are in range. Drop anchor and claim your reward."
        case .completed:
            return "Completed and saved to your Discovery Log."
        }
    }

    private var statusColor: Color {
        switch status {
        case .undiscovered: return .gray
        case .discovered: return GameTheme.questBlue
        case .available: return GameTheme.questOrange
        case .completed: return GameTheme.questGreen
        }
    }
}

private struct DetailChip: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(color)
            Text(title.uppercased())
                .font(.system(size: 8, weight: .black, design: .rounded))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundStyle(GameTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.62)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: color.opacity(0.13), radius: 10, x: 0, y: 6)
    }
}
