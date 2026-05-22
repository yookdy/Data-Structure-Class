//
//  ContentView.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/22/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var calendarViewModel = CalendarViewModel()

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            CategoryView()
                .tabItem {
                    Label("Category", systemImage: "square.grid.2x2.fill")
                }

            MyPageView()
                .tabItem {
                    Label("My Page", systemImage: "person.crop.circle")
                }
        }
        .environmentObject(taskViewModel)
        .environmentObject(calendarViewModel)
        .task {
            taskViewModel.configure(context: modelContext)
            taskViewModel.bootstrap()
            calendarViewModel.syncDates(from: taskViewModel.tasks)
        }
        .onChange(of: taskViewModel.tasks) { _, newValue in
            calendarViewModel.syncDates(from: newValue)
        }
    }
}
