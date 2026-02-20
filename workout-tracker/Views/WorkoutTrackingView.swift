// import SwiftData
// import SwiftUI

// struct WorkoutTrackingView: View {
//     let exercise: Exercise

//     @Environment(\.modelContext) private var modelContext
//     @Environment(\.dismiss) private var dismiss

//     // Timer state
//     @State private var elapsedTime: TimeInterval = 0
//     @State private var timerIsRunning = false
//     @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
//     @State private var workoutStartTime = Date()

//     // Set tracking
//     @State private var sets: [WorkoutSet] = []
//     @State private var currentReps = ""
//     @State private var currentSetStartTime = Date()
//     @State private var currentSetElapsedTime: TimeInterval = 0

//     // UI state
//     @State private var showingSaveConfirmation = false
//     @State private var showingDiscardAlert = false
//     @State private var errorMessage = ""
//     @State private var showingError = false

//     private var totalReps: Int {
//         sets.reduce(0) { $0 + $1.reps }
//     }

//     private var totalDuration: TimeInterval {
//         sets.reduce(0) { $0 + $1.duration }
//     }

//     var body: some View {
//         NavigationStack {
//             ScrollView {
//                 VStack(spacing: 24) {
//                     // Header
//                     VStack(spacing: 12) {
//                         Text(exercise.name)
//                             .font(.title2)
//                             .bold()

//                         if let currentLevel = exercise.currentLevel {
//                             Text(currentLevel.name)
//                                 .font(.caption)
//                                 .padding(.horizontal, 10)
//                                 .padding(.vertical, 4)
//                                 .background(Color.blue.opacity(0.2))
//                                 .clipShape(Capsule())
//                         }
//                     }
//                     .padding(.top)

//                     // Timer section
//                     VStack(spacing: 16) {
//                         Text("Workout Timer")
//                             .font(.headline)
//                             .foregroundColor(.secondary)

//                         Text(formatTime(elapsedTime))
//                             .font(.system(size: 48, weight: .bold, design: .monospaced))
//                             .foregroundColor(.primary)

//                         HStack(spacing: 24) {
//                             Button {
//                                 if timerIsRunning {
//                                     pauseTimer()
//                                 } else {
//                                     startTimer()
//                                 }
//                             } label: {
//                                 HStack {
//                                     Image(
//                                         systemName: timerIsRunning
//                                             ? "pause.circle.fill" : "play.circle.fill"
//                                     )
//                                     .font(.title2)
//                                     Text(timerIsRunning ? "Pause" : "Start")
//                                         .font(.headline)
//                                 }
//                                 .foregroundColor(.white)
//                                 .frame(width: 120)
//                                 .padding(.vertical, 12)
//                                 .background(timerIsRunning ? Color.orange : Color.green)
//                                 .clipShape(RoundedRectangle(cornerRadius: 12))
//                             }

//                             Button {
//                                 resetTimer()
//                             } label: {
//                                 HStack {
//                                     Image(systemName: "stop.circle.fill")
//                                         .font(.title2)
//                                     Text("Reset")
//                                         .font(.headline)
//                                 }
//                                 .foregroundColor(.white)
//                                 .frame(width: 120)
//                                 .padding(.vertical, 12)
//                                 .background(Color.red)
//                                 .clipShape(RoundedRectangle(cornerRadius: 12))
//                             }
//                         }
//                     }
//                     .padding()
//                     .background(Color(.secondarySystemBackground))
//                     .clipShape(RoundedRectangle(cornerRadius: 16))
//                     .padding(.horizontal)

//                     // Current set input
//                     VStack(spacing: 16) {
//                         Text("Current Set")
//                             .font(.headline)
//                             .foregroundColor(.secondary)

//                         HStack {
//                             VStack(alignment: .leading, spacing: 8) {
//                                 Text("Set \(sets.count + 1)")
//                                     .font(.title3)
//                                     .bold()

//                                 Text("Time: \(formatTime(currentSetElapsedTime))")
//                                     .font(.caption)
//                                     .foregroundColor(.secondary)
//                             }

//                             Spacer()

