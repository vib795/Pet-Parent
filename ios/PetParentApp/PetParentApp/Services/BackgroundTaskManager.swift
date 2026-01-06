import Foundation
import BackgroundTasks
import SwiftData

class BackgroundTaskManager {
    static let shared = BackgroundTaskManager()

    private let recallCheckTaskIdentifier = "com.petparent.recallcheck"

    private init() {}

    // MARK: - Register Tasks
    func registerTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: recallCheckTaskIdentifier,
            using: nil
        ) { task in
            self.handleRecallCheck(task: task as! BGAppRefreshTask)
        }
    }

    // MARK: - Schedule Tasks
    func scheduleRecallCheck() {
        let request = BGAppRefreshTaskRequest(identifier: recallCheckTaskIdentifier)
        // Schedule to run daily
        request.earliestBeginDate = Calendar.current.date(
            byAdding: .hour,
            value: 24,
            to: Date()
        )

        do {
            try BGTaskScheduler.shared.submit(request)
            print("Successfully scheduled recall check background task")
        } catch {
            print("Failed to schedule recall check: \(error)")
        }
    }

    // MARK: - Handle Tasks
    private func handleRecallCheck(task: BGAppRefreshTask) {
        // Schedule next refresh
        scheduleRecallCheck()

        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1

        let operation = RecallCheckOperation()

        task.expirationHandler = {
            queue.cancelAllOperations()
        }

        operation.completionBlock = {
            task.setTaskCompleted(success: !operation.isCancelled)
        }

        queue.addOperation(operation)
    }
}

// MARK: - Recall Check Operation
class RecallCheckOperation: Operation {
    override func main() {
        guard !isCancelled else { return }

        let semaphore = DispatchSemaphore(value: 0)

        Task {
            do {
                let recallService = RecallService.shared
                let newRecalls = try await recallService.fetchRecalls()

                // Check if any recalls match user's pet foods
                if !newRecalls.isEmpty {
                    await self.checkForMatchingRecalls(newRecalls)
                }

                semaphore.signal()
            } catch {
                print("Background recall check failed: \(error)")
                semaphore.signal()
            }
        }

        semaphore.wait()
    }

    private func checkForMatchingRecalls(_ recalls: [RecallItem]) async {
        // In a real app, you'd load the model container and check against user's foods
        // For now, we'll just log
        print("Checked \(recalls.count) recalls in background")

        // If matches found, send notification
        for recall in recalls where recall.affectsUserPets {
            do {
                try await NotificationManager.shared.scheduleRecallAlert(for: recall)
            } catch {
                print("Failed to schedule recall notification: \(error)")
            }
        }
    }
}
