import Foundation
import SwiftData
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "Persistence")

extension ModelContext {
    /// Save changes with error logging instead of silent failure.
    /// Use for non-critical saves (settings, preferences) where failure
    /// should be logged but not block the user.
    func saveQuietly(file: String = #file, line: Int = #line) {
        do {
            if hasChanges {
                try save()
            }
        } catch {
            let fileName = (file as NSString).lastPathComponent
            logger.error("ModelContext save failed at \(fileName):\(line) — \(error.localizedDescription)")
        }
    }
}
