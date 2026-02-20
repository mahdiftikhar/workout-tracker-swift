// import SwiftData
// import SwiftUI

// struct WorkoutHistoryView: View {
//     let exercise: Exercise

//     @Environment(\.modelContext) private var modelContext
//     @Environment(\.dismiss) private var dismiss

//     // Query for workouts of this specific exercise, sorted by date (newest first)
//     @Query private var workouts: [WorkoutSession]

//     init(exercise: Exercise) {
//         self.exercise = exercise
//         // Initialize query with predicate filtering by this exercise
//         let exerciseId = exercise.id
//         _workouts = Query(
//             filter: #Predicate<WorkoutSession> { $0.exercise?.id == exerciseId },
//             sort: \WorkoutSession.date,
//             order: .reverse
//         )
//     }

//     // Computed statistics
//     private var totalWorkouts: Int {
//         workouts.count
//     }

//     private var totalReps: Int {
//         workouts.reduce(0) { $0 + $1.totalReps }
//     }

//     private var totalDuration: TimeInterval {
//         workouts.reduce(0) { $0 + workoutDuration($1) }
//     }

//     private var averageRepsPerWorkout: Double {
//         guard totalWorkouts > 0 else { return 0 }
//         return Double(totalReps) / Double(totalWorkouts)
//     }

//     private var averageDurationPerWorkout: TimeInterval {
//         guard totalWorkouts > 0 else { return 0 }
//         return totalDuration / Double(totalWorkouts)
//     }

//     @State private var workoutToDelete: WorkoutSession?
//     @State private var showingDeleteConfirmation = false
//     @State private var showingWorkoutDetail: WorkoutSession?

//     var body: some View {
//         NavigationStack {
//             ScrollView {
//                 VStack(spacing: 24) {
//                     // Statistics header
//                     if !workouts.isEmpty {
//                         VStack(alignment: .leading, spacing: 16) {
//                             Text("Statistics")
//                                 .font(.title2)
//                                 .bold()

//                             LazyVGrid(
//                                 columns: [
//                                     GridItem(.flexible()),
//                                     GridItem(.flexible()),
//                                 ],
//                                 spacing: 16
//                             ) {
//                                 StatCard(
//                                     title: "Total Workouts",
//                                     value: "\(totalWorkouts)",
//                                     icon: "flame.fill",
//                                     color: .orange
//                                 )

//                                 StatCard(
//                                     title: "Total Reps",
//                                     value: "\(totalReps)",
//                                     icon: "repeat",
//                                     color: .green
//                                 )

//                                 StatCard(
//                                     title: "Avg Reps",
//                                     value: String(format: "%.1f", averageRepsPerWorkout),
//                                     icon: "chart.bar.fill",
//                                     color: .blue
//                                 )

//                                 StatCard(
//                                     title: "Avg Duration",
//                                     value: formatTime(averageDurationPerWorkout),
//                                     icon: "stopwatch",
//                                     color: .purple
//                                 )
//                             }
//                         }
//                         .padding()
//                         .background(Color(.secondarySystemBackground))
//                         .clipShape(RoundedRectangle(cornerRadius: 16))
//                         .padding(.horizontal)
//                     }

//                     // Workouts list
//                     if workouts.isEmpty {
//                         ContentUnavailableView {
//                             Label("No Workouts", systemImage: "clock.badge.xmark")
//                         } description: {
//                             Text("Complete your first workout to see history here")
//                         }
//                         .padding(.top, 60)
//                     } else {
//                         VStack(alignment: .leading, spacing: 12) {
//                             Text("Workout History (\(workouts.count))")
//                                 .font(.title2)
//                                 .bold()
//                                 .padding(.horizontal)

//                             ForEach(workouts) { workout in
//                                 Button {
//                                     showingWorkoutDetail = workout
//                                 } label: {
//                                     WorkoutHistoryRow(workout: workout)
//                                         .contentShape(Rectangle())
//                                 }
//                                 .buttonStyle(.plain)
//                                 .padding(.horizontal)
//                                 .contextMenu {
//                                     Button(role: .destructive) {
//                                         workoutToDelete = workout
//                                         showingDeleteConfirmation = true
//                                     } label: {
//                                         Label("Delete", systemImage: "trash")
//                                     }
//                                 }
//                             }
//                         }
//                     }

