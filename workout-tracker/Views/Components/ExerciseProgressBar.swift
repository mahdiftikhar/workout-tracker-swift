import SwiftData
import SwiftUI

private enum ProgressState {
    case completedAll
    case inProgress(ExerciseLevel)
    case empty

    init(for exercise: Exercise) {
        if exercise.nextLevel == nil && exercise.levelCompletionPercentage >= 1.0 {
            self = .completedAll
        } else if let level = exercise.currentLevel {
            self = .inProgress(level)
        } else {
            self = .empty
        }
    }
}

struct ExerciseProgressBar: View {
    let exercise: Exercise

    private var currentLevel: ExerciseLevel? {
        exercise.currentLevel
    }

    private var progressState: ProgressState {
        ProgressState(for: exercise)
    }

    var body: some View {
        switch progressState {
        case .completedAll:
            maxLevelView
        case .inProgress(let level):
            progressView(for: level)
        case .empty:
            EmptyView()
        }
    }

    // MARK: - Subviews -

    private var maxLevelView: some View {
        HStack {
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(.green)
            Text("Max Level Achieved!")
                .font(.subheadline)
                .bold()
                .foregroundStyle(.green)
        }
        .padding(.vertical, 8)
    }

    private func progressView(for level: ExerciseLevel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            progressHeader(for: level)
            progressBar
            remainingRepsText(for: level)
        }
    }

    private func progressHeader(for level: ExerciseLevel) -> some View {
        HStack {
            Text("Progress in \(level.name)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(progressPercentageText)
                .font(.subheadline)
                .bold()
                .foregroundStyle(.blue)
        }
    }

    private var progressBar: some View {
        ProgressView(value: min(exercise.levelCompletionPercentage, 1.0))
            .progressViewStyle(.linear)
            .tint(.blue)
    }

    @ViewBuilder
    private func remainingRepsText(for level: ExerciseLevel) -> some View {
        if let personalBest = exercise.personalBest {
            let message = level.getstatusMessage(for: personalBest)

            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                    .font(.caption)
                Text(message)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        } else {
            Text("No Workouts Recorded").font(.caption)
        }
    }

    // MARK: - Helper Methods

    private var progressPercentageText: String {
        let percentage = min(exercise.levelCompletionPercentage * 100, 100)
        return "\(Int(percentage))%"
    }
}

// MARK: - Preview

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self,
        ExerciseLevel.self,
        WorkoutSession.self,
        WorkoutSet.self,
        configurations: config
    )

    let sampleExercise = Exercise(name: "Push-ups")
    sampleExercise.desc = "Do as many push-ups as you can!"

    let beginnerLevel = ExerciseLevel(name: "Beginner", goalReps: 100, order: 0)
    let intermediateLevel = ExerciseLevel(name: "Intermediate", goalReps: 500, order: 1)
    let advancedLevel = ExerciseLevel(name: "Advanced", goalReps: 1000, order: 2)

    sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel]
    //    sampleExercise.levels = [beginnerLevel]
    sampleExercise.totalReps = 101
    sampleExercise.currentLevelIndex = 1

    return NavigationStack {
        ExerciseProgressBar(exercise: sampleExercise)
            .padding(.horizontal)
    }
    .modelContainer(container)
}
