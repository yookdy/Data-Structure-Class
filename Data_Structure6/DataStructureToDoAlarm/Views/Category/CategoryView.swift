//
//  CategoryView.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import SwiftUI
import Combine

struct CategoryView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @State private var name: String = ""
    @State private var selectedColor: Color = .blue
    @State private var showAddSheet = false

    // 💡 카테고리 수정용 상태 변수 추가
    @State private var categoryToEdit: Category?

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(taskVM.categories, id: \.id) { category in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(category.name)
                                .font(.headline)
                            Text("\(countTasks(in: category)) tasks")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
                        .padding()
                        .background(category.uiColor.opacity(0.16))
                        .liquidGlass()
                        // 💡 카테고리를 길게 눌렀을 때 뜨는 메뉴(Context Menu) 추가
                        .contextMenu {
                            Button {
                                // 수정 버튼 누를 시 기존 데이터 셋업
                                name = category.name
                                selectedColor = category.uiColor
                                categoryToEdit = category
                            } label: {
                                Label("수정", systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                // 삭제 버튼 누를 시 ViewModel의 삭제 로직 호출
                                taskVM.deleteCategory(category)
                            } label: {
                                Label("삭제", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Category")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                Form {
                    TextField("카테고리 이름", text: $name)
                    ColorPicker("색상", selection: $selectedColor)
                }
                .navigationTitle("카테고리 추가")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("취소") { showAddSheet = false }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("저장") {
                            taskVM.addCategory(name: name, hex: selectedColor.toHex())
                            name = ""
                            selectedColor = .blue
                            showAddSheet = false
                        }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                            }
                                        }
                                    }
                                    .presentationBackground(.ultraThinMaterial)
                                }
                                // 💡 카테고리 수정 모달(Sheet) 추가
                                .sheet(item: $categoryToEdit) { category in
                                    NavigationStack {
                                        Form {
                                            TextField("카테고리 이름", text: $name)
                                            ColorPicker("색상", selection: $selectedColor)
                                        }
                                        .navigationTitle("카테고리 수정")
                                        .toolbar {
                                            ToolbarItem(placement: .topBarLeading) {
                                                Button("취소") { categoryToEdit = nil }
                                            }
                                            ToolbarItem(placement: .topBarTrailing) {
                                                Button("저장") {
                                                    taskVM.updateCategory(category, name: name, hex: selectedColor.toHex())
                                                    categoryToEdit = nil
                                                }
                                                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                            }
                                        }
                                    }
                                    .presentationBackground(.ultraThinMaterial)
                                }
                            }

                            private func countTasks(in category: Category) -> Int {
                                taskVM.tasks.filter { $0.category?.id == category.id }.count
                            }
                        }