//                     Spacer(minLength: 40)
//                 }
//                 .padding(.vertical)
//             }
//             .navigationTitle("Workout History")
//             .navigationBarTitleDisplayMode(.inline)
//             .toolbar {
//                 ToolbarItem(placement: .navigationBarTrailing) {
//                     Button("Done") {
//                         dismiss()
//                     }
//                 }
//             }
//             .alert("Delete Workout?", isPresented: $showingDeleteConfirmation) {
//                 Button("Cancel", role: .cancel) {
//                     workoutToDelete = nil
//                 }
//                 Button("Delete", role: .destructive) {
//                     if let workout = workoutToDelete {
//                         deleteWorkout(workout)
//                     }
//                     workoutToDelete = nil
//                 }
//             } message: {
//                 if let workout = workoutToDelete {
//                     Text(
//                         "Delete workout from \(dateFormatter.string(from: workout.date)) with \(workout.totalReps) reps? This action cannot be undone."
//                     )
//                 }
//             }
//             .sheet(item: $showingWorkoutDetail) { workout in
//                 WorkoutDetailView(workout: workout)
//             }
//         }
//     }

//     private func deleteWorkout(_ workout: WorkoutSession) {
//         // First, subtract the reps from exercise total
//         if let exercise = workout.exercise {
//             // Note: We should actually recompute total reps from remaining workouts
//             // For simplicity, we'll subtract this workout's reps
//             // But a better approach would be to recalculate total reps from all remaining workouts
//             // Let's implement a method to recalculate exercise total reps
//             recalculateExerciseTotalReps()
//         }

//         modelContext.delete(workout)

//         do {
//             try modelContext.save()
//         } catch {
//             print("Failed to delete workout: \(error)")
//         }
//     }

//     private func recalculateExerciseTotalReps() {
//         let remainingWorkouts = workouts.filter { $0.id != workoutToDelete?.id }
//         let newTotal = remainingWorkouts.reduce(0) { $0 + $1.totalReps }
//         exercise.totalReps = newTotal

//         // Also need to update current level based on new total
//         exercise.currentLevelIndex = 0
//         while let next = exercise.nextLevel, exercise.totalReps >= next.goalRepsCumulative {
//             exercise.currentLevelIndex += 1
//         }
//     }

//     private func workoutDuration(_ workout: WorkoutSession) -> TimeInterval {
//         workout.sets.reduce(0) { $0 + $1.duration }
//     }

//     private func formatTime(_ timeInterval: TimeInterval) -> String {
//         let totalSeconds = Int(timeInterval)
//         let hours = totalSeconds / 3600
//         let minutes = (totalSeconds % 3600) / 60
//         let seconds = totalSeconds % 60

//         if hours > 0 {
//             return String(format: "%dh %02dm", hours, minutes)
//         } else if minutes > 0 {
//             return String(format: "%dm %02ds", minutes, seconds)
//         } else {
//             return String(format: "%ds", seconds)
//         }
//     }

//     private var dateFormatter: DateFormatter {
//         let formatter = DateFormatter()
//         formatter.dateStyle = .medium
//         formatter.timeStyle = .short
//         return formatter
//     }
// }

// // Row view for workout history
// struct WorkoutHistoryRow: View {
//     let workout: WorkoutSession

//     private var duration: TimeInterval {
//         workout.sets.reduce(0) { $0 + $1.duration }
//     }

//     private var dateFormatter: DateFormatter {
//         let formatter = DateFormatter()
//         formatter.dateStyle = .medium
//         formatter.timeStyle = .short
//         return formatter
//     }

//     private var durationString: String {
//         let totalSeconds = Int(duration)
//         let minutes = totalSeconds / 60
//         let seconds = totalSeconds % 60
//         return String(format: "%d:%02d", minutes, seconds)
//     }

