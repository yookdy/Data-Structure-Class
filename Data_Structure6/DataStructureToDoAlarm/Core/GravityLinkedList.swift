//
//  GravityLinkedList.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//
import Foundation

final class GravityLinkedList {
    private(set) var head: Node?
    private(set) var tail: Node?

    func clear() {
        head = nil
        tail = nil
    }

    func append(_ task: TaskItem) {
        let node = Node(value: task)
        if head == nil {
            head = node
            tail = node
            return
        }
        tail?.next = node
        tail = node
    }

    func rebuildSortedByDeadline(_ tasks: [TaskItem]) {
        clear()
        tasks
            .sorted(by: { lhs, rhs in
                if lhs.deadline == rhs.deadline {
                    return lhs.createdAt < rhs.createdAt
                }
                return lhs.deadline < rhs.deadline
            })
            .forEach { append($0) }
    }

    func toArray() -> [TaskItem] {
        var result: [TaskItem] = []
        var current = head
        while let node = current {
            result.append(node.value)
            current = node.next
        }
        return result
    }

    func update(_ task: TaskItem) {
        var current = head
        while let node = current {
            if node.value.id == task.id {
                node.value = task
                return
            }
            current = node.next
        }
    }

    func remove(taskID: UUID) {
        var current = head
        var previous: Node?

        while let node = current {
            if node.value.id == taskID {
                if previous == nil {
                    head = node.next
                } else {
                    previous?.next = node.next
                }
                if node.next == nil {
                    tail = previous
                }
                return
            }
            previous = node
            current = node.next
        }
    }
}

