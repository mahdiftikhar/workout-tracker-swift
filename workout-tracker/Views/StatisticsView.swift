import SwiftData
import SwiftUI

struct StatisticsView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Exercise.name) private var exercises: [Exercise]
    @Query private var allWorkouts: [WorkoutSession]

    // Computed properties for overall statistics
    private var workoutsThisWeek: [WorkoutSession] {
        let calendar = Calendar.current
        let today = Date()
        guard
            let startOfWeek = calendar.date(
                from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))
        else {
            return []
        }
        return allWorkouts.filter { $0.date >= startOfWeek }
    }

    private var totalWorkoutsThisWeek: Int {
        workoutsThisWeek.count
    }

    private var totalRepsThisWeek: Int {
        workoutsThisWeek.reduce(0) { $0 + $1.totalReps }
    }

    private var totalWorkouts: Int {
        allWorkouts.count
    }

    private var totalReps: Int {
        exercises.reduce(0) { $0 + $1.totalReps }
    }

    private var exercisesCount: Int {
        exercises.count
    }

    private var exercisesWithLevels: Int {
        exercises.filter { $0.levels.count > 0 }.count
    }

    private var maxedOutExercises: Int {
        exercises.filter { $0.nextLevel == nil && $0.levels.count > 0 }.count
    }

    // Calculate days until next level across all exercises (average or closest)
    private var estimatedDaysToNextLevels: [Int] {
        exercises.compactMap { exercise in
            guard let nextLevel = exercise.nextLevel else { return nil }
            let remainingReps = nextLevel.goalRepsCumulative - exercise.totalReps
            guard remainingReps > 0 else { return 0 }

            // Calculate average daily reps from last 7 days for this exercise
            let calendar = Calendar.current
            let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            let recentWorkouts = allWorkouts.filter {
                $0.exercise?.id == exercise.id && $0.date >= sevenDaysAgo
            }
            let totalRepsLast7Days = recentWorkouts.reduce(0) { $0 + $1.totalReps }

            // If no workouts in last 7 days, return nil
            guard totalRepsLast7Days > 0 else { return nil }

            let averageDailyReps = Double(totalRepsLast7Days) / 7.0
            guard averageDailyReps > 0 else { return nil }

            let days = Double(remainingReps) / averageDailyReps
            return max(1, Int(ceil(days)))
        }
    }

    // Closest exercise to level up
    private var closestExerciseToLevelUp: (exercise: Exercise, days: Int)? {
        let exercisesWithEstimates = exercises.compactMap { exercise -> (Exercise, Int)? in
            guard let nextLevel = exercise.nextLevel else { return nil }
            let remainingReps = nextLevel.goalRepsCumulative - exercise.totalReps
            guard remainingReps > 0 else { return (exercise, 0) }

            let calendar = Calendar.current
            let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            let recentWorkouts = allWorkouts.filter {
                $0.exercise?.id == exercise.id && $0.date >= sevenDaysAgo
            }
            let totalRepsLast7Days = recentWorkouts.reduce(0) { $0 + $1.totalReps }

            guard totalRepsLast7Days > 0 else { return nil }

            let averageDailyReps = Double(totalRepsLast7Days) / 7.0
            guard averageDailyReps > 0 else { return nil }

            let days = Double(remainingReps) / averageDailyReps
            return (exercise, max(1, Int(ceil(days))))
        }

        return exercisesWithEstimates.min(by: { $0.days < $1.days })
    }

    // Weekly trend data for chart
    private var weeklyTrendData: [(day: String, reps: Int)] {
        let calendar = Calendar.current
        let today = Date()

        var result: [(day: String, reps: Int)] = []

        // Get last 7 days including today
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else {
                continue
            }
            let startOfDay = calendar.startOfDay(for: date)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay

            let dayWorkouts = allWorkouts.filter { workout in
                workout.date >= startOfDay && workout.date < endOfDay
            }

            let totalReps = dayWorkouts.reduce(0) { $0 + $1.totalReps }

            let dayName: String
            if dayOffset == 0 {
                dayName = "Today"
            } else if dayOffset == 1 {
                dayName = "Yesterday"
            } else {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "EEE"
                dayName = dateFormatter.string(from: date)
            }

            result.append((day: dayName, reps: totalReps))
        }

        return result.reversed()  // Oldest to newest
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with overall stats
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Overall Statistics")
                            .font(.title2)
                            .bold()

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                            ],
                            spacing: 16
                        ) {
                            StatCard(
                                title: "Total Exercises",
                                value: "\(exercisesCount)",
                                icon: "dumbbell.fill",
                                color: .blue
                            )

                            StatCard(
                                title: "Total Workouts",
                                value: "\(totalWorkouts)",
                                icon: "flame.fill",
                                color: .orange
                            )

                            StatCard(
                                title: "Total Reps",
                                value: "\(totalReps)",
                                icon: "repeat",
                                color: .green
                            )

                            StatCard(
                                title: "Maxed Out",
                                value: "\(maxedOutExercises)",
                                icon: "checkmark.seal.fill",
                                color: .purple
                            )
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    // This week's stats
                    VStack(alignment: .leading, spacing: 16) {
                        Text("This Week")
                            .font(.title2)
                            .bold()

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                            ],
                            spacing: 16
                        ) {
                            StatCard(
                                title: "Workouts",
                                value: "\(totalWorkoutsThisWeek)",
                                icon: "calendar",
                                color: .blue
                            )

                            StatCard(
                                title: "Total Reps",
                                value: "\(totalRepsThisWeek)",
                                icon: "repeat",
                                color: .orange
                            )

                            if let closest = closestExerciseToLevelUp {
                                StatCard(
                                    title: "Next Level Up",
                                    value: "\(closest.days)",
                                    subtitle: closest.exercise.name,
                                    icon: "target",
                                    color: .green
                                )
                            } else {
                                StatCard(
                                    title: "Next Level Up",
                                    value: "?",
                                    subtitle: "Need more data",
                                    icon: "questionmark.circle",
                                    color: .gray
                                )
                            }

                            if !estimatedDaysToNextLevels.isEmpty {
                                let avgDays =
                                    estimatedDaysToNextLevels.reduce(0, +)
                                    / estimatedDaysToNextLevels.count
                                StatCard(
                                    title: "Avg Days to Level",
                                    value: "\(avgDays)",
                                    icon: "chart.line.uptrend.xyaxis",
                                    color: .purple
                                )
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    // Weekly trend chart
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Weekly Trend")
                            .font(.title2)
                            .bold()

                        if weeklyTrendData.isEmpty || weeklyTrendData.allSatisfy({ $0.reps == 0 }) {
                            VStack(spacing: 12) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                                Text("No workout data this week")
                                    .foregroundColor(.secondary)
                                Text("Complete a workout to see your trend")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .bottom, spacing: 8) {
                                    ForEach(weeklyTrendData, id: \.day) { dayData in
                                        VStack {
                                            Text("\(dayData.reps)")
                                                .font(.caption2)
                                                .bold()
                                                .padding(.bottom, 2)

                                            Rectangle()
                                                .fill(Color.blue)
                                                .frame(
                                                    width: 24,
                                                    height: CGFloat(min(120, dayData.reps * 2))
                                                )
                                                .clipShape(RoundedRectangle(cornerRadius: 4))

                                            Text(dayData.day)
                                                .font(.caption2)
                                                .frame(width: 40)
                                                .multilineTextAlignment(.center)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                                .padding()

                                Text("Daily reps over the past week")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                            }
                            .frame(maxWidth: .infinity)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal)

                    // Exercises progress
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Exercise Progress")
                                .font(.title2)
                                .bold()

                            Spacer()

                            if exercises.count > 3 {
                                NavigationLink {
                                    ExercisesListView()
                                } label: {
                                    Text("See All")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                            }
                        }

                        if exercises.isEmpty {
                            ContentUnavailableView {
                                Label("No Exercises", systemImage: "dumbbell")
                            } description: {
                                Text("Add exercises to start tracking progress")
                            }
                            .padding(.vertical, 40)
                        } else {
                            ForEach(exercises.prefix(3)) { exercise in
                                ExerciseProgressRow(exercise: exercise)
                                    .padding(.vertical, 4)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// Subview for exercise progress row
struct ExerciseProgressRow: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(exercise.name)
                    .font(.headline)

                Spacer()

                if let currentLevel = exercise.currentLevel {
                    Text(currentLevel.name)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .clipShape(Capsule())
                }
            }

            if let nextLevel = exercise.nextLevel {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Progress to \(nextLevel.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        Text("\(Int(exercise.progressToNextLevel * 100))%")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    ProgressView(value: exercise.progressToNextLevel)
                        .progressViewStyle(.linear)
                        .tint(.blue)

                    let remainingReps = nextLevel.goalRepsCumulative - exercise.totalReps
                    Text("\(remainingReps) reps remaining")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.green)
                    Text("Max Level Achieved")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }

            HStack {
                Image(systemName: "flame.fill")
                    .font(.caption)
                    .foregroundColor(.orange)
                Text("Total Reps: \(exercise.totalReps)")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if let description = exercise.desc, !description.isEmpty {
                    Text(description)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// Reusable stat card
struct StatCard: View {
    let title: String
    let value: String
    var subtitle: String?
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundColor(color)

                Spacer()
            }

            Text(value)
                .font(.title2)
                .bold()
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary.opacity(0.8))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(1)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    // Add sample data
    let exercise1 = Exercise(name: "Push-ups")
    let exercise2 = Exercise(name: "Squats")
    let exercise3 = Exercise(name: "Pull-ups")

    let beginnerLevel = ExerciseLevel(
        name: "Beginner", goalReps: 100, order: 0, goalRepsCumulative: 0
    )
    let intermediateLevel = ExerciseLevel(
        name: "Intermediate", goalReps: 500, order: 1, goalRepsCumulative: 100
    )

    exercise1.levels = [beginnerLevel, intermediateLevel]
    exercise1.totalReps = 75
    exercise1.currentLevelIndex = 0

    exercise2.levels = [beginnerLevel]
    exercise2.totalReps = 120
    exercise2.currentLevelIndex = 1  // Maxed out

    exercise3.levels = [beginnerLevel, intermediateLevel]
    exercise3.totalReps = 45
    exercise3.currentLevelIndex = 0

    container.mainContext.insert(exercise1)
    container.mainContext.insert(exercise2)
    container.mainContext.insert(exercise3)

    // Add some sample workouts
    let calendar = Calendar.current
    let today = Date()

    for i in 0..<5 {
        let workout = WorkoutSession(
            date: calendar.date(byAdding: .day, value: -i, to: today)!,
            totalReps: 30 + i * 5
        )
        workout.exercise = [exercise1, exercise2, exercise3].randomElement()!
        container.mainContext.insert(workout)
    }

    return StatisticsView()
        .modelContainer(container)
}
