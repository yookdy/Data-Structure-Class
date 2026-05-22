//
//  TaskItem.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//
import SwiftData
import Foundation

@Model
final class TaskItem {
    var id: UUID
    var title: String
    var startDate: Date
    var deadline: Date
    var useDurationMode: Bool
    var durationDays: Int
    var isDone: Bool
    var createdAt: Date
    var updatedAt: Date
    var category: Category?

    init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        deadline: Date,
        useDurationMode: Bool = false,
        durationDays: Int = 1,
        isDone: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        category: Category? = nil
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.deadline = deadline
        self.useDurationMode = useDurationMode
        self.durationDays = durationDays
        self.isDone = isDone
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.category = category
    }

    var remainingInterval: TimeInterval {
        deadline.timeIntervalSinceNow
    }

    var isOverdue: Bool {
        !isDone && remainingInterval < 0
    }
}
