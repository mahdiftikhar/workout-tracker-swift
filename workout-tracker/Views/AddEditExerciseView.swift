import SwiftData
import SwiftUI

struct AddEditExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let exerciseToEdit: Exercise?

    // Form state
    @State private var name: String = ""
    @State private var descriptionText: String = ""
    @State private var levels: [LevelRow] = []

    @State private var showingError = false
    @State private var errorMessage = ""

    // For level editing
    struct LevelRow: Identifiable {
        let id = UUID()
        var name: String
        var goalReps: String  // as string for TextField

        var goalRepsInt: Int? {
            Int(goalReps)
        }
    }

    init(exercise: Exercise? = nil) {
        self.exerciseToEdit = exercise
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Exercise Details") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)

                    TextField("Description (optional)", text: $descriptionText, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("Levels") {
                    if levels.isEmpty {
                        Text("Add at least one level")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(levels.indices, id: \.self) { index in
                            LevelEntryView(level: $levels[index])
                        }
                        .onDelete(perform: deleteLevel)
                        .onMove(perform: moveLevel)
                    }

                    Button {
                        addNewLevel()
                    } label: {
                        Label("Add Level", systemImage: "plus.circle")
                    }
                }
            }
            .navigationTitle(exerciseToEdit == nil ? "Add Exercise" : "Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveExercise()
                    }
                    .disabled(!isFormValid)
                }
            }
            .alert("Invalid Input", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                loadExerciseIfEditing()
            }
        }
    }

    private var isFormValid: Bool {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        guard !levels.isEmpty else { return false }
        // All levels must have non-empty name and valid positive goal reps
        for level in levels {
            if level.name.trimmingCharacters(in: .whitespaces).isEmpty { return false }
            guard let reps = level.goalRepsInt, reps > 0 else { return false }
        }
        // Ensure goal reps are increasing (cumulative will be computed)
        // We'll just ensure each level's goal reps > 0
        return true
    }

    private func loadExerciseIfEditing() {
        guard let exercise = exerciseToEdit else { return }
        name = exercise.name
        descriptionText = exercise.desc ?? ""

        // Load levels sorted by order
        let sortedLevels = exercise.levels.sorted { $0.order < $1.order }
        levels = sortedLevels.map { level in
            // goalReps is incremental, not cumulative
            LevelRow(name: level.name, goalReps: String(level.goalReps))
        }
    }

    private func addNewLevel() {
        let newLevel = LevelRow(name: "", goalReps: "")
        levels.append(newLevel)
    }

    private func deleteLevel(at offsets: IndexSet) {
        levels.remove(atOffsets: offsets)
    }

    private func moveLevel(from source: IndexSet, to destination: Int) {
        levels.move(fromOffsets: source, toOffset: destination)
    }

    private func saveExercise() {
        // Validate again
        guard isFormValid else {
            errorMessage = "Please fill all required fields correctly."
            showingError = true
            return
        }

        // Validate goal reps are positive integers
        for (index, level) in levels.enumerated() {
            guard let reps = level.goalRepsInt, reps > 0 else {
                errorMessage = "Level \(index + 1) must have a positive integer for goal reps."
                showingError = true
                return
            }
        }

        // Create or update exercise
        let exercise: Exercise
        if let existing = exerciseToEdit {
            exercise = existing
            exercise.name = name.trimmingCharacters(in: .whitespaces)
            exercise.desc =
                descriptionText.trimmingCharacters(in: .whitespaces).isEmpty
                ? nil : descriptionText.trimmingCharacters(in: .whitespaces)

            // Delete existing levels (cascade will delete them)
            // We'll just clear and re-add
            exercise.levels.removeAll()
        } else {
            exercise = Exercise(
                name: name.trimmingCharacters(in: .whitespaces),
                description: descriptionText.trimmingCharacters(in: .whitespaces).isEmpty
                    ? nil : descriptionText.trimmingCharacters(in: .whitespaces)
            )
        }

        // Create levels with cumulative goal reps
        var cumulativeGoal = 0
        for (index, levelRow) in levels.enumerated() {
            let goalReps = levelRow.goalRepsInt!
            cumulativeGoal += goalReps
            let newLevel = ExerciseLevel(
                name: levelRow.name.trimmingCharacters(in: .whitespaces),
                goalReps: goalReps,
                order: index,
                goalRepsCumulative: cumulativeGoal
            )
            newLevel.exercise = exercise
            exercise.levels.append(newLevel)
        }

        // If editing, we need to ensure currentLevelIndex is valid
        if exercise.currentLevelIndex >= exercise.levels.count {
            exercise.currentLevelIndex = max(0, exercise.levels.count - 1)
        }

        if exerciseToEdit == nil {
            modelContext.insert(exercise)
        }

        // Save context
        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
            showingError = true
        }
    }
}

// Subview for each level entry
struct LevelEntryView: View {
    @Binding var level: AddEditExerciseView.LevelRow
    @ViewBuilder
    func styleTextField(_ title: String, _ text: Binding<String>) -> some View {
        TextField(title, text: text)
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray4).opacity(0.5))
            .cornerRadius(8)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                styleTextField("Level Name", $level.name)
                styleTextField("Goal Reps", $level.goalReps).keyboardType(.numberPad)
            }

            Spacer()

            Image(systemName: "line.3.horizontal")
                .foregroundColor(.gray)
                .padding(.leading, 8)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    // Preview for adding new
    return AddEditExerciseView()
        .modelContainer(container)
}
