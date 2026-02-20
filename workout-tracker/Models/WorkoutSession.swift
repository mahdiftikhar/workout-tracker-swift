import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var date: Date
    var levelIndex: Int

    var exercise: Exercise?

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.workout)
    var sets: [WorkoutSet]

    var totalSeconds: Double {
        sets.reduce(0) { $0 + $1.duration }
    }

    var totalReps: Int {
        sets.reduce(0) { $0 + $1.reps }
    }

    init(
        levelIndex: Int,
        id: UUID = UUID(),
        date: Date = Date(),
        exercise: Exercise? = nil,
        sets: [WorkoutSet] = []
    ) {
        self.id = id
        self.date = date
        self.levelIndex = levelIndex
        self.exercise = exercise
        self.sets = sets
    }
}
