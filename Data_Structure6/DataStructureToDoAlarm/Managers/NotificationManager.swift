//
//  NotificationManager.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연
//

import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    /// 알림 권한 요청
    func requestPermission() async -> Bool {
        do {
            let options: UNAuthorizationOptions = [.alert, .sound, .badge]
            return try await UNUserNotificationCenter.current().requestAuthorization(options: options)
        } catch {
            print("알림 권한 요청 에러: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 특정 할 일(TaskItem)에 대한 예약된 알림 모두 취소 (수정/삭제 시 호출됨)
    func cancelNotifications(for taskID: UUID) {
        let center = UNUserNotificationCenter.current()
        // 7단계 알림 각각에 부여된 식별자(Identifier) 목록 생성
        let identifiers = (0..<7).map { "\(taskID.uuidString)-\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    /// 7단계 중력 알림 스케줄링 로직
    func scheduleSevenStageNotifications(for task: TaskItem, isEnabled: Bool) async {
        // 1. 기존에 예약된 해당 일정의 알림이 있다면 초기화 (중복 방지)
        cancelNotifications(for: task.id)
        
        // 2. 알림이 꺼져 있거나 이미 완료된 항목이면 스케줄링 취소
        guard isEnabled && !task.isDone else { return }
        
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return }
        
        // 7단계 트리거 오프셋 (초 단위)
        let offsets: [TimeInterval] = [
            48 * 3600,  // -48시간
            24 * 3600,  // -24시간
            12 * 3600,  // -12시간
            6 * 3600,   // -6시간
            2 * 3600,   // -2시간
            1 * 3600,   // -1시간
            0.5 * 3600  // -30분
        ]
        
        let content = UNMutableNotificationContent()
        content.title = "Time Gravity"
        content.body = "\(task.title) 마감이 다가오고 있어요."
        content.sound = .default
        
        for (index, offset) in offsets.enumerated() {
            let triggerDate = task.deadline.addingTimeInterval(-offset)
            
            // 💡 [핵심 버그 해결]
            // 계산된 알림 시간(triggerDate)이 현재 시간(Date())보다 미래일 때만 알림을 등록합니다.
            // 과거 시간으로 등록하면 즉시 모든 알림이 한꺼번에 울리는 버그를 방지합니다.
            if triggerDate > Date() {
                let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: triggerDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                
                // 식별자를 통해 알림별로 고유 ID 부여 (나중에 개별 취소를 위해)
                let request = UNNotificationRequest(
                    identifier: "\(task.id.uuidString)-\(index)",
                    content: content,
                    trigger: trigger
                )
                
                do {
                    try await center.add(request)
                    print("알림 예약 성공: \(task.title) - \(triggerDate)")
                } catch {
                    print("알림 예약 실패: \(error.localizedDescription)")
                }
            }
        }
    }
}
