import SwiftUI

enum AppTab: String, CaseIterable {
    case deck, dreams, lived, later
}

class AppState: ObservableObject {
    @Published var deck: [BucketListCard] = []
    @Published var dreams: [BucketListCard] = []
    @Published var lived: [BucketListCard] = []
    @Published var later: [BucketListCard] = []
    @Published var currentTab: AppTab = .deck
    @Published var hasSeenWelcome: Bool = false

    private let storageKey = "qbl_ios_state"

    init() {
        load()
    }

    // MARK: - Card Actions

    func swipeCard(_ direction: SwipeDirection) {
        guard !deck.isEmpty else { return }
        let card = deck.removeFirst()
        switch direction {
        case .dream: dreams.append(card)
        case .later: later.append(card)
        case .lived: lived.append(card)
        }
        save()
    }

    func moveCard(id: Int, from: CardList, to: CardList) {
        guard let index = list(for: from).firstIndex(where: { $0.id == id }) else { return }
        let card = list(for: from)[index]

        switch from {
        case .deck: deck.remove(at: index)
        case .dreams: dreams.remove(at: index)
        case .lived: lived.remove(at: index)
        case .later: later.remove(at: index)
        }

        switch to {
        case .deck:
            let pos = deck.isEmpty ? 0 : Int.random(in: 1...deck.count)
            deck.insert(card, at: pos)
        case .dreams: dreams.append(card)
        case .lived: lived.append(card)
        case .later: later.append(card)
        }
        save()
    }

    enum CardList {
        case deck, dreams, lived, later
    }

    private func list(for cardList: CardList) -> [BucketListCard] {
        switch cardList {
        case .deck: return deck
        case .dreams: return dreams
        case .lived: return lived
        case .later: return later
        }
    }

    // MARK: - Persistence

    private struct SavedState: Codable {
        let deck: [Int]
        let dreams: [Int]
        let lived: [Int]
        let later: [Int]
        let hasSeenWelcome: Bool
    }

    func save() {
        let saved = SavedState(
            deck: deck.map(\.id),
            dreams: dreams.map(\.id),
            lived: lived.map(\.id),
            later: later.map(\.id),
            hasSeenWelcome: hasSeenWelcome
        )
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode(SavedState.self, from: data) else {
            initFresh()
            return
        }

        deck = saved.deck.compactMap { id in CardData.all.first { $0.id == id } }
        dreams = saved.dreams.compactMap { id in CardData.all.first { $0.id == id } }
        lived = saved.lived.compactMap { id in CardData.all.first { $0.id == id } }
        later = saved.later.compactMap { id in CardData.all.first { $0.id == id } }
        hasSeenWelcome = saved.hasSeenWelcome

        // Add any new cards not yet assigned
        let assigned = Set((deck + dreams + lived + later).map(\.id))
        for card in CardData.all where !assigned.contains(card.id) {
            deck.append(card)
        }
    }

    private func initFresh() {
        deck = CardData.all.shuffled()
        dreams = []
        lived = []
        later = []
        hasSeenWelcome = false
    }
}
