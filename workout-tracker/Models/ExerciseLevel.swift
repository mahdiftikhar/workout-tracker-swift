import Foundation
import SwiftData

@Model
final class ExerciseLevel {
    var id: UUID
    var name: String
    var goalReps: Int  // reps required to reach this level (cumulative from previous levels?)
    var order: Int  // ordering of levels

    // Cumulative goal reps (computed by summing previous levels' goalReps)
    // We'll store this for easier queries
    var goalRepsCumulative: Int

    @Relationship(inverse: \Exercise.levels)
    var exercise: Exercise?

    init(
        id: UUID = UUID(),
        name: String,
        goalReps: Int,
        order: Int,
        goalRepsCumulative: Int,
        exercise: Exercise? = nil
    ) {
        self.id = id
        self.name = name
        self.goalReps = goalReps
        self.order = order
        self.goalRepsCumulative = goalRepsCumulative
        self.exercise = exercise
    }
}
