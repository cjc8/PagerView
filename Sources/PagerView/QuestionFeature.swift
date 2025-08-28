//
//  QuestionFeature.swift
//  PagerView
//
//  Created by Calvin Collins on 8/28/25.
//

import Foundation
import ComposableArchitecture
import Perception

@Reducer
public struct QuestionFeature<Card: CardDisplayable & Equatable> : Sendable {
    @Dependency(\.continuousClock)
    var clock
    
    @ObservableState
    public struct State: Equatable, Identifiable {
        public var id: UUID
        public var card: Card
        public var timeLimit: Int?
        
        public init(id: UUID, card: Card) {
            self.id = id
            self.card = card
            self.timeLimit = card.timeLimit
        }
    }
    
    public enum Action: Equatable, BindableAction {
        case binding(BindingAction<State>)
        case startTimer
        case timerUpdated
        case timerFinished
        case onDisappear
    }
    
    public enum CancelID: Hashable, Sendable {
        case cancel
    }
    
    public init() {}
    
    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .binding: return .none
            case .startTimer:
                guard state.timeLimit != nil else { return .none }
                return .run { send in
                    for await _ in clock.timer(interval: .seconds(1)) {
                        await send(.timerUpdated)
                    }
                }
                .cancellable(id: CancelID.cancel)
            case .timerUpdated:
                guard let timeLimit = state.timeLimit else { return .none }
                if timeLimit - 1 == 0 { return .send(.timerFinished) }
                else { state.timeLimit = timeLimit - 1 }
                return .none
            case .timerFinished:
                return .cancel(id: CancelID.cancel)
            case .onDisappear:
                return .cancel(id: CancelID.cancel)
            }
        }
    }
}
