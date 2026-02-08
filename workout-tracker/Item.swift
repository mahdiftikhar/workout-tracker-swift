//
//  Item.swift
//  workout-tracker
//
//  Created by Mahd Iftikhar on 08/02/2026.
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
