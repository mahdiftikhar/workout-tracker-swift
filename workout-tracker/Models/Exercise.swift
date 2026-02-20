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

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSession.exercise)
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

    var sortedLevels: [ExerciseLevel] {
        levels.sorted { $0.order < $1.order }
    }

    var currentLevel: ExerciseLevel? {
        guard levels.indices.contains(currentLevelIndex) else { return nil }
        return sortedLevels[currentLevelIndex]
    }

    var nextLevel: ExerciseLevel? {
        guard levels.indices.contains(currentLevelIndex + 1) else { return nil }
        return sortedLevels[currentLevelIndex + 1]
    }

    func getMaxReps(forLevelIndex levelIndex: Int? = nil) -> Int? {
        let filteredWorkouts: [WorkoutSession]
        if let levelIndex = levelIndex {
            filteredWorkouts = workouts.filter { $0.levelIndex == levelIndex }
        } else {
            filteredWorkouts = workouts.filter { $0.levelIndex == currentLevelIndex }
        }
        return filteredWorkouts.map(\.totalReps).max()
    }

    func getLevelProgressPercentage(forLevelIndex levelIndex: Int? = nil) -> Double {
        guard let best = getMaxReps(forLevelIndex: levelIndex), let level = currentLevel else {
            return 0
        }
        return Double(best) / Double(level.goalReps)
    }

    func resetTotalReps() {
        totalReps = 0
    }
}
