import SwiftData
import SwiftUI

struct ExercisesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    @State private var showingAddExercise = false
    @State private var exerciseToEdit: Exercise?

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Exercises", systemImage: "dumbbell")
        } description: {
            Text("Add your first exercise to start tracking workouts")
        } actions: {
            Button("Add Exercise") {
                showingAddExercise = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    private func deleteButton(for exercise: Exercise) -> some View {
        Button(role: .destructive) {
            deleteExercise(exercise)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    private var listView: some View {
        List {
            ForEach(exercises) { exercise in
                NavigationLink {
                    ExerciseDetailView(exercise: exercise)
                } label: {
                    ExerciseRowView(exercise: exercise)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        deleteExercise(exercise)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        exerciseToEdit = exercise
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.blue)
                }
            }
        }
        .listStyle(.plain)
    }

    var body: some View {
        NavigationStack {
            Group {
                if exercises.isEmpty {
                    emptyStateView
                } else {
                    listView
                }
            }
            .navigationTitle("Exercises")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddExercise = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
             .sheet(isPresented: $showingAddExercise) {
                 AddEditExerciseView()
             }
            // .sheet(item: $exerciseToEdit) { exercise in
            //     AddEditExerciseView(exercise: exercise)
            // }
        }
    }

    private func deleteExercise(_ exercise: Exercise) {
        modelContext.delete(exercise)
    }
}

struct ExerciseRowView: View {
    let exercise: Exercise
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            rowHeader
            rowDetails

            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                    .font(.caption)
                Text("Total Reps: \(exercise.totalReps)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var rowHeader: some View {
        HStack {
            Text(exercise.name)
                .font(.headline)
            Spacer()
            if let currentLevel = exercise.currentLevel {
                Text(currentLevel.name)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2), in: .capsule)
            }
        }
    }

    @ViewBuilder
    private var rowDetails: some View {
        if let nextLevel = exercise.nextLevel {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Progress to \(nextLevel.name)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(exercise.levelCompletionPercentage * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 4)

                ProgressView(value: exercise.levelCompletionPercentage)
                    .progressViewStyle(.linear)
                    .tint(.blue)
                    .frame(height: 20)
            }
        } else {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("Max Level Reached")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }

    
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    // Add sample data for preview
    let sampleExercise = Exercise(name: "Push-ups")
    let sampleExercise2 = Exercise(name: "Squats")

    let beginnerLevel = ExerciseLevel(
        name: "Beginner", goalReps: 100, order: 0, goalRepsCumulative: 0)
    let beginnerLevel2 = ExerciseLevel(
        name: "Beginner", goalReps: 100, order: 0, goalRepsCumulative: 0)
    let intermediateLevel = ExerciseLevel(
        name: "Intermediate", goalReps: 500, order: 1, goalRepsCumulative: 100)
    let advancedLevel = ExerciseLevel(
        name: "Advanced", goalReps: 1000, order: 2, goalRepsCumulative: 600)

    sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel]
    sampleExercise.currentLevelIndex = 0
    sampleExercise.totalReps = 25

    sampleExercise2.levels = [beginnerLevel2]

    container.mainContext.insert(sampleExercise)
    container.mainContext.insert(sampleExercise2)

    return ExercisesListView()
        .modelContainer(container)
}