//                             TextField("Reps", text: $currentReps)
//                                 .keyboardType(.numberPad)
//                                 .multilineTextAlignment(.center)
//                                 .font(.system(size: 40, weight: .bold, design: .default))
//                                 .frame(width: 100)
//                                 .textFieldStyle(.roundedBorder)

//                             Text("reps")
//                                 .font(.headline)
//                                 .foregroundColor(.secondary)
//                         }

//                         Button {
//                             addSet()
//                         } label: {
//                             HStack {
//                                 Image(systemName: "plus.circle.fill")
//                                     .font(.title2)
//                                 Text("Add Set")
//                                     .font(.headline)
//                             }
//                             .foregroundColor(.white)
//                             .frame(maxWidth: .infinity)
//                             .padding()
//                             .background(Color.blue)
//                             .clipShape(RoundedRectangle(cornerRadius: 12))
//                         }
//                         .disabled(
//                             currentReps.isEmpty || Int(currentReps) == nil || Int(currentReps)! <= 0
//                         )
//                     }
//                     .padding()
//                     .background(Color(.secondarySystemBackground))
//                     .clipShape(RoundedRectangle(cornerRadius: 16))
//                     .padding(.horizontal)

//                     // Sets list
//                     if !sets.isEmpty {
//                         VStack(alignment: .leading, spacing: 16) {
//                             HStack {
//                                 Text("Sets (\(sets.count))")
//                                     .font(.headline)
//                                     .foregroundColor(.secondary)

//                                 Spacer()

//                                 Text("Total: \(totalReps) reps")
//                                     .font(.headline)
//                                     .foregroundColor(.orange)
//                             }

//                             ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
//                                 SetRowView(set: set, index: index)
//                                     .swipeActions {
//                                         Button(role: .destructive) {
//                                             deleteSet(at: index)
//                                         } label: {
//                                             Label("Delete", systemImage: "trash")
//                                         }
//                                     }
//                             }
//                         }
//                         .padding()
//                         .background(Color(.secondarySystemBackground))
//                         .clipShape(RoundedRectangle(cornerRadius: 16))
//                         .padding(.horizontal)
//                     }

//                     // Save workout button
//                     Button {
//                         saveWorkout()
//                     } label: {
//                         HStack {
//                             Image(systemName: "checkmark.circle.fill")
//                                 .font(.title2)
//                             Text("Finish Workout")
//                                 .font(.headline)
//                         }
//                         .foregroundColor(.white)
//                         .frame(maxWidth: .infinity)
//                         .padding()
//                         .background(sets.isEmpty ? Color.gray : Color.green)
//                         .clipShape(RoundedRectangle(cornerRadius: 12))
//                     }
//                     .disabled(sets.isEmpty)
//                     .padding(.horizontal)
//                     .padding(.top)

//                     Spacer(minLength: 40)
//                 }
//                 .padding(.vertical)
//             }
//             .navigationTitle("Track Workout")
//             .navigationBarTitleDisplayMode(.inline)
//             .toolbar {
//                 ToolbarItem(placement: .cancellationAction) {
//                     Button("Cancel") {
//                         if sets.isEmpty {
//                             dismiss()
//                         } else {
//                             showingDiscardAlert = true
//                         }
//                     }
//                 }
//             }
//             .onReceive(timer) { _ in
//                 if timerIsRunning {
//                     elapsedTime = Date().timeIntervalSince(workoutStartTime)
//                     currentSetElapsedTime = Date().timeIntervalSince(currentSetStartTime)
//                 }
//             }
//             .onAppear {
//                 startTimer()
//             }
//             .alert("Discard Workout?", isPresented: $showingDiscardAlert) {
//                 Button("Discard", role: .destructive) {
//                     dismiss()
//                 }
//                 Button("Cancel", role: .cancel) {}
//             } message: {
//                 Text(
//                     "You have \(sets.count) sets recorded. Are you sure you want to discard this workout?"
//                 )
//             }
//             .alert("Workout Saved", isPresented: $showingSaveConfirmation) {
//                 Button("OK") {
//                     dismiss()
//                 }
//             } message: {
//                 Text("Successfully saved workout with \(sets.count) sets and \(totalReps) reps!")
//             }
//             .alert("Error", isPresented: $showingError) {
//                 Button("OK", role: .cancel) {}
//             } message: {
//                 Text(errorMessage)
//             }
//         }
//     }

