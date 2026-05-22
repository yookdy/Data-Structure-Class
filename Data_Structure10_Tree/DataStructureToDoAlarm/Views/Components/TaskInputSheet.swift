//
//  TaskInputSheet.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import SwiftUI

struct TaskInputSheet: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var startDate: Date = .now
    @State private var deadline: Date = .now.addingTimeInterval(3600)
    @State private var useDurationMode: Bool = false
    @State private var durationDays: Int = 1
    @State private var selectedCategoryID: UUID?

    // 직접 입력용 상태
    @State private var showDurationInputAlert = false
    @State private var durationInputText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("할 일") {
                    TextField("이름", text: $title)
                }

                Section("기간") {
                    DatePicker("시작일", selection: $startDate)
                    DatePicker("마감일", selection: $deadline)
                    Toggle("사용 기간 모드", isOn: $useDurationMode)

                    if useDurationMode {
                        Stepper(value: $durationDays, in: 1...365) {
                            Button {
                                durationInputText = "\(durationDays)"
                                showDurationInputAlert = true
                            } label: {
                                Text("기간 \(durationDays)일")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("카테고리") {
                    Picker("선택", selection: $selectedCategoryID) {
                        Text("없음").tag(UUID?.none)
                        ForEach(taskVM.categories, id: \.id) { category in
                            Text(category.name).tag(UUID?.some(category.id))
                        }
                    }
                }
            }
            .navigationTitle(taskVM.editingTask == nil ? "새 일정" : "일정 수정")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("저장") {
                        let selectedCategory = taskVM.categories.first { $0.id == selectedCategoryID }
                        taskVM.saveTask(
                            title: title,
                            startDate: startDate,
                            deadline: deadline,
                            useDurationMode: useDurationMode,
                            durationDays: durationDays,
                            category: selectedCategory
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let task = taskVM.editingTask {
                    title = task.title
                    startDate = task.startDate
                    deadline = task.deadline
                    useDurationMode = task.useDurationMode
                    durationDays = task.durationDays
                    selectedCategoryID = task.category?.id
                }
            }
            .alert("기간 직접 입력", isPresented: $showDurationInputAlert) {
                TextField("일 수 (1~365)", text: $durationInputText)
                    .keyboardType(.numberPad)

                Button("취소", role: .cancel) {}

                Button("적용") {
                    if let value = Int(durationInputText.trimmingCharacters(in: .whitespaces)),
                       (1...365).contains(value) {
                        durationDays = value
                    }
                }
            } message: {
                Text("원하는 기간(일)을 숫자로 입력하세요.")
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(.ultraThinMaterial)
    }
}

#Preview{
    TaskInputSheet()
}
