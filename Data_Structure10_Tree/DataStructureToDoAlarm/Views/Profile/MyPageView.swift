//
//  MyPageView.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//

import SwiftUI

struct MyPageView: View {
    @AppStorage("nickname") private var nickname: String = "User"
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("isAlarmEnabled") private var isAlarmEnabled: Bool = true

    var body: some View {
        NavigationStack {
            Form {
                Section("프로필") {
                    TextField("닉네임", text: $nickname)
                }

                Section("설정") {
                    Toggle("다크 모드", isOn: $isDarkMode)
                    Toggle("7단계 알림 활성화", isOn: $isAlarmEnabled)
                }
            }
            .navigationTitle("My Page")
        }
    }
}