//     private func startTimer() {
//         timerIsRunning = true
//         if elapsedTime == 0 {
//             workoutStartTime = Date()
//         }
//         currentSetStartTime = Date()
//     }

//     private func pauseTimer() {
//         timerIsRunning = false
//     }

//     private func resetTimer() {
//         timerIsRunning = false
//         elapsedTime = 0
//         currentSetElapsedTime = 0
//         workoutStartTime = Date()
//         currentSetStartTime = Date()
//     }

//     private func addSet() {
//         guard let reps = Int(currentReps), reps > 0 else {
//             errorMessage = "Please enter a valid number of reps"
//             showingError = true
//             return
//         }

//         let set = WorkoutSet(
//             reps: reps,
//             duration: currentSetElapsedTime,
//             order: sets.count
//         )

//         sets.append(set)
//         currentReps = ""
//         currentSetStartTime = Date()
//         currentSetElapsedTime = 0
//     }

//     private func deleteSet(at index: Int) {
//         sets.remove(at: index)
//         // Reorder remaining sets
//         for (newIndex, _) in sets.enumerated() {
//             sets[newIndex].order = newIndex
//         }
//     }

//     private func saveWorkout() {
//         guard !sets.isEmpty else {
//             errorMessage = "No sets to save"
//             showingError = true
//             return
//         }

//         // Create workout session
//         let workout = WorkoutSession(
//             date: Date(),
//             totalReps: totalReps,
//             exercise: exercise
//         )

//         // Add sets
//         for set in sets {
//             set.workout = workout
//             workout.sets.append(set)
//         }

//         // Update exercise total reps
//         exercise.updateTotalReps(additionalReps: totalReps)

//         // Save to model context
//         modelContext.insert(workout)

//         do {
//             try modelContext.save()
//             showingSaveConfirmation = true
//         } catch {
//             errorMessage = "Failed to save workout: \(error.localizedDescription)"
//             showingError = true
//         }
//     }

//     private func formatTime(_ timeInterval: TimeInterval) -> String {
//         let totalSeconds = Int(timeInterval)
//         let hours = totalSeconds / 3600
//         let minutes = (totalSeconds % 3600) / 60
//         let seconds = totalSeconds % 60

//         if hours > 0 {
//             return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
//         } else {
//             return String(format: "%02d:%02d", minutes, seconds)
//         }
//     }
// }

// // Subview for displaying a set
// struct SetRowView: View {
//     let set: WorkoutSet
//     let index: Int

//     var body: some View {
//         HStack {
//             VStack(alignment: .leading, spacing: 4) {
//                 Text("Set \(index + 1)")
//                     .font(.headline)

//                 Text("\(set.reps) reps")
//                     .font(.subheadline)
//                     .foregroundColor(.orange)
//             }

//             Spacer()

//             VStack(alignment: .trailing, spacing: 4) {
//                 Text(formatTime(set.duration))
//                     .font(.subheadline)
//                     .monospacedDigit()
//                     .foregroundColor(.secondary)

//                 Text(
//                     String(
//                         format: "%.1f reps/sec",
//                         set.duration > 0 ? Double(set.reps) / set.duration : 0)
//                 )
//                 .font(.caption)
//                 .foregroundColor(.secondary)
//             }
//         }
//         .padding()
//         .background(Color(.systemBackground))
//         .clipShape(RoundedRectangle(cornerRadius: 12))
//     }

//     private func formatTime(_ timeInterval: TimeInterval) -> String {
//         let totalSeconds = Int(timeInterval)
//         let minutes = totalSeconds / 60
//         let seconds = totalSeconds % 60
//         return String(format: "%d:%02d", minutes, seconds)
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
//     sampleExercise.totalReps = 50

//     return WorkoutTrackingView(exercise: sampleExercise)
//         .modelContainer(container)
// }
