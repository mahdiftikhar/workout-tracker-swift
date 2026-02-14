import SwiftData
import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    @Environment(\.modelContext) private var modelContext
    @Query private var allWorkouts: [WorkoutSession]

    @State private var showingWorkoutView = false
    @State private var showingEditView = false
    @State private var showingLevelUpConfirmation = false

    // Computed properties for stats
    private var workoutsForExercise: [WorkoutSession] {
        allWorkouts.filter { $0.exercise?.id == exercise.id }
            .sorted { $0.date > $1.date }
    }

    private var workoutsThisWeek: [WorkoutSession] {
        let calendar = Calendar.current
        let today = Date()
        guard
            let startOfWeek = calendar.date(
                from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))
        else {
            return []
        }
        return workoutsForExercise.filter { $0.date >= startOfWeek }
    }

    private var totalWorkouts: Int {
        workoutsForExercise.count
    }

    private var totalRepsThisWeek: Int {
        workoutsThisWeek.reduce(0) { $0 + $1.totalReps }
    }

    private var averageRepsPerWorkout: Double {
        guard !workoutsForExercise.isEmpty else { return 0 }
        let totalReps = workoutsForExercise.reduce(0) { $0 + $1.totalReps }
        return Double(totalReps) / Double(workoutsForExercise.count)
    }

    private var estimatedDaysToNextLevel: Int? {
        guard let nextLevel = exercise.nextLevel else { return nil }
        let remainingReps = nextLevel.goalRepsCumulative - exercise.totalReps
        guard remainingReps > 0 else { return 0 }

        // Calculate average daily reps from last 7 days
        let calendar = Calendar.current
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recentWorkouts = workoutsForExercise.filter { $0.date >= sevenDaysAgo }
        let totalRepsLast7Days = recentWorkouts.reduce(0) { $0 + $1.totalReps }

        // If no workouts in last 7 days, return nil (unknown)
        guard totalRepsLast7Days > 0 else { return nil }

        // Average daily reps (total reps / 7)
        let averageDailyReps = Double(totalRepsLast7Days) / 7.0
        guard averageDailyReps > 0 else { return nil }

        let days = Double(remainingReps) / averageDailyReps
        return max(1, Int(ceil(days)))
    }

    // Data for progress chart: array of (date, reps)
    private var chartData: [(date: Date, reps: Int)] {
        workoutsForExercise
            .sorted { $0.date < $1.date }
            .map { ($0.date, $0.totalReps) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header with level info
                VStack(spacing: 12) {
                    HStack {
                        Text(exercise.name)
                            .font(.largeTitle)
                            .bold()

                        Spacer()

                        Button {
                            showingEditView = true
                        } label: {
                            Image(systemName: "pencil")
                                .foregroundColor(.blue)
                        }
                    }

                    if let description = exercise.description, !description.isEmpty {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Current level badge
                    HStack {
                        if let currentLevel = exercise.currentLevel {
                            Text(currentLevel.name)
                                .font(.headline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.2))
                                .clipShape(Capsule())
                        }

                        Spacer()

                        Text("Total Reps: \(exercise.totalReps)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    // Progress to next level
                    if let nextLevel = exercise.nextLevel {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Progress to \(nextLevel.name)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Spacer()

                                Text("\(Int(exercise.progressToNextLevel * 100))%")
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundColor(.blue)
                            }

                            ProgressView(value: exercise.progressToNextLevel)
                                .progressViewStyle(.linear)
                                .tint(.blue)

                            let remainingReps = nextLevel.goalRepsCumulative - exercise.totalReps
                            Text("\(remainingReps) reps remaining")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    } else {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.green)
                            Text("Max Level Achieved!")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(.green)
                        }
                        .padding(.vertical, 8)
                    }
                }
                .padding(.horizontal)

                // Start Workout Button
                Button {
                    showingWorkoutView = true
                } label: {
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .font(.title2)
                        Text("Start Workout")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                .buttonStyle(.plain)

                // Quick Stats
                VStack(alignment: .leading, spacing: 16) {
                    Text("Statistics")
                        .font(.title2)
                        .bold()
                        .padding(.horizontal)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                        ], spacing: 16
                    ) {
                        StatCard(
                            title: "Workouts This Week",
                            value: "\(workoutsThisWeek.count)",
                            icon: "calendar",
                            color: .green
                        )

                        StatCard(
                            title: "Total Workouts",
                            value: "\(totalWorkouts)",
                            icon: "flame.fill",
                            color: .orange
                        )

                        StatCard(
                            title: "Avg Reps/Workout",
                            value: String(format: "%.1f", averageRepsPerWorkout),
                            icon: "chart.bar.fill",
                            color: .purple
                        )

                        if let days = estimatedDaysToNextLevel {
                            StatCard(
                                title: "Days to Next Level",
                                value: "\(days)",
                                icon: "target",
                                color: .blue
                            )
                        } else {
                            StatCard(
                                title: "Days to Next Level",
                                value: "?",
                                subtitle: "Need more data",
                                icon: "questionmark.circle",
                                color: .gray
                            )
                        }
                    }
                    .padding(.horizontal)
                }

                // Progress Graph Placeholder
                VStack(alignment: .leading, spacing: 16) {
                    Text("Progress Over Time")
                        .font(.title2)
                        .bold()
                        .padding(.horizontal)

                    if chartData.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                            Text("No workout data yet")
                                .foregroundColor(.secondary)
                            Text("Complete your first workout to see progress")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                    } else {
                        // Placeholder for chart - will be replaced with Charts framework
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                ForEach(0..<min(7, chartData.count), id: \.self) { i in
                                    VStack {
                                        Text("\(chartData[i].reps)")
                                            .font(.caption2)
                                            .bold()

                                        Rectangle()
                                            .fill(Color.blue)
                                            .frame(
                                                width: 20,
                                                height: CGFloat(min(100, chartData[i].reps)) / 2)

                                        Text(dateFormatter.string(from: chartData[i].date))
                                            .font(.caption2)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .padding()

                            Text("Reps per workout over time")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                        }
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                    }
                }

                // Recent Workouts
                if !workoutsForExercise.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Recent Workouts")
                                .font(.title2)
                                .bold()

                            Spacer()

                            if workoutsForExercise.count > 3 {
                                NavigationLink {
                                    WorkoutHistoryView(exercise: exercise)
                                } label: {
                                    Text("See All")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .padding(.horizontal)

                        ForEach(workoutsForExercise.prefix(3)) { workout in
                            WorkoutRowView(workout: workout)
                                .padding(.horizontal)
                        }
                    }
                }

                Spacer(minLength: 40)
            }
            .padding(.vertical)
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingWorkoutView) {
            WorkoutTrackingView(exercise: exercise)
        }
        .sheet(isPresented: $showingEditView) {
            AddEditExerciseView(exercise: exercise)
        }
        .onAppear {
            // Ensure we fetch workouts for this exercise
            // The @Query already includes all workouts, we filter by exercise id
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }
}

