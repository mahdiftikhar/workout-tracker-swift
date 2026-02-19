import Charts
import SwiftData
import SwiftUI

// MARK: - Chart Data Point

private struct WorkoutChartDataPoint: Identifiable, Equatable {
    let id: Int
    let index: Int
    let reps: Int
}

// MARK: - Workout Chart View

struct WorkoutChartView: View {
    let workouts: [WorkoutSession]
    @State private var animatedData: [WorkoutChartDataPoint] = []

    private var sortedWorkouts: [WorkoutSession] {
        workouts.sorted { $0.date < $1.date }
    }

    private var targetData: [WorkoutChartDataPoint] {
        sortedWorkouts.enumerated()
            .map { index, workout in
                WorkoutChartDataPoint(id: index, index: index + 1, reps: workout.totalReps)
            }
    }

    private var hasData: Bool {
        !targetData.isEmpty
    }

    private var maxReps: Int { targetData.map { $0.reps }.max() ?? 0 }
    private var minReps: Int { targetData.map { $0.reps }.min() ?? 0 }

    private var averageReps: Int {
        targetData.isEmpty ? 0 : targetData.map { $0.reps }.reduce(0, +) / targetData.count
    }

    private var yDomain: ClosedRange<Int> {
        let padding = max(10, (maxReps - minReps) / 5)
        return max(0, minReps - padding / 2)...maxReps + padding
    }

    private var shouldUseLinearInterpolation: Bool { targetData.count <= 2 }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !hasData {
                emptyStateView
            } else {
                squareChart
            }
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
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
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Chart View

    private var chartHeader: some View {
        HStack {
            Text("Progress")
                .font(.headline)
                .foregroundColor(.primary)

            Spacer()

            if let latest = targetData.last {
                HStack(spacing: 4) {
                    Text("\(latest.reps)")
                        .font(.title3.bold())
                        .foregroundColor(.blue)
                    Text("reps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 4)
    }

    private var squareChart: some View {
        // GeometryReader { geometry in
        //     let size = min(geometry.size.width, geometry.size.height)
        // }
        chartBody
            // .frame(width: size, height: size)
            // .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .frame(height: 250)
            .onAppear {
                animatedData = targetData.map { point in
                    WorkoutChartDataPoint(id: point.id, index: point.index, reps: 0)
                }

                withAnimation(.easeOut(duration: 0.8)) {
                    animatedData = targetData
                }
            }
            .onChange(of: targetData) { _, newData in
                // Only update if IDs changed (new workouts added)
                let currentIds = Set(animatedData.map { $0.id })
                let newIds = Set(newData.map { $0.id })

                if currentIds != newIds {
                    withAnimation(.easeOut(duration: 0.6)) {
                        animatedData = newData
                    }
                }
            }
    }

    @ViewBuilder
    private var chartBody: some View {
        Chart(animatedData) { point in
            LineMark(
                x: .value("Workout", point.index),
                y: .value("Reps", point.reps)
            )
            .foregroundStyle(Color.blue)
            .symbol(Circle().strokeBorder(lineWidth: 2))
            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            .interpolationMethod(shouldUseLinearInterpolation ? .linear : .catmullRom)
        }
        // .chartPlotStyle { plotContent in plotContent.clipped() }
        .chartYScale(domain: yDomain)
        .chartScrollableAxes(.horizontal)
        .chartXVisibleDomain(length: 10)
        .chartScrollPosition(initialX: animatedData.count - 1)
    }

    private var areaGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.blue.opacity(0.3),
                Color.blue.opacity(0.08),
                Color.blue.opacity(0),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            StatItem(value: "\(targetData.count)", label: "Workouts")

            Divider()
                .frame(height: 24)

            StatItem(value: "\(maxReps)", label: "Best")

            Divider()
                .frame(height: 24)

            StatItem(value: "\(averageReps)", label: "Avg")
        }
        .padding(.top, 8)
    }
}

// MARK: - Stat Item

private struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(.body, design: .rounded).weight(.semibold))
                .foregroundColor(.primary)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview("Many Workouts") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self,
        ExerciseLevel.self,
        WorkoutSession.self,
        WorkoutSet.self,
        configurations: config
    )

    // Create sample workouts
    let calendar = Calendar.current
    let today = Date()

    var workouts: [WorkoutSession] = []
    for i in 0..<12 {
        let workout = WorkoutSession(
            date: calendar.date(byAdding: .day, value: -i, to: today)!
        )
        for setNum in 0..<3 {
            let set = WorkoutSet(
                reps: 15 + i * 2 + Int.random(in: -3...8),
                duration: 60,
                order: setNum
            )
            set.workout = workout
            workout.sets.append(set)
        }
        workouts.append(workout)
    }

    return WorkoutChartView(workouts: workouts)
        .padding()
        .modelContainer(container)
}

#Preview("Single Workout") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self,
        ExerciseLevel.self,
        WorkoutSession.self,
        WorkoutSet.self,
        configurations: config
    )

    let workout = WorkoutSession(date: Date())
    for setNum in 0..<3 {
        let set = WorkoutSet(reps: 20, duration: 60, order: setNum)
        set.workout = workout
        workout.sets.append(set)
    }

    return WorkoutChartView(workouts: [workout])
        .padding()
        .background(Color(.systemGroupedBackground))
        .modelContainer(container)
}

#Preview("Empty State") {
    WorkoutChartView(workouts: [])
        .padding()
        .background(Color(.systemGroupedBackground))
}
