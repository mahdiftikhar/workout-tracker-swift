import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var date: Date
    var totalReps: Int  // sum of reps in all sets

    @Relationship(inverse: \Exercise.workouts)
    var exercise: Exercise?

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.workout)
    var sets: [WorkoutSet]

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        totalReps: Int = 0,
        exercise: Exercise? = nil,
        sets: [WorkoutSet] = []
    ) {
        self.id = id
        self.date = date
        self.totalReps = totalReps
        self.exercise = exercise
        self.sets = sets
    }

    // Recalculate total reps from sets
    func recalculateTotalReps() {
        totalReps = sets.reduce(0) { $0 + $1.reps }
    }
}
