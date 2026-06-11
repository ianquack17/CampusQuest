import SwiftUI

struct QuestCardView: View {
    let quest: Quest
    let status: QuestStatus
    let distanceText: String

    var body: some View {
        HStack(spacing: 14) {
            QuestIconView(status: status, size: 64)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(quest.category.rawValue.uppercased())
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .foregroundStyle(statusColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.13), in: Capsule())

                    Spacer()

                    Text(status.title)
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(statusColor, in: Capsule())
                }

                Text(quest.title)
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(GameTheme.ink)

                Text(quest.description)
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    Label("\(quest.points) XP", systemImage: "bolt.fill")
                    Label(distanceText, systemImage: "location.fill")
                }
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [.white, statusColor.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 26, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(statusColor.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: statusColor.opacity(0.13), radius: 14, x: 0, y: 8)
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
