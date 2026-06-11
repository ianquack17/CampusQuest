import SwiftUI

enum DiscoveryLogFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case open = "Open"
    case complete = "Complete"

    var id: String { rawValue }
}

struct DiscoveryLogView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    let title: String
    let initialFilter: DiscoveryLogFilter

    @Environment(\.dismiss) private var dismiss
    @State private var filter: DiscoveryLogFilter

    init(viewModel: QuestMapViewModel, title: String = "Discovery Log", initialFilter: DiscoveryLogFilter = .all) {
        self.viewModel = viewModel
        self.title = title
        self.initialFilter = initialFilter
        _filter = State(initialValue: initialFilter)
    }

    private var filteredQuests: [Quest] {
        switch filter {
        case .all:
            return viewModel.quests
        case .open:
            return viewModel.quests.filter { !viewModel.isCompleted($0) }
        case .complete:
            return viewModel.quests.filter { viewModel.isCompleted($0) }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.90, green: 0.96, blue: 1.0), Color(red: 1.0, green: 0.98, blue: 0.90)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        progressHero
                        filterBar

                        LazyVStack(spacing: 13) {
                            ForEach(filteredQuests) { quest in
                                QuestCardView(
                                    quest: quest,
                                    status: viewModel.status(for: quest),
                                    distanceText: viewModel.distanceText(for: quest)
                                )
                            }
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle(title)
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
                    Text("Campus Collection")
                        .font(.system(.title2, design: .rounded, weight: .black))
                    Text("\(viewModel.completedQuestCount) of \(viewModel.progressSummary.total) discoveries logged")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(.white.opacity(0.78))
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.22), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: viewModel.progressSummary.completionPercentage)
                        .stroke(GameTheme.lakerGold, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(viewModel.progressSummary.percentageText)
                        .font(.system(.headline, design: .rounded, weight: .black))
                }
                .frame(width: 68, height: 68)
            }

            HStack(spacing: 10) {
                DiscoveryMetric(title: "Done", value: "\(viewModel.completedQuestCount)")
                DiscoveryMetric(title: "Open", value: "\(viewModel.remainingQuestCount)")
                DiscoveryMetric(title: "Found", value: "\(viewModel.discoveredQuestCount)")
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(GameTheme.heroGradient, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: GameTheme.lakerBlue.opacity(0.3), radius: 22, x: 0, y: 12)
    }

    private var filterBar: some View {
        HStack(spacing: 8) {
            ForEach(DiscoveryLogFilter.allCases) { option in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        filter = option
                    }
                } label: {
                    Text(option.rawValue)
                        .font(.system(.subheadline, design: .rounded, weight: .black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .foregroundStyle(filter == option ? .white : GameTheme.lakerBlue)
                        .background(filter == option ? GameTheme.lakerBlue : .white, in: Capsule())
                }
            }
        }
        .padding(6)
        .background(.white.opacity(0.74), in: Capsule())
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
    }
}

private struct DiscoveryMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.headline, design: .rounded, weight: .black))
            Text(title.uppercased())
                .font(.system(size: 9, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.74))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
