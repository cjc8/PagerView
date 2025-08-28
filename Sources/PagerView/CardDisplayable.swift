//
//  CardDisplayable.swift
//  PagerView
//
//  Created by Calvin Collins on 8/28/25.
//

import Foundation

public protocol CardDisplayable: Equatable, Sendable {
    var text: String { get }
    var timeLimit: Int? { get }
}
