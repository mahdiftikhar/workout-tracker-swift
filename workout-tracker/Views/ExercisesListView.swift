import SwiftData
import SwiftUI

struct ExercisesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    @State private var showingAddExercise = false
    @State private var exerciseToEdit: Exercise?
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if exercises.isEmpty {
                    emptyStateView
                } else {
                    listView
                }
            }
            .navigationTitle("Exercises")
            .navigationDestination(for: Exercise.self) { exercise in
                ExerciseDetailView(exercise: exercise)
            }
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
            .sheet(item: $exerciseToEdit) { exercise in
                AddEditExerciseView(exercise: exercise)
            }
        }
    }

    // MARK - View Building Blocks -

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
        List(exercises) { exercise in
            Button {
                navigationPath.append(exercise)
            } label: {
                ExerciseRowView(exercise: exercise)
            }
            .buttonStyle(.plain)
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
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
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .padding(.top, 8)
    }

    private func deleteExercise(_ exercise: Exercise) {
        modelContext.delete(exercise)
    }
}

struct ExerciseRowView: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            rowHeader.padding(.horizontal, 16)
            rowDetails
        }
        .padding(.vertical, 16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
    }

    @ViewBuilder
    private var rowHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Spacer()
                Text(exercise.name)
                    .font(.system(.title2, weight: .bold))
                    .foregroundStyle(.primary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("total reps")
                    .font(.system(.caption, weight: .medium))
                    .foregroundStyle(.secondary)
                Text("\(exercise.totalReps)")
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
            }
        }
    }

    @ViewBuilder
    private var rowDetails: some View {
        ExerciseProgressBar(exercise: exercise)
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
        name: "Beginner", goalReps: 100, order: 0)
    let beginnerLevel2 = ExerciseLevel(
        name: "Beginner", goalReps: 100, order: 0)
    let intermediateLevel = ExerciseLevel(
        name: "Intermediate", goalReps: 500, order: 1)
    let advancedLevel = ExerciseLevel(
        name: "Advanced", goalReps: 1000, order: 2)

    sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel]
    sampleExercise.currentLevelIndex = 0
    sampleExercise.totalReps = 25

    sampleExercise2.levels = [beginnerLevel2]

    container.mainContext.insert(sampleExercise)
    container.mainContext.insert(sampleExercise2)

    return ExercisesListView()
        .modelContainer(container)
}
