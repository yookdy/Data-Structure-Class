//
//  CalendarViewModel.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import Foundation
import SwiftUI
import Combine

final class CalendarViewModel: ObservableObject {
    @Published private(set) var markedDays: Set<DateComponents> = []
    @Published private(set) var eventsByDay: [DateComponents: [TaskItem]] = [:]

    private let calendar = Calendar.current

    func syncDates(from tasks: [TaskItem]) {
        var dayMap: [DateComponents: [TaskItem]] = [:]

        for task in tasks {
            let key = calendar.dateComponents([.year, .month, .day], from: task.deadline)
            dayMap[key, default: []].append(task)
        }

        eventsByDay = dayMap
        markedDays = Set(dayMap.keys)
    }

    func events(for date: Date) -> [TaskItem] {
        let key = calendar.dateComponents([.year, .month, .day], from: date)
        return eventsByDay[key] ?? []
    }

    func representativeColor(for date: Date) -> Color? {
        let dayEvents = events(for: date)
        guard let first = dayEvents.first else { return nil }
        return first.category?.uiColor ?? .blue
    }

    func hasEvent(on date: Date) -> Bool {
        !events(for: date).isEmpty
    }
}
