import SwiftData
import SwiftUI

// MARK: - Progress State

private enum ProgressState {
    case completedAll
    case inProgress(ExerciseLevel)
    case empty

    init(for exercise: Exercise) {
        if exercise.nextLevel == nil && exercise.getLevelProgressPercentage() >= 1.0 {
            self = .completedAll
        } else if let level = exercise.currentLevel {
            self = .inProgress(level)
        } else {
            self = .empty
        }
    }
}

// MARK: - Main View

struct ExerciseProgressBar: View {
    let exercise: Exercise
    let levelIndex: Int

    init(for exercise: Exercise, levelIndex: Int? = nil) {
        self.exercise = exercise
        self.levelIndex = levelIndex ?? exercise.currentLevelIndex
    }

    @State private var animatedProgress: Double = 0

    private var progressState: ProgressState {
        ProgressState(for: exercise)
    }

    private var trueProgress: Double {
        min(exercise.getLevelProgressPercentage(forLevelIndex: levelIndex), 1.0)
    }

    private var personalBest: Int? {
        exercise.getMaxReps(forLevelIndex: levelIndex)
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

    // MARK: - Max Level View

    private var maxLevelView: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green, .mint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Max Level Achieved")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.primary)
                Text("You've conquered every level")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground).opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [.green.opacity(0.6), .mint.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: - Progress View

    private func progressView(for level: ExerciseLevel) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            headerRow(for: level)
            trackRow
            footerRow(for: level)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.1)) {
                animatedProgress = trueProgress
            }
        }
        .onChange(of: trueProgress) { _, newValue in
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animatedProgress = newValue
            }
        }
    }

    private func headerRow(for level: ExerciseLevel) -> some View {
        HStack(alignment: .center, spacing: 8) {
            // Level badge
            Text(level.name.uppercased())
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(0.8)
                .foregroundStyle(levelColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(levelColor.opacity(0.15))
                )

            Spacer()

            // Rep progress fraction
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(personalBest ?? 0)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Text("/ \(level.goalReps) reps")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            // Percentage pill
            Text(progressPercentageText)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(levelColor)
                .monospacedDigit()
        }
    }

    private var trackRow: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track background
                Capsule()
                    .fill(Color(.tertiarySystemFill))
                    .frame(height: 10)

                // Filled portion
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: levelGradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(10, geo.size.width * animatedProgress), height: 10)

                // Glow overlay
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.35), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: max(10, geo.size.width * animatedProgress), height: 10)

                // Thumb dot
                Circle()
                    .fill(.white)
                    .frame(width: 14, height: 14)
                    .shadow(color: levelColor.opacity(0.5), radius: 4, x: 0, y: 2)
                    .offset(x: max(0, geo.size.width * animatedProgress - 7))
            }
        }
        .frame(height: 14)
    }

    private func footerRow(for level: ExerciseLevel) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.orange)

            if let personalBest = personalBest {
                Text(level.getstatusMessage(for: personalBest))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            } else {
                Text("No workouts recorded yet")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let next = exercise.nextLevel {
                HStack(spacing: 4) {
                    Text("Next:")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    Text(next.name)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.tertiary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    // MARK: - Helpers

    private var progressPercentageText: String {
        let percentage = min(exercise.getLevelProgressPercentage() * 100, 100)
        return "\(Int(percentage))%"
    }

    /// Color that shifts based on how far along the user is.
    private var levelColor: Color {
        switch animatedProgress {
        case ..<0.4: return .blue
        case ..<0.75: return .orange
        default: return .green
        }
    }

    private var levelGradientColors: [Color] {
        switch animatedProgress {
        case ..<0.4:
            return [.blue, .cyan]
        case ..<0.75:
            return [.orange, .yellow]
        default:
            return [.green, .mint]
        }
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

    // let beginnerLevel = ExerciseLevel(name: "Beginner", goalReps: 100, order: 0)
    // let intermediateLevel = ExerciseLevel(name: "Intermediate", goalReps: 500, order: 1)
    // let advancedLevel = ExerciseLevel(name: "Advanced", goalReps: 1000, order: 2)

    // sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel]
    // sampleExercise.totalReps = 320
    // sampleExercise.currentLevelIndex = 1

    return NavigationStack {
        VStack(spacing: 20) {
            ExerciseProgressBar(for: sampleExercise)

            // Max level preview
            // let maxExercise = Exercise(name: "Pull-ups")
            // let _ = {
            //     let lvl = ExerciseLevel(name: "Advanced", goalReps: 100, order: 0)
            //     maxExercise.levels = [lvl]
            //     maxExercise.totalReps = 100
            //     maxExercise.currentLevelIndex = 0
            //     container.mainContext.insert(maxExercise)
            // }()
            // ExerciseProgressBar(exercise: maxExercise)
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
    .modelContainer(container)
}
