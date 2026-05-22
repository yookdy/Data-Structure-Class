//
//  GravityListView.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import SwiftUI

struct GravityListView: View {
    @EnvironmentObject var taskVM: TaskViewModel

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { _ in
            VStack(alignment: .leading, spacing: 12) {
                Text("Gravity View")
                    .font(.headline)

                ForEach(taskVM.tasks, id: \.id) { task in
                    HStack(spacing: 12) {
                        Text(task.category?.name ?? "미분류")
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background((task.category?.uiColor ?? .gray).opacity(0.25))
                            .clipShape(Capsule())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.title)
                                .font(.subheadline)
                            Text(remainingText(task))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button {
                            taskVM.openEditSheet(task: task)
                        } label: {
                            Image(systemName: "pencil")
                        }

                        Button(role: .destructive) {
                            taskVM.deleteTask(task)
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                    .padding()
                    .liquidGlass()
                }

                if taskVM.tasks.isEmpty {
                    Text("아직 일정이 없어요.")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                }
            }
            .onAppear {
                // 홈 진입 시에도 만료 항목 자동 정리
                taskVM.purgeExpiredTasks(graceMinutes: 30)
            }
        }
    }

    private func remainingText(_ task: TaskItem) -> String {
        let interval = Int(task.deadline.timeIntervalSinceNow)
        if interval < 0 { return "마감 지남" }

        let days = interval / 86400
        let hours = (interval % 86400) / 3600
        let minutes = (interval % 3600) / 60

        if days > 0 {
            return "\(days)일 \(hours)시간 남음"
        }
        return "\(hours)시간 \(minutes)분 남음"
    }
}
