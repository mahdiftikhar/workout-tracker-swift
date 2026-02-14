import Foundation
import SwiftData

@Model
final class Exercise {
    var id: UUID
    var name: String
    var desc: String?
    var createdAt: Date
    var totalReps: Int  // cached total reps across all workouts
    var currentLevelIndex: Int  // index of current level (0-based)

    @Relationship(deleteRule: .cascade, inverse: \ExerciseLevel.exercise)
    var levels: [ExerciseLevel]

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSession.x)
    var workouts: [WorkoutSession]

    init(
        id: UUID = UUID(),
        name: String,
        description: String? = nil,
        createdAt: Date = Date(),
        totalReps: Int = 0,
        currentLevelIndex: Int = 0,
        levels: [ExerciseLevel] = [],
        workouts: [WorkoutSession] = []
    ) {
        self.id = id
        self.name = name
        self.desc = description
        self.createdAt = createdAt
        self.totalReps = totalReps
        self.currentLevelIndex = currentLevelIndex
        self.levels = levels
        self.workouts = workouts
    }

    // Computed property for current level
    //    var currentLevel: ExerciseLevel? {
    //        guard levels.indices.contains(currentLevelIndex) else { return nil }
    //        return levels[currentLevelIndex]
    //    }

    // Computed property for next level (if any)
    //    var nextLevel: ExerciseLevel? {
    //        guard levels.indices.contains(currentLevelIndex + 1) else { return nil }
    //        return levels[currentLevelIndex + 1]
    //    }

    // Computed property for progress toward next level (0.0 to 1.0)
    //    var progressToNextLevel: Double {
    //        guard let current = currentLevel, let next = nextLevel else { return 1.0 }
    //        let repsInCurrentLevel = totalReps - current.goalRepsCumulative
    //        let repsNeeded = next.goalRepsCumulative - current.goalRepsCumulative
    //        guard repsNeeded > 0 else { return 1.0 }
    //        return Double(repsInCurrentLevel) / Double(repsNeeded)
    //    }

    // Method to update total reps and maybe level up
    func updateTotalReps(additionalReps: Int) {
        totalReps += additionalReps
        // Check if we can level up
        //        while let next = nextLevel, totalReps >= next.goalRepsCumulative {
        //            currentLevelIndex += 1
        //        }
    }
}
