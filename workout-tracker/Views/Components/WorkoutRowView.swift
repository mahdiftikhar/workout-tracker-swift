import SwiftUI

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
