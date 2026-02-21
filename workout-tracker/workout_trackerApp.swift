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

    @State private var isShowingLaunchView = true

    var body: some Scene {
        WindowGroup {
            Group {  // Group is lighter than ZStack for simple if/else logic
                if isShowingLaunchView {
                    LaunchView()
                        .transition(.opacity.combined(with: .scale(scale: 1.1)))
                } else {
                    ContentView()
                        // Data is injected as soon as the main app view exists
                        .task {
                            injectInitialDataIfNeeded()
                        }
                }
            }
            .onAppear {
                startAppFlow()
            }
        }
        .modelContainer(sharedModelContainer)
    }

    private func startAppFlow() {
        Task {
            // 1. Wait for a minimum time so the brand is seen (e.g. 1 second)
            // 1,000,000,000 nanoseconds = 1 second
            try? await Task.sleep(nanoseconds: 500_000_000)

            // 2. Perform the transition
            withAnimation(.easeInOut(duration: 0.5)) {
                isShowingLaunchView = false
            }
        }
    }

    private func injectInitialDataIfNeeded() {
        let context = sharedModelContainer.mainContext

        // Check if we already have exercises
        let descriptor = FetchDescriptor<Exercise>()
        do {
            let existingExercises = try context.fetch(descriptor)
            if !existingExercises.isEmpty {
                return
            }
        } catch {
            print("Error checking for existing exercises: \(error)")
            return
        }

        print("Injecting initial exercise data...")

        guard let url = Bundle.main.url(forResource: "exercises", withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else {
            print("Could not find or load exercises.json from bundle")
            return
        }

        let decoder = JSONDecoder()
        do {
            let initialExercises = try decoder.decode([InitialExercise].self, from: data)

            for initialExercise in initialExercises {
                let exercise = Exercise(
                    name: initialExercise.name,
                    description: nil
                )

                context.insert(exercise)

                for initialLevel in initialExercise.levels {
                    let level = ExerciseLevel(
                        name: initialLevel.name,
                        goalReps: initialLevel.goalReps,
                        order: initialLevel.order,
                        exercise: exercise
                    )
                    exercise.levels.append(level)
                }
            }

            try context.save()
            print("Initial data injected successfully")
        } catch {
            print("Error decoding or saving initial data: \(error)")
        }
    }

    // MARK: - Decodable Helpers

    private struct InitialExercise: Decodable {
        let name: String
        let levels: [InitialLevel]
    }

    private struct InitialLevel: Decodable {
        let name: String
        let goalReps: Int
        let order: Int
    }
}
