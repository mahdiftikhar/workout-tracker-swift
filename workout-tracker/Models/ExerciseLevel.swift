import Foundation
import SwiftData

@Model
final class ExerciseLevel {
    var id: UUID
    var name: String
    var goalReps: Int  // reps required to complete this level
    var order: Int  // ordering of levels

    // Cumulative goal reps (computed by summing previous levels' goalReps)
    // We'll store this for easier queries
    var goalRepsCumulative: Int {
        goalReps
    }

    var exercise: Exercise?

    init(
        id: UUID = UUID(),
        name: String,
        goalReps: Int,
        order: Int,
        exercise: Exercise? = nil
    ) {
        self.id = id
        self.name = name
        self.goalReps = goalReps
        self.order = order
        self.exercise = exercise
    }

    func getstatusMessage(for personalBest: Int) -> String {
        let remaining = goalReps - personalBest
        if remaining > 0 { return "\(remaining) reps remaining" }
        if remaining < 0 { return "\(-remaining) reps exceeded" }
        return "Goal reached"
    }
}
