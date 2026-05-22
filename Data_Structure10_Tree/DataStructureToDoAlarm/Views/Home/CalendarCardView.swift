//
//  CalendarCardView.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import SwiftUI
import Combine


struct CalendarCardView: View {
    @EnvironmentObject var calendarVM: CalendarViewModel

    @State private var currentMonth: Date = .now
    @State private var selectedDate: Date = .now
    @State private var showEventSheet = false

    private let calendar = Calendar.current
    private let weekSymbols = ["일", "월", "화", "수", "목", "금", "토"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            weekdayHeader
            monthGrid
        }
        .padding()
        .liquidGlass()
        .sheet(isPresented: $showEventSheet) {
            DayEventsSheet(
                date: selectedDate,
                events: calendarVM.events(for: selectedDate)
            )
        }
    }

    private var header: some View {
        HStack {
            Button {
                if let prev = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
                    currentMonth = prev
                }
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer()

            Text(currentMonth.formatted(.dateTime.year().month()))
                .font(.headline)

            Spacer()

            Button {
                if let next = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
                    currentMonth = next
                }
            } label: {
                Image(systemName: "chevron.right")
            }
        }
    }

    private var weekdayHeader: some View {
        HStack {
            ForEach(weekSymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var monthGrid: some View {
        let days = makeMonthDays(for: currentMonth)

        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(days, id: \.self) { day in
                if let day {
                    dayCell(day)
                } else {
                    Color.clear
                        .frame(height: 38)
                }
            }
        }
    }

    @ViewBuilder
    private func dayCell(_ date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(date)
        let hasEvent = calendarVM.hasEvent(on: date)

        VStack(spacing: 4) {
            Text("\(calendar.component(.day, from: date))")
                .font(.subheadline)
                .fontWeight(isToday ? .bold : .regular)
                .foregroundStyle(isSelected ? .white : .primary)
                .frame(width: 30, height: 30)
                .background(
                    Circle().fill(isSelected ? Color.blue : Color.clear)
                )

            // 이벤트 있는 날짜를 빨간색으로 표시
            Circle()
                .fill(hasEvent ? Color.red : Color.clear)
                .frame(width: 6, height: 6)
        }
        .frame(maxWidth: .infinity, minHeight: 38)
        .contentShape(Rectangle())
        .onTapGesture {
            selectedDate = date
            if hasEvent {
                showEventSheet = true
            }
        }
    }

    private func makeMonthDays(for month: Date) -> [Date?] {
        guard
            let monthInterval = calendar.dateInterval(of: .month, for: month),
            let firstWeekday = calendar.dateComponents([.weekday], from: monthInterval.start).weekday
        else { return [] }

        let startOffset = firstWeekday - 1
        let dayCount = calendar.dateComponents([.day], from: monthInterval.start, to: monthInterval.end).day ?? 0

        var result: [Date?] = Array(repeating: nil, count: startOffset)
        for day in 0..<dayCount {
            if let date = calendar.date(byAdding: .day, value: day, to: monthInterval.start) {
                result.append(date)
            }
        }
        return result
    }
}

private struct DayEventsSheet: View {
    let date: Date
    let events: [TaskItem]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if events.isEmpty {
                    Text("이 날짜에는 이벤트가 없습니다.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(events, id: \.id) { task in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(task.category?.uiColor ?? .gray)
                                .frame(width: 10, height: 10)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(task.title)
                                Text(task.category?.name ?? "미분류")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(task.deadline, style: .time)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle(date.formatted(date: .abbreviated, time: .omitted))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(.ultraThinMaterial)
    }
}
