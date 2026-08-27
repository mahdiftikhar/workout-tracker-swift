import SwiftData
import SwiftUI

private func isNonEmptyString(_ string: String) -> Bool {
    !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

enum ValidationError: LocalizedError {
    case emptyFields
    case invalidReps(levelIndex: Int)

    var errorDescription: String? {
        switch self {
        case .emptyFields: return "Please fill all the required fields correctly"
        case .invalidReps(let index): return "Level \(index + 1) must have a positive value"
        }
    }
}

struct LevelRow: Identifiable {
    let id = UUID()
    var name: String
    var goalReps: String  // as string for TextField

    var goalRepsInt: Int? {
        Int(goalReps)
    }
}

/// Validates that all levels in the provided list have a positive goal reps value.
///
/// This function iterates through each `LevelRow` in the array and checks if its
/// `goalRepsInt` (the integer representation of the goal reps string) is greater than zero.
/// If any level has a non-positive (zero or negative) goal reps value, the function
/// returns `false`. Otherwise, it returns `true`.
///
/// - Parameter levelRowList: An array of `LevelRow` objects to validate.
/// - Returns: `true` if every level has a positive goal reps value; otherwise, `false`.
private func validatePositiveGoalReps(levels levelRowList: [LevelRow]) -> Bool {
    for level in levelRowList {
        if let reps = level.goalRepsInt, reps <= 0 {
            return false
        }
    }
    return true
}

/// Adjusts the current level index to ensure it remains within valid bounds.
///
/// This function ensures that the current level index is valid for the given number of levels.
/// If the index is less than the count, it returns the index unchanged.
/// If the index is greater than or equal to the count (which can happen when levels are removed),
/// it returns the last valid index (count - 1), or 0 if there are no levels.
///
/// - Parameters:
///   - index: The original current level index to adjust.
///   - count: The total number of levels available.
/// - Returns: A valid index within the range [0, count - 1], or 0 if count is 0.
private func getAdjustedCurrentLevelIndex(index: Int, count: Int) -> Int {
    guard index >= count else { return index }
    return max(0, count - 1)
}

// MARK: Main View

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
    @State private var selectedLevelIndex: Int = 0

    init(exercise: Exercise? = nil) {
        self.exerciseToEdit = exercise
        if let exercise {
            self.selectedLevelIndex = exercise.currentLevelIndex
        }
    }

    // MARK: - View Body -

    var body: some View {
        NavigationStack {
            Form {
                exerciseDetailsSection
                currentLevelSelector
                levelsDetailsSections
            }
            .navigationTitle(exerciseToEdit == nil ? "Add Exercise" : "Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                toolBarButtons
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

    // MARK: - View Buidling Blocks

    @ViewBuilder
    private var currentLevelSelector: some View {
        if let exercise = exerciseToEdit {
            Picker("Current Level", selection: $selectedLevelIndex) {
                ForEach(0..<exercise.sortedLevels.count, id: \.self) { index in
                    Text(exercise.sortedLevels[index].name).tag(index)
                }
            }
            .pickerStyle(.inline)
        }
    }

    @ViewBuilder
    private var exerciseDetailsSection: some View {
        Section("Exercise Details") {
            TextField("Name", text: $name)
                .textInputAutocapitalization(.words)

            TextField("Description (optional)", text: $descriptionText, axis: .vertical)
                .lineLimit(2...4)
        }
    }

    @ViewBuilder
    private var levelsDetailsSections: some View {
        Section("Levels") {
            if levels.isEmpty {
                Text("Add at least one level")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                List($levels, editActions: .all) { $level in
                    LevelEntryView(level: $level)
                }
            }

            Button {
                addNewLevel()
            } label: {
                Label("Add Level", systemImage: "plus.circle")
            }
        }
    }

    @ToolbarContentBuilder
    var toolBarButtons: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
                dismiss()
            }
        }

        ToolbarItem(placement: .confirmationAction) {
            Button("Save") {
                saveExercise()
                dismiss()
            }
            .disabled(!isFormValid)
        }
    }

    // MARK: - Helpers and functions

    private var isFormValid: Bool {
        return (try? validateForm()) != nil
    }

    private func loadExerciseIfEditing() {
        guard let exercise = exerciseToEdit else { return }
        name = exercise.name
        descriptionText = exercise.desc ?? ""
        levels = exercise.sortedLevels.map { level in
            LevelRow(name: level.name, goalReps: String(level.goalReps))
        }
        selectedLevelIndex = exercise.currentLevelIndex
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

    private func validateForm() throws {
        guard isNonEmptyString(name) && !levels.isEmpty else {
            throw ValidationError.emptyFields
        }

        for (index, level) in levels.enumerated() {
            guard isNonEmptyString(level.name) else {
                throw ValidationError.emptyFields
            }
            guard let reps = level.goalRepsInt, reps > 0 else {
                throw ValidationError.invalidReps(levelIndex: index)
            }
        }
    }

    private func saveExercise() {
        do {
            try validateForm()

            let trimmedName = name.trimmingCharacters(in: .whitespaces)
            let trimmedDescriptionText = descriptionText.trimmingCharacters(in: .whitespaces)
            let exercise: Exercise

            if let existing = exerciseToEdit {
                exercise = existing
                exercise.name = trimmedName
                exercise.desc = trimmedDescriptionText.isEmpty ? nil : trimmedDescriptionText
                exercise.currentLevelIndex = selectedLevelIndex
                exercise.levels.removeAll()
            } else {
                exercise = Exercise(name: trimmedName, description: trimmedDescriptionText)
            }

            exercise.levels = levels.enumerated()
                .map { index, level in
                    ExerciseLevel(
                        name: level.name.trimmingCharacters(in: .whitespaces),
                        goalReps: level.goalRepsInt!,
                        order: index
                    )
                }

            exercise.currentLevelIndex = getAdjustedCurrentLevelIndex(
                index: exercise.currentLevelIndex, count: exercise.levels.count)

            if exerciseToEdit == nil {
                modelContext.insert(exercise)
            }

            try modelContext.save()
        } catch let error as ValidationError {
            errorMessage = error.errorDescription ?? "Unkown Error"
            showingError = true
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
            showingError = true
        }
    }
}

// MARK: Subview for each level entry

struct LevelEntryView: View {
    @Binding var level: LevelRow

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
