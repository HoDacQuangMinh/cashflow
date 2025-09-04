import Foundation

// Determine RNG using SplitMix64 (though it is the same seed rn for easier debugging)
public struct SplitMix64 {
    private var state: UInt64
    public init(seed: UInt64) { self.state = seed }

    public mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    public mutating func nextInt(_ range: ClosedRange<Int>) -> Int {
        precondition(range.lowerBound <= range.upperBound)
        let span = UInt64(range.upperBound - range.lowerBound + 1)
        return range.lowerBound + Int(next() % span)
    }
}

// Weighted draw helper
public func weightedDraw<T>(items: [T], weight: (T) -> Int, rng: inout SplitMix64) -> T {
    precondition(!items.isEmpty, "Do not call with empty items")
    let total = items.reduce(0) { $0 + max(1, weight($1)) }
    var r = rng.nextInt(1...total)
    for it in items {
        r -= max(1, weight(it))
        if r <= 0 { return it }
    }
    return items.last! // For fallback
}

