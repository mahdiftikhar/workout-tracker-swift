import Combine
import SwiftData
import SwiftUI

// MARK: - Error Handling

enum WorkoutError: LocalizedError {
    case noSets
    case saveFailed(String)

    var errorDescription: String? {
        switch self {
        case .noSets: return "You haven't recorded any sets yet."
        case .saveFailed(let message): return "Failed to save: \(message)"
        }
    }
}

struct WorkoutTrackingView: View {
    let exercise: Exercise

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Timer state
    @State private var elapsedTime: TimeInterval = 0
    @State private var currentSetElapsedTime: TimeInterval = 0
    @State private var timerIsRunning = false
    @State private var lastTickDate: Date?

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    // Set tracking
    @State private var sets: [WorkoutSet] = []
    @State private var currentReps: Int = 10

    // UI state
    @State private var showingDiscardAlert = false
    @State private var error: WorkoutError?
    @State private var showingError = false
    @FocusState private var isRepsFieldFocused: Bool

    // MARK: - Computed Properties

    private var totalReps: Int {
        sets.reduce(0) { $0 + $1.reps }
    }

    private var currentLevel: ExerciseLevel? {
        exercise.currentLevel
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 24) {
                    headerView
                    timerSection
                    currentSetSection
                    if !sets.isEmpty {
                        setsHistorySection
                    }

                    Spacer(minLength: 120)
                }
                .padding(.vertical)
            }
            .navigationTitle("Track Workout")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if sets.isEmpty {
                            dismiss()
                        } else {
                            showingDiscardAlert = true
                        }
                    }
                }
            }
            .onReceive(timer) { date in
                handleTimerTick(date: date)
            }
            .alert("Discard Workout?", isPresented: $showingDiscardAlert) {
                Button("Discard", role: .destructive) {
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(
                    "You have \(sets.count) sets recorded. Are you sure you want to discard this workout?"
                )
            }
            .alert(isPresented: $showingError, error: error) {
                Button("OK", role: .cancel) {}
            }

            finishButtonOverlay
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - View Building Blocks

    private var headerView: some View {
        VStack(spacing: 8) {
            Text(exercise.name)
                .font(.system(size: 28, weight: .black, design: .rounded))

            if let level = currentLevel {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.fill")
                    Text(level.name.uppercased())
                }
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue.opacity(0.1))
                .clipShape(Capsule())
            }
        }
        .padding(.top)
    }

    private var timerSection: some View {
        VStack(spacing: 16) {
            StatCard(
                title: "Total Time",
                value: formatTime(elapsedTime, includeHours: true),
                icon: "clock.fill",
                color: timerIsRunning ? .blue : .orange
            )

            HStack(spacing: 12) {
                if timerIsRunning {
                    timerControlButton(
                        title: "PAUSE", icon: "pause.fill", color: .orange, action: pauseTimer)
                } else {
                    timerControlButton(
                        title: elapsedTime > 0 ? "RESUME" : "START",
                        icon: "play.fill",
                        color: .blue,
                        action: startTimer
                    )
                }

                timerControlButton(
                    title: "RESET", icon: "arrow.clockwise", color: .secondary, action: resetTimer
                )
                .frame(width: 100)
            }
        }
        .padding(.horizontal)
    }

    private func timerControlButton(
        title: String,
        icon: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var currentSetSection: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SET \(sets.count + 1)")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundColor(.secondary)

                    Text(formatTime(currentSetElapsedTime))
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)
                }

                Spacer()

                repsControl
            }

            Button {
                addSet()
                // pauseTimer()
                resetTimer()
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("ADD SET")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .blue.opacity(0.3), radius: 10, y: 5)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal)
    }

    private var repsControl: some View {
        HStack(spacing: 20) {
            Button(action: { if currentReps > 1 { currentReps -= 1 } }) {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.blue.opacity(0.8))
            }

            VStack(spacing: 0) {
                TextField("Reps", value: $currentReps, format: .number)
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .focused($isRepsFieldFocused)
                    .frame(width: 80)

                Text("REPS")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.secondary)
            }

            Button(action: { currentReps += 1 }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.blue.opacity(0.8))
            }
        }
    }

    private var setsHistorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("HISTORY")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(.secondary)

                Spacer()

                Text("\(totalReps) TOTAL REPS")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
            }
            .padding(.horizontal, 4)

            ForEach(sets.reversed(), id: \.id) { set in
                SetRow(set: set, index: sets.firstIndex(where: { $0.id == set.id }) ?? 0)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            deleteSet(set)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .padding(.horizontal)
    }

    private var finishButtonOverlay: some View {
        VStack {
            Spacer()

            LinearGradient(
                colors: [
                    Color(.systemGroupedBackground).opacity(0), Color(.systemGroupedBackground),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 100)
            .overlay(alignment: .bottom) {
                Button(action: saveWorkout) {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title2)
                        Text("FINISH WORKOUT")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(Color.green)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .green.opacity(0.3), radius: 15, y: 8)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .disabled(sets.isEmpty)
                .opacity(sets.isEmpty ? 0.6 : 1.0)
            }
            .allowsHitTesting(!sets.isEmpty)
        }
        .ignoresSafeArea(.keyboard)
    }

    // MARK: - Helpers

    private func handleTimerTick(date: Date) {
        guard timerIsRunning else { return }

        if let lastTick = lastTickDate {
            let delta = date.timeIntervalSince(lastTick)
            elapsedTime += delta
            currentSetElapsedTime += delta
        }
        lastTickDate = date
    }

    private func pauseTimer() {
        timerIsRunning = false
        lastTickDate = nil
    }

    private func resetTimer() {
        timerIsRunning = false
        elapsedTime = 0
        currentSetElapsedTime = 0
        lastTickDate = nil
    }

    private func startTimer() {
        timerIsRunning = true
        lastTickDate = Date()
    }

    private func addSet() {
        withAnimation(.spring()) {
            let newSet = WorkoutSet(
                reps: currentReps,
                duration: currentSetElapsedTime,
                order: sets.count
            )
            sets.append(newSet)
            currentSetElapsedTime = 0
            isRepsFieldFocused = false
        }
    }

    private func deleteSet(_ set: WorkoutSet) {
        withAnimation {
            sets.removeAll { $0.id == set.id }
            // Update orders
            for i in 0..<sets.count {
                sets[i].order = i
            }
        }
    }

    private func saveWorkout() {
        guard !sets.isEmpty else {
            error = .noSets
            showingError = true
            return
        }

        let session = WorkoutSession(
            levelIndex: exercise.currentLevelIndex,
            date: Date(),
            exercise: exercise
        )

        let sessionTotalReps = totalReps

        for set in sets {
            let newSet = WorkoutSet(
                reps: set.reps,
                duration: set.duration,
                order: set.order,
                workout: session
            )
            session.sets.append(newSet)
        }

        exercise.totalReps += sessionTotalReps

        if let nextLevel = exercise.nextLevel {
            if exercise.totalReps >= nextLevel.goalRepsCumulative {
                exercise.currentLevelIndex += 1
            }
        }

        modelContext.insert(session)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            self.error = .saveFailed(error.localizedDescription)
            self.showingError = true
        }
    }

    private func formatTime(_ timeInterval: TimeInterval, includeHours: Bool = false) -> String {
        let totalSeconds = Int(timeInterval)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if includeHours || hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

// MARK: - Subviews

struct SetRow: View {
    let set: WorkoutSet
    let index: Int

    var body: some View {
        HStack(spacing: 16) {
            Text("\(index + 1)")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundColor(.blue)
                .frame(width: 28, height: 28)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("\(set.reps) REPS")
                    .font(.system(size: 16, weight: .bold, design: .rounded))

                Text(formatTime(set.duration))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            Spacer()

            if set.duration > 0 {
                let intensity = Double(set.reps) / set.duration
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                    Text(String(format: "%.1f/s", intensity))
                }
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.orange)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = Int(timeInterval)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Preview

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    let exercise = Exercise(name: "Push-ups")
    let level = ExerciseLevel(name: "Beginner", goalReps: 50, order: 0)
    exercise.levels = [level]

    return NavigationStack {
        WorkoutTrackingView(exercise: exercise)
    }
    .modelContainer(container)
}
