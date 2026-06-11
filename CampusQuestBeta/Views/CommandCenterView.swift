import SwiftUI

struct CommandCenterView: View {
    @ObservedObject var viewModel: QuestMapViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Command Center")
                        .font(.system(.title3, design: .rounded, weight: .black))
                        .foregroundStyle(GameTheme.ink)
                    Text("Local territory control prototype")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let selectedTeam = viewModel.selectedTeam {
                    Label(selectedTeam.rawValue, systemImage: selectedTeam.iconName)
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(selectedTeam.color, in: Capsule())
                } else {
                    Button("Choose Team") { viewModel.isTeamSelectionPresented = true }
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(GameTheme.lakerBlue, in: Capsule())
                }
            }

            VStack(spacing: 12) {
                ForEach(viewModel.districts) { district in
                    DistrictCardView(viewModel: viewModel, district: district)
                }
            }

            territoryEvents
        }
        .padding(16)
        .background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
    }

    private var territoryEvents: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Local Events")
                .font(.system(.headline, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)

            ForEach(viewModel.territoryEvents.prefix(4)) { event in
                HStack(spacing: 10) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .foregroundStyle(GameTheme.lakerBlue)
                    Text(event.message)
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(10)
                .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
}
