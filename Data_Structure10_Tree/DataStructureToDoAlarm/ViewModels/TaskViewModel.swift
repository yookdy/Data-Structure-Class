//
//  TaskViewModel.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
final class TaskViewModel: ObservableObject {
    @Published private(set) var tasks: [TaskItem] = []
    @Published private(set) var categories: [Category] = []
    @Published var isTaskSheetPresented: Bool = false
    @Published var editingTask: TaskItem?

    private let gravityList = GravityLinkedList()
    private let notificationManager = NotificationManager.shared
    private var modelContext: ModelContext?
    private var didBootstrap = false

    func configure(context: ModelContext) {
        self.modelContext = context
    }

    func bootstrap() {
        guard !didBootstrap else { return }
        didBootstrap = true

        loadFromStore()

        if categories.isEmpty {
            let defaults = [
                Category(name: "전공 과제", colorHex: "#5B8CFF"),
                Category(name: "동아리", colorHex: "#34C759"),
                Category(name: "OTT", colorHex: "#FF3B30")
            ]
            categories = defaults
            defaults.forEach { modelContext?.insert($0) }
            saveContext(tag: "bootstrap-default-categories")
        }

        Task {
            _ = await notificationManager.requestPermission()
        }
    }

    func openCreateSheet() {
        editingTask = nil
        isTaskSheetPresented = true
    }

    func openEditSheet(task: TaskItem) {
        editingTask = task
        isTaskSheetPresented = true
    }

    func saveTask(
        title: String,
        startDate: Date,
        deadline: Date,
        useDurationMode: Bool,
        durationDays: Int,
        category: Category?
    ) {
        guard let modelContext else {
            print("saveTask skipped: modelContext is nil")
            return
        }
        
        // 💡 [버그 수정]: 사용 기간 모드가 켜져있다면, 마감일을 (시작일 + 기간)으로 재계산합니다.
        let finalDeadline: Date
        if useDurationMode {
            // 시작일에 durationDays 만큼의 '일(Day)'을 더합니다.
            finalDeadline = Calendar.current.date(byAdding: .day, value: durationDays, to: startDate) ?? deadline
        } else {
            finalDeadline = deadline
        }

        // 💡 중요: 저장된 설정값이 없으면 기본값인 true를 사용하도록 안전하게 가져옵니다.
        let alarmEnabled = UserDefaults.standard.object(forKey: "isAlarmEnabled") as? Bool ?? true
        let targetTask: TaskItem

        if let editingTask {
            editingTask.title = title
            editingTask.startDate = startDate
            editingTask.deadline = finalDeadline // 계산된 마감일 적용
            editingTask.useDurationMode = useDurationMode
            editingTask.durationDays = durationDays
            editingTask.category = category
            editingTask.updatedAt = .now

            // Ensure edited object is tracked by context.
            modelContext.insert(editingTask)
            targetTask = editingTask
        } else {
            let newTask = TaskItem(
                title: title,
                startDate: startDate,
                deadline: finalDeadline, // 계산된 마감일 적용
                useDurationMode: useDurationMode,
                durationDays: durationDays,
                category: category
            )
            tasks.append(newTask)
            modelContext.insert(newTask)
            targetTask = newTask
        }

        reorderByGravity()
        saveContext(tag: "saveTask")
        isTaskSheetPresented = false

        Task {
            await notificationManager.scheduleSevenStageNotifications(
                for: targetTask,
                isEnabled: alarmEnabled
            )
        }
    }

    func deleteTask(_ task: TaskItem) {
        guard let modelContext else {
            print("deleteTask skipped: modelContext is nil")
            return
        }

        tasks.removeAll { $0.id == task.id }
        modelContext.delete(task)
        notificationManager.cancelNotifications(for: task.id)
        reorderByGravity()
        saveContext(tag: "deleteTask")
    }

    func toggleDone(_ task: TaskItem) {
        task.isDone.toggle()
        task.updatedAt = .now
        reorderByGravity()
        saveContext(tag: "toggleDone")
    }

    func addCategory(name: String, hex: String) {
        guard let modelContext else {
            print("addCategory skipped: modelContext is nil")
            return
        }

        let newCategory = Category(name: name, colorHex: hex)
        categories.append(newCategory)
        modelContext.insert(newCategory)
        saveContext(tag: "addCategory")
    }

    // MARK: - Category Edit & Delete
    func updateCategory(_ category: Category, name: String, hex: String) {
        guard modelContext != nil else {
            print("updateCategory skipped: modelContext is nil")
            return
        }
        
        category.name = name
        category.colorHex = hex
        saveContext(tag: "updateCategory")
    }
    
    func deleteCategory(_ category: Category) {
        guard let modelContext else {
            print("deleteCategory skipped: modelContext is nil")
            return
        }
        
        // 1. 카테고리가 삭제되면, 해당 카테고리를 가진 Task들의 카테고리를 미분류(nil)로 안전하게 처리합니다.
        for task in tasks where task.category?.id == category.id {
            task.category = nil
        }
        
        // 2. 카테고리 목록에서 제거 및 SwiftData 모델 컨텍스트에서 삭제
        categories.removeAll { $0.id == category.id }
        modelContext.delete(category)
        
        saveContext(tag: "deleteCategory")
    }

    // [이하 기존과 동일]
    private func loadFromStore() {
        guard let modelContext else {
            print("loadFromStore skipped: modelContext is nil")
            return
        }

        do {
            let categoryDescriptor = FetchDescriptor<Category>(
                sortBy: [SortDescriptor(\Category.createdAt, order: .forward)]
            )
            categories = try modelContext.fetch(categoryDescriptor)

            let taskDescriptor = FetchDescriptor<TaskItem>(
                sortBy: [SortDescriptor(\TaskItem.createdAt, order: .forward)]
            )
            tasks = try modelContext.fetch(taskDescriptor)

            reorderByGravity()
            print("loadFromStore success: tasks=\(tasks.count), categories=\(categories.count)")
        } catch {
            print("SwiftData fetch error:", error.localizedDescription)
        }
    }

    private func saveContext(tag: String) {
        do {
            try modelContext?.save()
            print("SwiftData save success (\(tag))")
        } catch {
            print("SwiftData save error (\(tag)):", error.localizedDescription)
        }
    }

    private func reorderByGravity() {
        gravityList.rebuildSortedByDeadline(tasks.filter { !$0.isDone })
        let undone = gravityList.toArray()
        let done = tasks.filter { $0.isDone }.sorted { $0.updatedAt > $1.updatedAt }
        tasks = undone + done
    }
    
    // 만료 항목 자동 정리 함수 (GravityListView.swift 에서 호출하는 함수가 TaskViewModel에 있어야 함)
    func purgeExpiredTasks(graceMinutes: Int) {
        guard let modelContext else { return }
        
        let now = Date()
        var didPurge = false
        
        let expiredTasks = tasks.filter { task in
            !task.isDone &&
            now.timeIntervalSince(task.deadline) > (Double(graceMinutes) * 60)
        }
        
        for task in expiredTasks {
            tasks.removeAll { $0.id == task.id }
            modelContext.delete(task)
            notificationManager.cancelNotifications(for: task.id)
            didPurge = true
        }
        
        if didPurge {
            reorderByGravity()
            saveContext(tag: "purgeExpiredTasks")
        }
    }
}
