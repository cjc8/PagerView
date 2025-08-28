//
//  CardQueueFeature.swift
//  PagerView
//
//  Created by Calvin Collins on 8/28/25.
//

import ComposableArchitecture
import UIKit

@Reducer
public struct CardQueueFeature<Card: CardDisplayable & Equatable> {
    @ObservableState
    public struct State: Equatable {
        public var translation: CGSize = .zero
        public var cards: IdentifiedArrayOf<QuestionFeature<Card>.State> = []
        public var selectedIndex = 0
        
        public var backButtonEnabled: Bool {
            guard (0..<cards.count).contains(selectedIndex) else { return false }
            return selectedIndex != 0
        }
        
        public var selectedCard: QuestionFeature<Card>.State? {
            guard selectedIndex >= 0 && selectedIndex < cards.count else { return nil }
            return cards.elements[selectedIndex]
        }
        
        public var queuedCards: IdentifiedArrayOf<QuestionFeature<Card>.State> {
            guard selectedIndex < cards.count else { return .init(uniqueElements: []) }
            return .init(uniqueElements: cards.elements[selectedIndex..<cards.count].prefix(5))
        }
        
        public init(cards: IdentifiedArrayOf<QuestionFeature<Card>.State> = []) {
            self.cards = cards
        }
    }
    
    public enum Action: BindableAction, Equatable {
        case binding(BindingAction<State>)
        case cardTapped
        case popCard
        case backTapped
        case card(IdentifiedActionOf<QuestionFeature<Card>>)
    }
    
    public init() {}
    
    public var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .backTapped:
                state.selectedIndex -= 1
                return .none
            case .cardTapped:
                state.translation = .init(width: -1000, height: -1000)
                return .run { send in
                    try await Task.sleep(nanoseconds: 300_000_000)
                    await send(.popCard)
                }
            case .popCard:
                state.selectedIndex += 1
                state.translation = .zero
                guard let topCardId = state.queuedCards.elements.first?.id else { return .none }
                return .run { [topCardId] send in
                    await UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    await send(.card(.element(id: topCardId, action: .startTimer)))
                }
            case .card(.element(id: let id, action: let cardAction)):
                if cardAction == .timerFinished && id == state.selectedCard?.id {
                    return .send(.cardTapped)
                }
                return .none
            case .card:
                return .none
            case .binding:
                return .none
            }
        }
        .forEach(\.cards, action: \.card) {
            QuestionFeature<Card>()
        }
    }
}
