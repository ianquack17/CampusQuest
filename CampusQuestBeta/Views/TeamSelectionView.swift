import SwiftUI

struct TeamSelectionView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.88, green: 0.95, blue: 1.0), Color(red: 1.0, green: 0.97, blue: 0.88)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Text("Choose Your Crew")
                            .font(.system(.largeTitle, design: .rounded, weight: .black))
                            .foregroundStyle(GameTheme.ink)
                        Text("Your surveys will help this team control campus districts. You can change this later in the prototype.")
                            .font(.system(.body, design: .rounded, weight: .bold))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 18)

                    ForEach(Team.allCases) { team in
                        Button {
                            viewModel.selectTeam(team)
                            dismiss()
                        } label: {
                            HStack(spacing: 15) {
                                ZStack {
                                    Circle().fill(team.color).frame(width: 62, height: 62)
                                    Image(systemName: team.iconName).font(.system(size: 27, weight: .black)).foregroundStyle(.white)
                                }
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(team.rawValue)
                                        .font(.system(.title3, design: .rounded, weight: .black))
                                        .foregroundStyle(GameTheme.ink)
                                    Text(team.motto)
                                        .font(.system(.caption, design: .rounded, weight: .bold))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(team.color)
                            }
                            .padding(16)
                            .background(.white.opacity(0.94), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(team.color.opacity(0.18), lineWidth: 1))
                            .shadow(color: team.color.opacity(0.12), radius: 14, x: 0, y: 8)
                        }
                    }
                }
                .padding(18)
            }
        }
    }
}
