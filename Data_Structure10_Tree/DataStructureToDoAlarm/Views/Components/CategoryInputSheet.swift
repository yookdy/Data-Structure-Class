//
//  CategoryInputSheet.swift
//  DataStructureToDoAlarm
//

import SwiftUI

struct CategoryInputSheet: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    
    let isEditing: Bool
    let categoryToEdit: Category?
    
    // 컴포넌트 내부에서만 사용하는 독립적인 상태
    @State private var name: String = ""
    @State private var selectedColor: Color = .blue
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("카테고리 이름", text: $name)
                ColorPicker("색상", selection: $selectedColor)
            }
            .navigationTitle(isEditing ? "카테고리 수정" : "카테고리 추가")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("취소") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("저장") {
                        if isEditing, let category = categoryToEdit {
                            taskVM.updateCategory(category, name: name, hex: selectedColor.toHex())
                        } else {
                            taskVM.addCategory(name: name, hex: selectedColor.toHex())
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                // 수정 모드일 경우 기존 데이터로 폼 채우기
                if isEditing, let category = categoryToEdit {
                    name = category.name
                    selectedColor = category.uiColor
                }
            }
        }
        .presentationDetents([.medium])
        .presentationBackground(.ultraThinMaterial)
    }
}

#Preview {
    CategoryInputSheet(isEditing: false)
        .environmentObject(TaskViewModel())
}