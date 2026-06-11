import Foundation

/// One-shot presentation model for the reward celebration shown after completing a quest.
/// Keeping this separate from Quest prevents completion UI state from leaking into quest data.
struct QuestRewardEvent: Identifiable, Equatable {
    let id = UUID()
    let questTitle: String
    let pointsEarned: Int
    let updatedTotalScore: Int
}
