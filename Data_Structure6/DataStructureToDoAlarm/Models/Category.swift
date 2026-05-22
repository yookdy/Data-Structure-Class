//
//  Category.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//
import SwiftData
import SwiftUI

@Model
final class Category {
    var id: UUID
    var name: String
    var colorHex: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.createdAt = createdAt
    }
}

extension Category {
    var uiColor: Color {
        Color(hex: colorHex) ?? .blue
    }
}
