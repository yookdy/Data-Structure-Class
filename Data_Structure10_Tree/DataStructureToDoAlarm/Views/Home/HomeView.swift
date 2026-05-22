//
//  HomeView.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import SwiftUI
import Combine

struct HomeView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var calendarVM: CalendarViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CalendarCardView()
                    GravityListView()
                }
                .padding()
            }
            .navigationTitle("Time Gravity")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        taskVM.openCreateSheet()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(isPresented: $taskVM.isTaskSheetPresented) {
            TaskInputSheet()
                .environmentObject(taskVM)
        }
    }
}
