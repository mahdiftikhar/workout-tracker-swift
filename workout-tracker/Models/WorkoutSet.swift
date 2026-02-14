import Foundation
import SwiftData

@Model
final class WorkoutSet {
    var id: UUID
    var reps: Int
    var duration: TimeInterval  // in seconds
    var order: Int  // set number

    @Relationship(inverse: \WorkoutSession.sets)
    var workout: WorkoutSession?

    init(
        id: UUID = UUID(),
        reps: Int,
        duration: TimeInterval,
        order: Int,
        workout: WorkoutSession? = nil
    ) {
        self.id = id
        self.reps = reps
        self.duration = duration
        self.order = order
        self.workout = workout
    }
}
