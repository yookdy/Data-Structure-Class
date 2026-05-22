import Foundation

final class Node {
    var value: TaskItem
    var next: Node?

    init(value: TaskItem, next: Node? = nil) {
        self.value = value
        self.next = next
    }
}
