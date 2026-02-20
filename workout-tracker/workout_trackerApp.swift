//
//  workout_trackerApp.swift
//  workout-tracker
//
//  Created by Mahd Iftikhar on 08/02/2026.
//

import SwiftData
import SwiftUI

@main
struct workout_trackerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Exercise.self,
            ExerciseLevel.self,
            WorkoutSession.self,
            WorkoutSet.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    #if targetEnvironment(simulator)
                        injectDummyDataIfNeeded()
                    #endif
                }
        }
        .modelContainer(sharedModelContainer)
    }

    private func injectDummyDataIfNeeded() {
        let context = sharedModelContainer.mainContext

        // Check if we already have exercises
        let descriptor = FetchDescriptor<Exercise>()
        do {
            let existingExercises = try context.fetch(descriptor)
            if !existingExercises.isEmpty {
                print("Database already has data, skipping dummy data injection")
                return
            }
        } catch {
            print("Error checking for existing exercises: \(error)")
            return
        }

        print("Injecting dummy data for simulator...")

        // Create sample exercises
        let pushUps = createSampleExercise(
            name: "Push-ups",
            description: "Classic upper body exercise",
            levels: [
                ("Beginner", 100),
                ("Intermediate", 500),
                ("Advanced", 1000),
                ("Expert", 2000),
            ],
            totalReps: 275,
            currentLevelIndex: 1
        )

        let squats = createSampleExercise(
            name: "Squats",
            description: "Lower body strength builder",
            levels: [
                ("Beginner", 50),
                ("Intermediate", 250),
                ("Advanced", 750),
            ],
            totalReps: 180,
            currentLevelIndex: 0
        )

        let pullUps = createSampleExercise(
            name: "Pull-ups",
            description: "Back and arm strength exercise",
            levels: [
                ("Beginner", 30),
                ("Intermediate", 150),
                ("Advanced", 500),
                ("Expert", 1000),
            ],
            totalReps: 85,
            currentLevelIndex: 0
        )

        let planks = createSampleExercise(
            name: "Planks",
            description: "Core stability exercise (seconds)",
            levels: [
                ("Beginner", 300),  // 5 minutes
                ("Intermediate", 900),  // 15 minutes
                ("Advanced", 1800),  // 30 minutes
            ],
            totalReps: 420,  // 7 minutes
            currentLevelIndex: 0
        )

        // Add sample workouts for push-ups
        addSampleWorkouts(for: pushUps, count: 5, baseReps: 50)

        addSampleWorkouts(for: planks, count: 5, baseReps: 25)

        // Add sample workouts for squats
        addSampleWorkouts(for: squats, count: 3, baseReps: 40)

        // Add sample workouts for pull-ups
        addSampleWorkouts(for: pullUps, count: 4, baseReps: 20)

        // Save all changes
        do {
            try context.save()
            print("Dummy data injected successfully")
        } catch {
            print("Error saving dummy data: \(error)")
        }
    }

    private func createSampleExercise(
        name: String,
        description: String? = nil,
        levels: [(name: String, goalReps: Int)],
        totalReps: Int = 0,
        currentLevelIndex: Int = 0
    ) -> Exercise {
        let exercise = Exercise(
            name: name,
            description: description,
            totalReps: totalReps,
            currentLevelIndex: currentLevelIndex
        )

        // Create levels
        for (index, levelInfo) in levels.enumerated() {
            let level = ExerciseLevel(
                name: levelInfo.name,
                goalReps: levelInfo.goalReps,
                order: index
            )
            level.exercise = exercise
            exercise.levels.append(level)
        }

        sharedModelContainer.mainContext.insert(exercise)
        return exercise
    }

    private func addSampleWorkouts(for exercise: Exercise, count: Int, baseReps: Int) {
        let calendar = Calendar.current
        let today = Date()

        for i in 0..<count {
            let workoutDate = calendar.date(byAdding: .day, value: -i * 2, to: today)!

            // Assign a random level index (mostly current level, sometimes previous levels)
            let levelIndex: Int
            let random = Double.random(in: 0...1)
            if random < 0.7 {
                // 70% chance of current level
                levelIndex = exercise.currentLevelIndex
            } else if exercise.currentLevelIndex > 0 && random < 0.85 {
                // 15% chance of previous level
                levelIndex = Int.random(in: 0..<exercise.currentLevelIndex)
            } else if exercise.currentLevelIndex < exercise.levels.count - 1 {
                // 15% chance of next level (if available)
                levelIndex = exercise.currentLevelIndex + 1
            } else {
                levelIndex = exercise.currentLevelIndex
            }

            let workout = WorkoutSession(
                levelIndex: levelIndex,
                date: workoutDate,
                exercise: exercise
            )

            // Add 3-4 sets per workout
            let numberOfSets = Int.random(in: 3...4)
            var totalRepsInSets = 0

            for setNum in 0..<numberOfSets {
                let reps = Int.random(in: 8...15)
                let duration = TimeInterval.random(in: 45...90)

                let set = WorkoutSet(
                    reps: reps,
                    duration: duration,
                    order: setNum
                )
                set.workout = workout
                workout.sets.append(set)
                totalRepsInSets += reps
            }

            // Update workout total to match sets

            sharedModelContainer.mainContext.insert(workout)
            exercise.workouts.append(workout)
        }
    }
}
