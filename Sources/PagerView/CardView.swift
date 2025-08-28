//
//  CardView.swift
//  PagerView
//
//  Created by Calvin Collins on 8/28/25.
//

import SwiftUI

public struct CardView<Content: View, Background: View, Overlay: View>: View {
    @ViewBuilder public var background: () -> Background
    @ViewBuilder public var content: () -> Content
    @ViewBuilder public var overlay: () -> Overlay
    
    public init(
        @ViewBuilder background: @escaping () -> Background,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder overlay: @escaping () -> Overlay
    ) {
        self.background = background
        self.content = content
        self.overlay = overlay
    }
    
    public var body: some View {
        ZStack(alignment: .bottom) {
            content()
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 12)
        .background {
            background()
        }
        .overlay {
            overlay()
        }
    }
}