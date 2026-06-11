import Foundation

struct SurveyRewardEvent: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let tokensEarned: Int
    let xpEarned: Int
    let updatedTokenBalance: Int
}
