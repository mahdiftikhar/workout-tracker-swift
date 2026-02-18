import SwiftData
import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    @Environment(\.modelContext) private var modelContext
    @Environment(\.displayScale) var displayScale

    @Query private var allWorkouts: [WorkoutSession]

    @State private var showingWorkoutView = false
    @State private var showingEditView = false
    @State private var showingLevelUpConfirmation = false

    @Query private var workouts: [WorkoutSession]

    init(exercise: Exercise) {
        self.exercise = exercise

        let exerciseId = exercise.id
        let filter = #Predicate<WorkoutSession> { workout in
            workout.exercise?.id == exerciseId
        }

        _workouts = Query(filter: filter, sort: \.date, order: .reverse)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 38) {
                VStack(spacing: 16) {
                    currentLevelBadge
                    ExerciseProgressBar(exercise: exercise)
                }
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
        .toolbar { toolBarContent }
        .sheet(isPresented: $showingWorkoutView) {
            // WorkoutTrackingView(exercise: exercise)
        }
        .sheet(isPresented: $showingEditView) {
            AddEditExerciseView(exercise: exercise)
        }
        .onAppear {
            // Ensure we fetch workouts for this exercise
            // The @Query already includes all workouts, we filter by exercise id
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

    // Data for progress chart: array of (date, reps)
    private var chartData: [(date: Date, reps: Int)] {
        workouts
            .sorted { $0.date < $1.date }
            .map { ($0.date, $0.totalReps) }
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
        VStack(alignment: .leading, spacing: 16) {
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

                    Text("Reps per workout over time")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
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
                    Text("Workout History View")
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

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }
}

struct StatCard: View {
    let title: String
    let value: String
    var subtitle: String?
    let icon: String
    let color: Color

    // MARK: - Private Constants
    private let rotationAngle: Double = -15
    private let cornerRadius: CGFloat = 30
    private let backgroundOpacity: Double = 0.8
    private let shadowOpacity: Double = 0.1
    private let shadowRadius: CGFloat = 20
    private let shadowY: CGFloat = 10
    private let titleTracking: CGFloat = 2

    private let iconXOffsetRatio: CGFloat = 0.35
    private let iconYOffsetRatio: CGFloat = -0.05
    private var iconSizeRatio: CGFloat { 1 - iconXOffsetRatio }
    private let iconColorStartOpacity: Double = 0.0
    private let iconColorEndOpacity: Double = 0.9

    // MARK: - Body

    var body: some View {
        // Use GeometryReader at the top level to replace UIScreen.main
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground)).opacity(backgroundOpacity)
                    .shadow(
                        color: .black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: shadowY
                    )

                backgroundImage(containerSize: proxy.size)
                foregroundContent(containerSize: proxy.size)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .frame(height: 150)
    }

    // MARK: - Sub Views

    private func backgroundImage(containerSize: CGSize) -> some View {
        let iconFontSize = containerSize.width * iconSizeRatio

        return Image(systemName: icon)
            .font(.system(size: iconFontSize, weight: .black))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        color.opacity(iconColorStartOpacity),
                        color.opacity(iconColorEndOpacity),
                    ],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
            .rotationEffect(.degrees(rotationAngle))
            .offset(
                x: containerSize.width * iconXOffsetRatio,
                y: containerSize.height * iconYOffsetRatio
            )
    }

    private func foregroundContent(containerSize size: CGSize) -> some View {
        let valueFontSize = size.height * 0.22
        let headingFontSize = size.height * 0.1
        let horizontalPad = size.height * 0.12
        let topPad = size.height * 0.25
        let maxWidth = size.width * 0.8

        return VStack(alignment: .leading, spacing: 4) {
            Color.clear.frame(height: topPad)

            Text(value)
                .font(.system(size: valueFontSize, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            Text(title)
                .font(.system(size: headingFontSize, weight: .black, design: .rounded))
                .foregroundStyle(color)
                .textCase(.uppercase)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: maxWidth, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, horizontalPad)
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
                title: "Average Reps Per Workout", value: "\(average)",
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

struct WorkoutRowView: View {
    let workout: WorkoutSession

    // MARK: - Formatters

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()

    // MARK: - Computed Properties

    private var formattedDate: String {
        Self.dateFormatter.string(from: workout.date)
    }

    private var formattedTime: String {
        Self.timeFormatter.string(from: workout.date)
    }

    private var workoutDuration: String? {
        guard !workout.sets.isEmpty else { return nil }
        let totalSeconds = workout.totalSeconds
        guard totalSeconds > 0 else { return nil }
        let minutes = Int(totalSeconds) / 60
        let seconds = Int(totalSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var bestSet: WorkoutSet? {
        workout.sets.max(by: { $0.reps < $1.reps })
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: 16) {
            // Date column
            VStack(spacing: 2) {
                Text(dayOfMonth)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Text(shortMonth)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
            }
            .frame(width: 40)

            // Divider accent
            RoundedRectangle(cornerRadius: 2)
                .fill(
                    LinearGradient(
                        colors: [.orange, .orange.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 3)

            // Main content
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(workout.totalReps)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("reps")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                        .offset(y: -1)
                    Spacer()
                    Text(formattedTime)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                HStack(spacing: 12) {
                    Label("\(workout.sets.count) sets", systemImage: "square.stack.3d.up")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let best = bestSet {
                        Label("Best \(best.reps)", systemImage: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }

                    if let duration = workoutDuration {
                        Spacer()
                        Label(duration, systemImage: "stopwatch")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
        .shadow(color: .black.opacity(0.04), radius: 1, x: 0, y: 1)
    }

    // MARK: - Helpers

    private var dayOfMonth: String {
        let day = Calendar.current.component(.day, from: workout.date)
        return "\(day)"
    }

    private var shortMonth: String {
        workout.date.formatted(.dateTime.month(.abbreviated))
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
        name: "Beginner", goalReps: 100, order: 0)
    let intermediateLevel = ExerciseLevel(
        name: "Intermediate", goalReps: 500, order: 1)
    let advancedLevel = ExerciseLevel(
        name: "Advanced", goalReps: 1000, order: 2)
    sampleExercise.levels = [beginnerLevel, intermediateLevel, advancedLevel]
    //    sampleExercise.levels = [beginnerLevel]
    sampleExercise.totalReps = 275
    sampleExercise.currentLevelIndex = 1

    // Add sample workouts
    let calendar = Calendar.current
    let today = Date()

    for i in 0..<10 {
        let workout = WorkoutSession(
            date: calendar.date(byAdding: .day, value: -i, to: today)!
        )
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
