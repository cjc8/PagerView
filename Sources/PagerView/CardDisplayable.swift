//
//  CardDisplayable.swift
//  PagerView
//
//  Created by Calvin Collins on 8/28/25.
//

import Foundation

public protocol CardDisplayable {
    var text: String { get }
    var timeLimit: Int? { get }
}