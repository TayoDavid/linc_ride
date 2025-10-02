//
//  Item.swift
//  LincRide
//
//  Created by Omotayo Olawoye on 02/10/2025.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
