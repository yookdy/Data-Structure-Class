//
//  TaskMinHeap.swift
//  DataStructureToDoAlarm
//

import Foundation

/// 일정을 마감일 순으로 자동 정렬해주는 최소 힙(Min-Heap) 트리 구조입니다.
struct TaskMinHeap {
    private var elements: [TaskItem] = []
    
    var isEmpty: Bool {
        elements.isEmpty
    }
    
    var count: Int {
        elements.count
    }
    
    /// 배열을 힙 트리 구조로 변환합니다. O(N)
    mutating func buildHeap(from tasks: [TaskItem]) {
        elements = tasks
        for i in stride(from: elements.count / 2 - 1, through: 0, by: -1) {
            heapifyDown(from: i)
        }
    }
    
    /// 새로운 일정을 트리에 삽입합니다. O(log N)
    mutating func insert(_ task: TaskItem) {
        elements.append(task)
        heapifyUp(from: elements.count - 1)
    }
    
    /// 마감이 가장 임박한(루트 노드) 일정을 뽑아냅니다. O(log N)
    mutating func extractMin() -> TaskItem? {
        guard !elements.isEmpty else { return nil }
        if elements.count == 1 {
            return elements.removeFirst()
        }
        
        let minElement = elements[0]
        elements[0] = elements.removeLast()
        heapifyDown(from: 0)
        
        return minElement
    }
    
    /// 힙 트리의 모든 요소를 마감일이 빠른 순서(정렬된 배열)로 반환합니다. O(N log N)
    mutating func toSortedArray() -> [TaskItem] {
        var sorted: [TaskItem] = []
        var tempHeap = self // 값 타입이므로 복사본 생성
        
        while let minTask = tempHeap.extractMin() {
            sorted.append(minTask)
        }
        return sorted
    }
    
    // MARK: - Tree Helper Methods
    private mutating func heapifyUp(from index: Int) {
        var childIndex = index
        let child = elements[childIndex]
        var parentIndex = (childIndex - 1) / 2
        
        while childIndex > 0 && isFirstMoreUrgent(child, than: elements[parentIndex]) {
            elements[childIndex] = elements[parentIndex]
            childIndex = parentIndex
            parentIndex = (childIndex - 1) / 2
        }
        elements[childIndex] = child
    }
    
    private mutating func heapifyDown(from index: Int) {
        var parentIndex = index
        let count = elements.count
        
        while true {
            let leftChildIndex = 2 * parentIndex + 1
            let rightChildIndex = 2 * parentIndex + 2
            var minIndex = parentIndex
            
            if leftChildIndex < count && isFirstMoreUrgent(elements[leftChildIndex], than: elements[minIndex]) {
                minIndex = leftChildIndex
            }
            
            if rightChildIndex < count && isFirstMoreUrgent(elements[rightChildIndex], than: elements[minIndex]) {
                minIndex = rightChildIndex
            }
            
            if minIndex == parentIndex {
                break
            }
            
            elements.swapAt(parentIndex, minIndex)
            parentIndex = minIndex
        }
    }
    
    /// 우선순위 비교: 1순위(마감일 빠른 순), 2순위(생성일 빠른 순)
    private func isFirstMoreUrgent(_ first: TaskItem, than second: TaskItem) -> Bool {
        if first.deadline == second.deadline {
            return first.createdAt < second.createdAt
        }
        return first.deadline < second.deadline
    }
}