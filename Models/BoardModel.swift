import Foundation

// All the spaceType should be on the board (Most are self-explanitory)
public enum SpaceType: String, Codable {
    case paycheck
    case smallDeal
    case bigDeal
    case expense
    case doodad       // "Fun/lifestyle" expenses. MVP: treat as expense (auto-apply).
    case market       // Global event card
    case jobLoss      // Skip N turns
    case payday       // Fast Track passive payout
    case dream
    case victory
}

// One Board Space
public struct BoardSpace: Codable, Equatable {
    public let id: String
    public let type: SpaceType
}

// A loop of board spaces
public struct BoardLoop: Codable, Equatable {
    public let spaces: [BoardSpace]
    public var count: Int { spaces.count }
}

// Full board spec, both rat Race and fast Track
public struct BoardSpec: Codable, Equatable {
    public let ratRace: BoardLoop
    public let fastTrack: BoardLoop
}

extension Card: Identifiable {}

