import Foundation

final class GameViewModel: ObservableObject {
    // MARK: - Public state for the UI
    @Published var effectsLog: [String] = []     // optional: debug log
    @Published var pendingCard: Card?            // for .sheet(item:)
    @Published var player: PlayerState           // live HUD data

    // MARK: - Internals
    private(set) var engine: GameEngine! // Changed to private(set)
    private(set) var catalog: GameCatalog! // Changed to private(set)

    // MARK: - Init (your inline “sanity” data kept intact)
    init() {
        // --- Minimal inline data for sanity test ---
        let board = BoardSpec(
            ratRace: BoardLoop(spaces: [
                .init(id: "RR1", type: .paycheck),
                .init(id: "RR2", type: .smallDeal),
                .init(id: "RR3", type: .expense),
                .init(id: "RR4", type: .paycheck),
            ]),
            fastTrack: BoardLoop(spaces: [
                .init(id: "FT1", type: .dream),
                .init(id: "FT2", type: .payday),
                .init(id: "FT3", type: .victory),
            ])
        )

        let profs = [
            Profession(id: "TEACHER",
                       title: .init(en: "Teacher", vi: "Giáo viên"),
                       salary: 500_000, fixedExpenses: 300_000, startingCash: 300_000)
        ]

        let cards: [Card] = [
            Card(id: "SMALL_ROOM_RENT_01", type: .smallDeal,
                 title: .init(en: "Rent a Spare Room", vi: "Cho thuê phòng"),
                 desc: .init(en: "Renovate then rent monthly.", vi: "Sửa phòng rồi cho thuê."),
                 cost: 100_000,
                 effects: [CardEffect(kind: .passive, delta: 50_000, tag: nil)],
                 tags: ["real_estate"], weight: 1),
            Card(id: "EXP_CAR_REPAIR_01", type: .expense,
                 title: .init(en: "Car Repair", vi: "Sửa xe"),
                 desc: .init(en: "One-time payment.", vi: "Chi phí một lần."),
                 cost: 50_000,
                 effects: [CardEffect(kind: .cash, delta: -50_000, tag: nil)],
                 tags: ["one_time"], weight: 1),
            Card(id: "DREAM_SCHOOL_01", type: .dream,
                 title: .init(en: "Build a School", vi: "Xây trường"),
                 desc: .init(en: "Fund a school for children.", vi: "Gây quỹ xây trường cho trẻ em."),
                 cost: 5_000_000,
                 effects: [],
                 tags: ["education"], weight: 1)
        ]

        let catalog = GameCatalog(board: board, cards: cards, professions: profs)
        self.catalog = catalog

        let player = PlayerState(uid: "local", professionId: "TEACHER",
                                 cash: 300_000, passiveIncome: 0, fixedExpenses: 300_000)

        let decks = Decks(
            smallDeal: ["SMALL_ROOM_RENT_01"],
            bigDeal: [],
            expense: ["EXP_CAR_REPAIR_01"],
            market: [],
            dream: ["DREAM_SCHOOL_01"]
        )

        // randomize seed for gameplay; swap to a constant for unit tests
        let gameState = GameState(player: player, decks: decks,
                                  rngSeed: UInt64(Date().timeIntervalSince1970))
        self.engine = GameEngine(catalog: catalog, initial: gameState)

        // publish initial snapshot
        self.player = engine.playerSnapshot
        effectsLog.append("Ready. Cash: \(player.cash)")
    }

    // MARK: - Helpers for the screen

    // THIS IS THE NEW HELPER PROPERTY THAT FIXES THE ERROR
    var profession: Profession? {
        catalog.professionsById[player.professionId]
    }

    /// One tap = roll → move → resolve (and surface pending deal if any)
    func rollMoveResolve() {
        let (steps, e1) = engine.rollDice()
        append(e1)
        guard steps > 0 else { endOfStepUIUpdate(); return } // skipped turn

        let e2 = engine.move(by: steps)
        append(e2)

        let (e3, pendingId) = engine.resolveLanding()
        append(e3)

        if pendingId != nil { pendingCard = engine.pendingDecisionCard }
        endOfStepUIUpdate()
    }

    func buyPending() {
        guard let id = pendingCard?.id else { return }
        let fx = engine.apply(action: .buy(cardId: id))
        append(fx)
        pendingCard = nil
        endOfStepUIUpdate()
    }

    func passPending() {
        guard let id = pendingCard?.id else { return }
        let fx = engine.apply(action: .pass(cardId: id))
        append(fx)
        pendingCard = nil
        endOfStepUIUpdate()
    }

    func endTurn() {
        let fx = engine.apply(action: .endTurn)
        append(fx)
        endOfStepUIUpdate()
    }

    /// Salary (for HUD)
    var professionSalary: Int {
        catalog.professionsById[player.professionId]?.salary ?? 0
    }

    // MARK: - Internal log + publish
    private func endOfStepUIUpdate() {
        player = engine.playerSnapshot
    }

    private func append(_ effects: [Effect]) {
        for ef in effects {
            switch ef {
            case .moved(let to): effectsLog.append("moved → \(to)")
            case .cashDelta(let v): effectsLog.append("cash Δ \(v)")
            case .passiveDelta(let v): effectsLog.append("passive Δ \(v)")
            case .expenseFixedDelta(let v): effectsLog.append("fixedExp Δ \(v)")
            case .skipTurns(let n): effectsLog.append("skip \(n) turns")
            case .enteredFastTrack: effectsLog.append("ENTERED FAST TRACK")
            case .victory: effectsLog.append("VICTORY 🎉")
            case .message(let m): effectsLog.append(m)
            }
        }
        if effectsLog.count > 200 { effectsLog.removeFirst(effectsLog.count - 200) }
    }
}

