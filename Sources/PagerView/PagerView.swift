// The Swift Programming Language
// https://docs.swift.org/swift-book

import SwiftUI
import ComposableArchitecture

public struct PagerViewConfig: Equatable {
    public enum Defaults {
        static let defaultThreshold: CGFloat = 0.7
    }
    
    public var threshold: CGFloat = Defaults.defaultThreshold
}

/// Basic binding-based PagerView for simple use cases
public struct BasicPagerView<T: Equatable, Content: View>: View {
    @Binding var translation: CGSize
    @Binding var models: [T]
    var buildContent: (T) -> Content
    
    public init(translation: Binding<CGSize> = .constant(.zero), models: Binding<[T]>, buildContent: @escaping (T) -> Content) {
        self._translation = translation
        self._models = models
        self.buildContent = buildContent
    }
    
    public var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.clear
                ForEach(Array(models.reversed().enumerated().suffix(5)), id: \.offset) { offset, model in
                        buildContent(model)
                            .gesture(
                                DragGesture(coordinateSpace: .global)
                                    .onChanged { value in
                                        self.translation = value.translation
                                    }
                                    .onEnded { value in
                                        let width = value.translation.width
                                        let height = value.translation.height
                                        if width < 0 && width < -proxy.size.width * 0.4 {
                                            models = Array(models.dropFirst())
                                        } else if width > 0 && width > proxy.size.width * 0.4 {
                                            models = Array(models.dropFirst())
                                        } else if height > 0 && height > proxy.size.height * 0.4 {
                                            models = Array(models.dropFirst())
                                        } else if height < 0 && height < -proxy.size.height * 0.4 {
                                            models = Array(models.dropFirst())
                                        }
                                        translation = .zero
                                    }
                            )
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .scaleEffect(CGSize(width: scaleForIndex(offset), height: 1.0))
                            .offset(offsetForIndex(offset))
                            .disabled(offset != models.count - 1)
                }
            }
            .animation(.linear, value: translation)
        }
    }
    
    private func offsetForIndex(_ index: Int) -> CGSize {
        let vertOffsetStep = 4
        guard index != models.count - 1 else { return translation }
        return CGSize(width: .zero, height: vertOffsetStep * (models.count - 1 - index))
    }
    
    private func scaleForIndex(_ index: Int) -> CGFloat {
        let horizontalScaleStep: CGFloat = 0.02
        guard index != models.count - 1 else { return 1.0 }
        return 1 - (horizontalScaleStep * CGFloat(models.count - 1 - index))
    }
}

/// ComposableArchitecture-based PagerView with card queue management
public struct PagerView<Card: CardDisplayable & Equatable, CardView: View>: View {
    public var store: StoreOf<CardQueueFeature<Card>>
    @ViewBuilder public var cardView: (StoreOf<QuestionFeature<Card>>) -> CardView
    
    public init(store: StoreOf<CardQueueFeature<Card>>, @ViewBuilder cardView: @escaping (StoreOf<QuestionFeature<Card>>) -> CardView) {
        self.store = store
        self.cardView = cardView
    }
    
    public var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.clear
                ForEach(Array(store.scope(state: \.queuedCards, action: \.card).enumerated().reversed().suffix(5)), id: \.element) { offset, model in
                        cardView(model)
                            .gesture(
                                DragGesture(coordinateSpace: .global)
                                    .onChanged { value in
                                        store.send(.set(\.translation, value.translation))
                                    }
                                    .onEnded { value in
                                        let width = value.translation.width
                                        let height = value.translation.height
                                        if width < 0 && width < -proxy.size.width * 0.4 {
                                            store.send(.popCard)
                                        } else if width > 0 && width > proxy.size.width * 0.4 {
                                            store.send(.popCard)
                                        } else if height > 0 && height > proxy.size.height * 0.4 {
                                            store.send(.popCard)
                                        } else if height < 0 && height < -proxy.size.height * 0.4 {
                                            store.send(.popCard)
                                        } else {
                                            store.send(.set(\.translation, .zero))
                                        }
                                    }
                            )
                            .onTapGesture {
                                store.send(.cardTapped)
                            }
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .scaleEffect(CGSize(width: scaleForIndex(offset), height: 1.0))
                            .offset(offsetForIndex(offset))
                            .disabled(offset != 0)
                }
            }
            .animation(.linear, value: store.translation)
        }
    }
    
    private func offsetForIndex(_ index: Int) -> CGSize {
        let vertOffsetStep = 4
        guard index != 0 else { return store.translation }
        return CGSize(width: .zero, height: vertOffsetStep * (store.queuedCards.count - 1 - index))
    }
    
    private func scaleForIndex(_ index: Int) -> CGFloat {
        let horizontalScaleStep: CGFloat = 0.02
        guard index != store.queuedCards.count - 1 else { return 1.0 }
        return 1 - (horizontalScaleStep * CGFloat(store.queuedCards.count - 1 - index))
    }
}

public struct PagerViewModel: Equatable {
    var color: Color = [.red, .blue, .green, .purple, .gray, .black].randomElement()!
}

public struct PagerViewPreview: View {
    @State var translation: CGSize = .zero
    @State var models: [PagerViewModel] = [.init(), .init(), .init(), .init(), .init(), .init(), .init(), .init(), .init(), .init()]
    
    public init() {
        
    }
    
    public var body: some View {
        ZStack {
            Color.white
            BasicPagerView(translation: $translation, models: $models) { model in
                ZStack {
                    model.color
                    Button("Next") {
                        withAnimation(.linear(duration: 0.3)) {
                            translation = .init(width: -1000, height: -1000)
                        }
                        withAnimation(.linear.delay(0.3)) {
                            models = Array(models.dropFirst())
                            translation = .zero
                        }
                    }
                }
            }
            .padding()
        }
        .background(.green)
    }
}

#Preview {
    PagerViewPreview()
}