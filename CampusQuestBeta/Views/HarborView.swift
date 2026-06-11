import SwiftUI

struct HarborView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    @ObservedObject private var harborManager: HarborManager
    @Environment(\.dismiss) private var dismiss

    init(viewModel: QuestMapViewModel) {
        self.viewModel = viewModel
        self.harborManager = viewModel.harborManager
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.88, green: 0.96, blue: 1.0), Color(red: 1.0, green: 0.97, blue: 0.86)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        harborHero
                        CosmeticShopView(viewModel: viewModel)
                        placeholderSection(title: "Daily Quests", icon: "calendar.badge.clock", text: "Daily Harbor routes will appear here later.")
                        CommandCenterView(viewModel: viewModel)
                    }
                    .padding(18)
                }
            }
            .navigationTitle("The Harbor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .black))
                }
            }
            .sheet(isPresented: $viewModel.isTeamSelectionPresented) {
                TeamSelectionView(viewModel: viewModel)
            }
            .overlay(alignment: .bottom) {
                if let feedback = harborManager.feedbackMessage {
                    HarborFeedbackToast(message: feedback)
                        .padding(.bottom, 18)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                harborManager.feedbackMessage = nil
                            }
                        }
                }
            }
        }
    }

    private var harborHero: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(GameTheme.heroGradient).frame(width: 72, height: 72)
                    Image(systemName: "anchor.fill").font(.system(size: 34, weight: .black)).foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(viewModel.harborLocation.title)
                        .font(.system(.title2, design: .rounded, weight: .black))
                    Text(viewModel.harborLocation.description)
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.white.opacity(0.78))
                }
            }

            HStack(spacing: 10) {
                HarborMetric(title: "Tokens", value: "\(viewModel.harborTokens)", icon: "anchor.fill")
                HarborMetric(title: "Vessel", value: harborManager.selectedCosmetic.rawValue, icon: harborManager.selectedCosmetic.iconName)
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(GameTheme.heroGradient, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: GameTheme.lakerBlue.opacity(0.3), radius: 22, x: 0, y: 12)
    }

    private func placeholderSection(title: String, icon: String, text: String) -> some View {
        HStack(spacing: 13) {
            ZStack {
                Circle().fill(GameTheme.lakerBlue.opacity(0.12)).frame(width: 48, height: 48)
                Image(systemName: icon).font(.system(size: 20, weight: .black)).foregroundStyle(GameTheme.lakerBlue)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(.headline, design: .rounded, weight: .black)).foregroundStyle(GameTheme.ink)
                Text(text).font(.system(.caption, design: .rounded, weight: .bold)).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
    }
}

private struct HarborMetric: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.headline)
            VStack(alignment: .leading, spacing: 2) {
                Text(title.uppercased()).font(.system(size: 9, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.7))
                Text(value).font(.system(.subheadline, design: .rounded, weight: .black)).lineLimit(1).minimumScaleFactor(0.65)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct HarborFeedbackToast: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(.headline, design: .rounded, weight: .black))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(GameTheme.lakerBlue.opacity(0.94), in: Capsule())
            .shadow(color: .black.opacity(0.2), radius: 14, x: 0, y: 8)
    }
}
