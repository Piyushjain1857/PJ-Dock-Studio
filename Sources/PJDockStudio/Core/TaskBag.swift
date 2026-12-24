import Foundation

/// Thread-safe container that cancels registered background tasks upon release,
/// compatible with macOS 14+ under Swift 6 strict concurrency without `isolated deinit`.
final class TaskBag: @unchecked Sendable {
    private let lock = NSLock()
    private var tasks: [String: Task<Void, Never>] = [:]

    func store(_ task: Task<Void, Never>, forKey key: String = UUID().uuidString) {
        let previous: Task<Void, Never>?
        lock.lock()
        previous = tasks[key]
        tasks[key] = task
        lock.unlock()
        previous?.cancel()
    }

    func cancelAll() {
        let pending: [Task<Void, Never>]
        lock.lock()
        pending = Array(tasks.values)
        tasks.removeAll()
        lock.unlock()
        for task in pending {
            task.cancel()
        }
    }

    deinit {
        cancelAll()
    }
}
