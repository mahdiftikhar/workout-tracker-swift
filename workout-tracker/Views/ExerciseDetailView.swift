import SwiftData
import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    @Environment(\.modelContext) private var modelContext
    @Environment(\.displayScale) var displayScale

    @State private var showingWorkoutView = false
    @State private var showingEditView = false
    @State private var showingLevelUpConfirmation = false
    @State private var selectedLevelIndex: Int

    @Query private var allWorkouts: [WorkoutSession]
    private var workouts: [WorkoutSession] {
        allWorkouts.filter { $0.levelIndex == selectedLevelIndex }
    }

    init(exercise: Exercise) {
        self.exercise = exercise
        self._selectedLevelIndex = State(initialValue: exercise.currentLevelIndex)

        let exerciseId = exercise.id
        let filter = #Predicate<WorkoutSession> { workout in workout.exercise?.id == exerciseId }
        _allWorkouts = Query(filter: filter, sort: \.date, order: .reverse)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 38) {
                VStack(spacing: 16) {
                    currentLevelBadge
                    ExerciseProgressBar(for: exercise, levelIndex: selectedLevelIndex)
                }
                levelUpButton
                startWorkoutButton
                statsSection
                graphSection
                workoutHistory
                Spacer(minLength: 40)
            }
            .padding(.vertical)
            .padding(.horizontal)
        }
        .navigationTitle(exercise.name)
        .navigationDestination(isPresented: $showingWorkoutView) {
            WorkoutTrackingView(exercise: exercise)
        }
        .toolbar { toolBarContent }
        .sheet(isPresented: $showingEditView) {
            AddEditExerciseView(exercise: exercise)
        }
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
        return workouts.filter { $0.date >= startOfWeek }
    }

    private var totalWorkouts: Int {
        workouts.count
    }

    private var totalRepsThisWeek: Int {
        workoutsThisWeek.reduce(0) { $0 + $1.totalReps }
    }

    private var maxRepsThisWeek: Int {
        workoutsThisWeek.map(\.totalReps).max() ?? 0
    }

    private var averageRepsPerWorkout: Double {
        guard !workouts.isEmpty else { return 0 }
        let totalReps = workouts.reduce(0) { $0 + $1.totalReps }
        return Double(totalReps) / Double(workouts.count)
    }

    private var estimatedDaysToNextLevel: Int? {
        guard let goalReps = exercise.currentLevel?.goalReps else { return nil }

        let remainingReps = goalReps - exercise.totalReps
        guard remainingReps > 0 else { return 0 }

        // Use the last 7 workouts to estimate rate of change
        let recentWorkouts = workouts.prefix(7)
        guard recentWorkouts.count >= 2 else { return nil }

        // Sort by date to ensure chronological order for rate calculation
        let sortedWorkouts = recentWorkouts.sorted { $0.date < $1.date }

        // Calculate total reps in the recent period
        let totalRepsInPeriod = sortedWorkouts.reduce(0) { $0 + $1.totalReps }

        // Calculate average reps per workout
        let averageRepsPerWorkout = Double(totalRepsInPeriod) / Double(sortedWorkouts.count)
        guard averageRepsPerWorkout > 0 else { return nil }

        // Estimate days to reach goal based on average reps per workout
        let days = Double(remainingReps) / averageRepsPerWorkout
        return max(1, Int(ceil(days)))
    }

    // MARK: - Sub Sections

    @ToolbarContentBuilder
    private var toolBarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button {
                showingEditView = true
            } label: {
                Label("Edit", systemImage: "pencil")
            }
        }
    }

    @ViewBuilder
    private var graphSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Progress History")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)

                Text("\(workouts.count) workout\(workouts.count == 1 ? "" : "s") tracked")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            WorkoutChartView(workouts: workouts)
                .padding(.horizontal, 24)
                .padding(.vertical, 35)
                .background {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color(.secondarySystemBackground).opacity(0.8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(.quaternary, lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
                        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
                }
        }
    }

    @ViewBuilder
    private var workoutHistory: some View {
        // Only show the section if there's data to show
        if !workouts.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                historyHeader
                historyList
            }
        }
    }

    // Sub-component: Clean Header
    private var historyHeader: some View {
        HStack(alignment: .lastTextBaseline) {
            Text("Recent Workouts")
                .font(.title2.bold())

            Spacer()

            if workouts.count > 3 {
                NavigationLink("See All") {
                    WorkoutHistoryView(exercise: exercise, levelIndex: selectedLevelIndex)
                }
                .font(.subheadline)
            }
        }
    }

    private var historyList: some View {
        VStack(spacing: 10) {
            ForEach(Array(workouts.prefix(3))) { workout in
                WorkoutRowView(workout: workout)
            }
        }
    }

    @ViewBuilder
    private var statsSection: some View {
        StatsStackView(
            weekCount: workoutsThisWeek.count, total: totalWorkouts,
            average: averageRepsPerWorkout, daysToNext: estimatedDaysToNextLevel)
    }

    @ViewBuilder
    private var currentLevelBadge: some View {
        HStack {
            if let currentLevel = exercise.currentLevel {
                Picker(currentLevel.name, selection: $selectedLevelIndex) {
                    ForEach(0..<exercise.sortedLevels.count, id: \.self) { index in
                        Text(exercise.sortedLevels[index].name).tag(index)
                    }
                }
                .font(.headline)
                .background(Color.blue.opacity(0.2))
                .clipShape(Capsule())

                Spacer(minLength: 0)
            }
        }
        .padding(.bottom)
    }

    private var startWorkoutButton: some View {
        Button {
            showingWorkoutView = true
        } label: {
            Label("Start Workout", systemImage: "play.circle.fill")
                .font(.title3).fontWeight(.bold)
                .frame(maxWidth: .infinity)
        }
        .controlSize(.large)
        .buttonStyle(.borderedProminent)
    }

    @ViewBuilder
    private var levelUpButton: some View {
        if let currentLevel = exercise.currentLevel,
            let maxReps = exercise.getMaxReps(),
            maxReps >= currentLevel.goalReps,
            let nextLevel = exercise.nextLevel
        {
            Button {
                withAnimation {
                    exercise.currentLevelIndex += 1
                    selectedLevelIndex = exercise.currentLevelIndex
                }
            } label: {
                VStack(spacing: 4) {
                    Text("Level Up Available!")
                        .font(.caption).fontWeight(.bold)
                    Label("Unlock \(nextLevel.name)", systemImage: "star.fill")
                        .font(.title3).fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
            }
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
            .tint(.yellow)
            .foregroundStyle(.black)
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }
}

private struct StatsStackView: View {
    let weekCount: Int
    let total: Int
    let average: Double
    let daysToNext: Int?
    var daysToNextString: String {
        daysToNext.map { "\($0)" } ?? "??"
    }

    private struct statParams {
        let title: String
        let value: String
        let icon: String
        let color: Color
    }

    private var stats: [statParams] {
        [
            statParams(
                title: "Workouts This Week", value: "\(weekCount)", icon: "calendar",
                color: .green),
            statParams(
                title: "Total Workouts", value: "\(total)", icon: "flame.fill",
                color: .orange),
            statParams(
                title: "Average Reps Per Workout", value: "\((average * 10 ).rounded() / 10)",
                icon: "arrow.up.arrow.down", color: .blue),
            statParams(
                title: "Days to Next Level", value: daysToNextString, icon: "clock",
                color: .purple),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.title2)
                .bold()

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 13),
                    GridItem(.flexible(), spacing: 13),
                ], spacing: 13
            ) {
                ForEach(stats, id: \.title) { stat in
                    StatCard(
                        title: stat.title, value: "\(stat.value)", icon: stat.icon,
                        color: stat.color)
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    // Create sample exercise with data
    let sampleExercise = Exercise(name: "Push-ups")
    sampleExercise.desc = "Do as many push-ups as you can!"
    let beginnerLevel = ExerciseLevel(
        name: "Knee Pushups", goalReps: 100, order: 0)
    let intermediateLevel = ExerciseLevel(
        name: "Full Pushups", goalReps: 500, order: 1)
    let advancedLevel = ExerciseLevel(
        name: "One-Arm Pushups", goalReps: 1000, order: 2)
    let postAdvancedLevel = ExerciseLevel(
        name: "One Finger Pushups", goalReps: 1000, order: 2)
    sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel, postAdvancedLevel]
    // sampleExercise.levels = [beginnerLevel]
    sampleExercise.totalReps = 275
    sampleExercise.currentLevelIndex = 1

    // Add sample workouts
    let calendar = Calendar.current
    let today = Date()

    for i in 0..<10 {
        let workout = WorkoutSession(
            levelIndex: 0,
            date: calendar.date(byAdding: .day, value: -i, to: today)!
        )
        workout.exercise = sampleExercise

        // Add some sets
        for setNum in 0..<3 {
            let set = WorkoutSet(
                reps: Int.random(in: 10...20), duration: 60 + Double(setNum) * 10, order: setNum)
            set.workout = workout
            workout.sets.append(set)
        }

        container.mainContext.insert(workout)
    }

    for i in 0..<20 {
        let workout = WorkoutSession(
            levelIndex: sampleExercise.currentLevelIndex,
            date: calendar.date(byAdding: .day, value: -i, to: today)!
        )
        workout.exercise = sampleExercise

        // Add some sets
        for setNum in 0..<3 {
            let set = WorkoutSet(
                reps: Int.random(in: 20...40), duration: 60 + Double(setNum) * 10, order: setNum)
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