//     var body: some View {
//         VStack(alignment: .leading, spacing: 8) {
//             HStack {
//                 Text(dateFormatter.string(from: workout.date))
//                     .font(.headline)
//                     .foregroundColor(.primary)

//                 Spacer()

//                 HStack(spacing: 4) {
//                     Image(systemName: "flame.fill")
//                         .font(.caption)
//                         .foregroundColor(.orange)
//                     Text("\(workout.totalReps) reps")
//                         .font(.subheadline)
//                         .bold()
//                         .foregroundColor(.orange)
//                 }
//             }

//             HStack {
//                 HStack(spacing: 4) {
//                     Image(systemName: "repeat")
//                         .font(.caption)
//                         .foregroundColor(.secondary)
//                     Text("\(workout.sets.count) sets")
//                         .font(.caption)
//                         .foregroundColor(.secondary)
//                 }

//                 Spacer()

//                 HStack(spacing: 4) {
//                     Image(systemName: "stopwatch")
//                         .font(.caption)
//                         .foregroundColor(.secondary)
//                     Text(durationString)
//                         .font(.caption)
//                         .foregroundColor(.secondary)
//                 }
//             }
//         }
//         .padding()
//         .background(Color(.systemBackground))
//         .clipShape(RoundedRectangle(cornerRadius: 12))
//         .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
//     }
// }

// // Detail view for a single workout
// struct WorkoutDetailView: View {
//     let workout: WorkoutSession

//     @Environment(\.dismiss) private var dismiss

//     private var dateFormatter: DateFormatter {
//         let formatter = DateFormatter()
//         formatter.dateStyle = .long
//         formatter.timeStyle = .short
//         return formatter
//     }

//     private var duration: TimeInterval {
//         workout.sets.reduce(0) { $0 + $1.duration }
//     }

//     private var durationString: String {
//         let totalSeconds = Int(duration)
//         let minutes = totalSeconds / 60
//         let seconds = totalSeconds % 60

//         if minutes > 0 {
//             return String(format: "%d minutes, %d seconds", minutes, seconds)
//         } else {
//             return String(format: "%d seconds", seconds)
//         }
//     }

//     var body: some View {
//         NavigationStack {
//             ScrollView {
//                 VStack(spacing: 24) {
//                     // Header
//                     VStack(spacing: 12) {
//                         Text(dateFormatter.string(from: workout.date))
//                             .font(.title2)
//                             .bold()

//                         if let exerciseName = workout.exercise?.name {
//                             Text(exerciseName)
//                                 .font(.headline)
//                                 .foregroundColor(.secondary)
//                         }
//                     }
//                     .padding(.top)

//                     // Summary stats
//                     VStack(spacing: 16) {
//                         HStack {
//                             StatCard(
//                                 title: "Total Reps",
//                                 value: "\(workout.totalReps)",
//                                 icon: "flame.fill",
//                                 color: .orange,
//                                 compact: true
//                             )

//                             StatCard(
//                                 title: "Total Sets",
//                                 value: "\(workout.sets.count)",
//                                 icon: "repeat",
//                                 color: .blue,
//                                 compact: true
//                             )

//                             StatCard(
//                                 title: "Duration",
//                                 value: formatTime(duration),
//                                 icon: "stopwatch",
//                                 color: .green,
//                                 compact: true
//                             )
//                         }
//                     }
//                     .padding(.horizontal)

//                     // Sets list
//                     VStack(alignment: .leading, spacing: 16) {
//                         Text("Sets (\(workout.sets.count))")
//                             .font(.title3)
//                             .bold()
//                             .padding(.horizontal)

//                         if workout.sets.isEmpty {
//                             Text("No sets recorded")
//                                 .foregroundColor(.secondary)
//                                 .italic()
//                                 .frame(maxWidth: .infinity, alignment: .center)
//                                 .padding()
//                         } else {
//                             ForEach(workout.sets.sorted { $0.order < $1.order }) { set in
//                                 SetDetailRow(set: set)
//                                     .padding(.horizontal)
//                             }
//                         }
//                     }

