import SwiftUI

struct DiscoveryCollectionView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: DiscoveryCategory?

    private var filteredDiscoveries: [Discovery] {
        guard let selectedCategory else { return viewModel.discoveries }
        return viewModel.discoveries.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.90, green: 0.96, blue: 1.0), Color(red: 1.0, green: 0.98, blue: 0.90)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        progressHero
                        categoryFilter

                        LazyVStack(spacing: 13) {
                            ForEach(filteredDiscoveries) { discovery in
                                DiscoveryCardView(
                                    discovery: discovery,
                                    isUnlocked: viewModel.isUnlocked(discovery),
                                    distanceText: viewModel.distanceText(for: discovery)
                                )
                            }
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Discoveries")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .black))
                }
            }
        }
    }

    private var progressHero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Campus Discoveries")
                        .font(.system(.title2, design: .rounded, weight: .black))
                    Text("\(viewModel.discoveryProgressSummary.unlocked) of \(viewModel.discoveryProgressSummary.total) collectibles found")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                ZStack {
                    Circle().stroke(.white.opacity(0.22), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: viewModel.discoveryProgressSummary.completionPercentage)
                        .stroke(GameTheme.lakerGold, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(viewModel.discoveryProgressSummary.percentageText)
                        .font(.system(.headline, design: .rounded, weight: .black))
                }
                .frame(width: 68, height: 68)
            }

            HStack(spacing: 10) {
                DiscoveryMetricPill(title: "Found", value: "\(viewModel.discoveryProgressSummary.unlocked)")
                DiscoveryMetricPill(title: "Left", value: "\(viewModel.discoveryProgressSummary.remaining)")
                DiscoveryMetricPill(title: "XP", value: "\(viewModel.discoveryProgressSummary.totalXP)")
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(GameTheme.heroGradient, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: GameTheme.lakerBlue.opacity(0.3), radius: 22, x: 0, y: 12)
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryButton(title: "All", category: nil)
                ForEach(DiscoveryCategory.allCases) { category in
                    categoryButton(title: category.rawValue, category: category)
                }
            }
            .padding(6)
        }
        .background(.white.opacity(0.74), in: Capsule())
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
    }

    private func categoryButton(title: String, category: DiscoveryCategory?) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selectedCategory = category
            }
        } label: {
            Text(title)
                .font(.system(.subheadline, design: .rounded, weight: .black))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .foregroundStyle(selectedCategory == category ? .white : GameTheme.lakerBlue)
                .background(selectedCategory == category ? GameTheme.lakerBlue : .white, in: Capsule())
        }
    }
}

private struct DiscoveryMetricPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.system(.headline, design: .rounded, weight: .black))
            Text(title.uppercased()).font(.system(size: 9, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.74))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