// Helper views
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
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct WorkoutRowView: View {
    let workout: WorkoutSession

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(dateFormatter.string(from: workout.date))
                    .font(.subheadline)
                    .foregroundColor(.primary)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "repeat")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(workout.sets.count) sets")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            HStack {
                Image(systemName: "flame.fill")
                    .font(.caption)
                    .foregroundColor(.orange)

                Text("\(workout.totalReps) reps")
                    .font(.headline)

                Spacer()

                if let duration = workoutDuration {
                    HStack(spacing: 4) {
                        Image(systemName: "stopwatch")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(duration)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }

    private var workoutDuration: String? {
        guard !workout.sets.isEmpty else { return nil }
        let totalSeconds = workout.sets.reduce(0) { $0 + $1.duration }
        guard totalSeconds > 0 else { return nil }

        let minutes = Int(totalSeconds) / 60
        let seconds = Int(totalSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    // Create sample exercise with data
    let sampleExercise = Exercise(name: "Push-ups")
    let beginnerLevel = ExerciseLevel(
        name: "Beginner", goalReps: 100, order: 0, goalRepsCumulative: 0)
    let intermediateLevel = ExerciseLevel(
        name: "Intermediate", goalReps: 500, order: 1, goalRepsCumulative: 100)
    let advancedLevel = ExerciseLevel(
        name: "Advanced", goalReps: 1000, order: 2, goalRepsCumulative: 600)
    sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel]
    sampleExercise.totalReps = 275
    sampleExercise.currentLevelIndex = 1

    // Add sample workouts
    let calendar = Calendar.current
    let today = Date()

    for i in 0..<5 {
        let workout = WorkoutSession(
            date: calendar.date(byAdding: .day, value: -i, to: today)!, totalReps: 50 + i * 10)
        workout.exercise = sampleExercise

        // Add some sets
        for setNum in 0..<3 {
            let set = WorkoutSet(
                reps: 15 + setNum * 5, duration: 60 + Double(setNum) * 10, order: setNum)
            set.workout = workout
            workout.sets.append(set)
        }

        container.mainContext.insert(workout)
    }

    return NavigationStack {
        ExerciseDetailView(exercise: sampleExercise)
    }
    .modelContainer(container)
}
