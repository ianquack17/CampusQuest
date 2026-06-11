import Foundation

struct TerritoryEvent: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let date: Date
}
