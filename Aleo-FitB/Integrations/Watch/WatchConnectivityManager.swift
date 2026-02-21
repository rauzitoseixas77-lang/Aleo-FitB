import Foundation
import WatchConnectivity

@Observable
final class WatchConnectivityManager: NSObject, WCSessionDelegate {
    var isReachable = false
    var lastHeartRate: Double?
    private var session: WCSession?

    func activate() {
        guard WCSession.isSupported() else { return }
        session = WCSession.default
        session?.delegate = self
        session?.activate()
    }

    // MARK: - Send to Watch

    func sendWorkoutStart(workoutName: String, exercises: [String]) {
        guard let session, session.isReachable else { return }
        let message: [String: Any] = [
            "action": "workoutStart",
            "name": workoutName,
            "exercises": exercises,
        ]
        session.sendMessage(message, replyHandler: nil)
    }

    func sendSetUpdate(exerciseName: String, setNumber: Int, totalSets: Int) {
        guard let session, session.isReachable else { return }
        let message: [String: Any] = [
            "action": "setUpdate",
            "exercise": exerciseName,
            "set": setNumber,
            "total": totalSets,
        ]
        session.sendMessage(message, replyHandler: nil)
    }

    func sendRestTimer(seconds: Int) {
        guard let session, session.isReachable else { return }
        session.sendMessage(["action": "restTimer", "seconds": seconds], replyHandler: nil)
    }

    func sendWorkoutEnd() {
        guard let session, session.isReachable else { return }
        session.sendMessage(["action": "workoutEnd"], replyHandler: nil)
    }

    // MARK: - WCSessionDelegate

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            isReachable = session.isReachable
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            isReachable = session.isReachable
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor in
            if let hr = message["heartRate"] as? Double {
                lastHeartRate = hr
            }
        }
    }
}
