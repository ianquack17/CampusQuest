import SwiftUI

struct DiscoveryDetailView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    let discovery: Discovery

    private var isUnlocked: Bool { viewModel.isUnlocked(discovery) }
    private var surveyState: SurveyState { viewModel.surveyState(for: discovery) }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(.white.opacity(0.45))
                .frame(width: 48, height: 5)
                .padding(.top, 10)
                .padding(.bottom, 16)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    header
                    statGrid
                    territoryPanel
                    surveyPanel
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
        }
        .background(
            LinearGradient(colors: [rarityColor.opacity(0.22), Color(red: 0.94, green: 0.97, blue: 1.0), .white], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        )
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
        .sheet(isPresented: $viewModel.isTeamSelectionPresented) {
            TeamSelectionView(viewModel: viewModel)
        }
        .overlay(alignment: .bottom) {
            if let event = viewModel.surveyRewardEvent, event.title == discovery.title {
                SurveyRewardToastView(event: event)
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                viewModel.surveyRewardEvent = nil
                            }
                        }
                    }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? rarityColor : .gray.opacity(0.65))
                    .frame(width: 112, height: 112)
                    .shadow(color: rarityColor.opacity(isUnlocked ? 0.28 : 0.08), radius: 20, x: 0, y: 10)
                Image(systemName: isUnlocked ? discovery.iconName : "lock.fill")
                    .font(.system(size: 48, weight: .black))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 7) {
                Text(isUnlocked ? discovery.category.rawValue.uppercased() : "UNDISCOVERED SIGNAL")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(rarityColor)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(rarityColor.opacity(0.12), in: Capsule())

                Text(isUnlocked ? discovery.title : "Unknown Location")
                    .font(.system(.title2, design: .rounded, weight: .black))
                    .foregroundStyle(GameTheme.ink)
                    .multilineTextAlignment(.center)

                Text(isUnlocked ? discovery.description : "Move within the discovery radius to reveal this campus collectible. After that, you can revisit and survey it for Harbor Tokens.")
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var statGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            DetailTile(icon: "sparkles", title: "Rarity", value: isUnlocked ? discovery.rarity.rawValue : "Hidden", color: rarityColor)
            DetailTile(icon: "location.fill", title: "Distance", value: viewModel.distanceText(for: discovery), color: GameTheme.questBlue)
            DetailTile(icon: "anchor.fill", title: "Survey", value: "\(viewModel.surveyTokenReward(for: discovery)) Tokens", color: GameTheme.lakerGold)
            DetailTile(icon: "flag.2.crossed.fill", title: "District", value: viewModel.district(for: discovery)?.name ?? "Unmapped", color: controllingTeam?.color ?? GameTheme.lakerBlue)
            DetailTile(icon: "checkmark.seal.fill", title: "Status", value: isUnlocked ? "Discovered" : "Locked", color: isUnlocked ? GameTheme.questGreen : .gray)
            DetailTile(icon: "plus.forwardslash.minus", title: "Influence", value: "+\(viewModel.surveyInfluenceReward)", color: controllingTeam?.color ?? GameTheme.questOrange)
        }
    }


    private var territoryPanel: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Text("Territory")
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(GameTheme.ink)
                Spacer()
                if let controllingTeam {
                    Label(controllingTeam.rawValue, systemImage: controllingTeam.iconName)
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(controllingTeam.color, in: Capsule())
                } else {
                    Text("Unclaimed")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(.gray, in: Capsule())
                }
            }

            Text(territoryMessage)
                .font(.system(.caption, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke((controllingTeam?.color ?? .gray).opacity(0.18), lineWidth: 1))
    }

    private var surveyPanel: some View {
        VStack(spacing: 13) {
            Text(surveyMessage)
                .font(.system(.callout, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if isUnlocked && surveyState.canSurvey {
                Button {
                    viewModel.surveySelectedDiscovery()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "binoculars.fill")
                        Text("Survey Location")
                    }
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(GameTheme.heroGradient, in: Capsule())
                    .shadow(color: GameTheme.lakerBlue.opacity(0.28), radius: 16, x: 0, y: 8)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(rarityColor.opacity(0.18), lineWidth: 1))
    }

    private var surveyMessage: String {
        guard isUnlocked else { return "This location will become surveyable after it is discovered automatically." }
        guard surveyState.isInRange else { return "Move within \(Int(viewModel.surveyInteractionRadius)) meters to survey this location." }
        guard surveyState.cooldownRemaining <= 0 else { return "Survey cooldown: \(cooldownText(surveyState.cooldownRemaining)) remaining." }
        if viewModel.selectedTeam == nil {
            return "Choose a team to survey this location and claim territory influence."
        }
        return "Survey this location to earn Harbor Tokens and +\(viewModel.surveyInfluenceReward) influence for your team."
    }

    private var territoryMessage: String {
        guard let district = viewModel.district(for: discovery) else { return "This location is not assigned to a district yet." }
        let playerInfluence = viewModel.playerTeamInfluence(in: district)
        if let selectedTeam = viewModel.selectedTeam {
            return "\(district.name): \(selectedTeam.rawValue) has \(playerInfluence) influence here. Surveying adds +\(viewModel.surveyInfluenceReward)."
        }
        return "\(district.name): select a team to start contributing influence."
    }

    private var controllingTeam: Team? {
        guard let district = viewModel.district(for: discovery) else { return nil }
        return viewModel.controllingTeam(for: district)
    }

    private func cooldownText(_ interval: TimeInterval) -> String {
        let totalMinutes = Int(interval / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(max(minutes, 1))m"
    }

    private var rarityColor: Color {
        switch discovery.rarity {
        case .common: return GameTheme.questGreen
        case .rare: return GameTheme.questBlue
        case .epic: return Color(red: 0.56, green: 0.25, blue: 0.95)
        case .legendary: return GameTheme.lakerGold
        }
    }
}

private struct DetailTile: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon).font(.headline).foregroundStyle(color)
            Text(title.uppercased()).font(.system(size: 9, weight: .black, design: .rounded)).foregroundStyle(.secondary)
            Text(value).font(.system(.subheadline, design: .rounded, weight: .black)).foregroundStyle(GameTheme.ink).lineLimit(1).minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity)
        .padding(13)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: color.opacity(0.12), radius: 10, x: 0, y: 6)
    }
}