//                     Spacer(minLength: 40)
//                 }
//                 .padding(.vertical)
//             }
//             .navigationBarTitleDisplayMode(.inline)
//             .toolbar {
//                 ToolbarItem(placement: .navigationBarTrailing) {
//                     Button("Done") {
//                         dismiss()
//                     }
//                 }
//             }
//         }
//     }

//     private func formatTime(_ timeInterval: TimeInterval) -> String {
//         let totalSeconds = Int(timeInterval)
//         let minutes = totalSeconds / 60
//         let seconds = totalSeconds % 60
//         return String(format: "%d:%02d", minutes, seconds)
//     }
// }

// // Row for set details
// struct SetDetailRow: View {
//     let set: WorkoutSet

//     private var pace: Double {
//         guard set.duration > 0 else { return 0 }
//         return Double(set.reps) / set.duration
//     }

//     var body: some View {
//         HStack {
//             VStack(alignment: .leading, spacing: 4) {
//                 Text("Set \(set.order + 1)")
//                     .font(.headline)

//                 Text("\(set.reps) reps")
//                     .font(.title3)
//                     .bold()
//                     .foregroundColor(.orange)
//             }

//             Spacer()

//             VStack(alignment: .trailing, spacing: 4) {
//                 Text(formatTime(set.duration))
//                     .font(.subheadline)
//                     .monospacedDigit()
//                     .foregroundColor(.secondary)

//                 Text(String(format: "%.2f reps/sec", pace))
//                     .font(.caption)
//                     .foregroundColor(.secondary)
//             }
//         }
//         .padding()
//         .background(Color(.secondarySystemBackground))
//         .clipShape(RoundedRectangle(cornerRadius: 12))
//     }

//     private func formatTime(_ timeInterval: TimeInterval) -> String {
//         let totalSeconds = Int(timeInterval)
//         let minutes = totalSeconds / 60
//         let seconds = totalSeconds % 60
//         return String(format: "%d:%02d", minutes, seconds)
//     }
// }

// // Reusable stat card (compact version for detail view)
// struct StatCard: View {
//     let title: String
//     let value: String
//     let icon: String
//     let color: Color
//     var compact: Bool = false

//     var body: some View {
//         VStack(spacing: 8) {
//             HStack {
//                 Image(systemName: icon)
//                     .font(compact ? .headline : .title3)
//                     .foregroundColor(color)

//                 Spacer()
//             }

//             Text(value)
//                 .font(compact ? .title3 : .title)
//                 .bold()
//                 .foregroundColor(.primary)
//                 .frame(maxWidth: .infinity, alignment: .leading)

//             Text(title)
//                 .font(compact ? .caption : .subheadline)
//                 .foregroundColor(.secondary)
//                 .frame(maxWidth: .infinity, alignment: .leading)
//         }
//         .padding()
//         .background(Color(.secondarySystemBackground))
//         .clipShape(RoundedRectangle(cornerRadius: 12))
//     }
// }

// #Preview {
//     let config = ModelConfiguration(isStoredInMemoryOnly: true)
//     let container = try! ModelContainer(
//         for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
//         configurations: config)

//     // Create sample exercise
//     let sampleExercise = Exercise(name: "Push-ups")
//     let beginnerLevel = ExerciseLevel(
//         name: "Beginner", goalReps: 100, order: 0, goalRepsCumulative: 0)
//     sampleExercise.levels = [beginnerLevel]
//     sampleExercise.totalReps = 150

//     // Add sample workouts
//     let calendar = Calendar.current
//     let today = Date()

//     for i in 0..<5 {
//         let workout = WorkoutSession(
//             date: calendar.date(byAdding: .day, value: -i, to: today)!,
//             totalReps: 50 + i * 10
//         )
//         workout.exercise = sampleExercise

//         // Add some sets
//         for setNum in 0..<3 {
//             let set = WorkoutSet(
//                 reps: 15 + setNum * 5,
//                 duration: 60 + Double(setNum) * 10,
//                 order: setNum
//             )
//             set.workout = workout
//             workout.sets.append(set)
//         }

//         container.mainContext.insert(workout)
//     }

//     return WorkoutHistoryView(exercise: sampleExercise)
//         .modelContainer(container)
// }
