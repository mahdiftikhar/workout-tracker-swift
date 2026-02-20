import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ExercisesListView()
                .tabItem {
                    Label("Exercises", systemImage: "dumbbell")
                }

            // StatisticsView()
            //     .tabItem {
            //         Label("Statistics", systemImage: "chart.bar.fill")
            //     }

            //            // Placeholder for future settings or more features
            //            NavigationStack {
            //                VStack(spacing: 20) {
            //                    Image(systemName: "person.crop.circle.fill")
            //                        .font(.system(size: 60))
            //                        .foregroundColor(.blue)
            //
            //                    Text("Workout Tracker")
            //                        .font(.largeTitle)
            //                        .bold()
            //
            //                    Text("Track your progress and level up!")
            //                        .font(.subheadline)
            //                        .foregroundColor(.secondary)
            //                        .multilineTextAlignment(.center)
            //
            //                    VStack(spacing: 12) {
            //                        Text("Features:")
            //                            .font(.headline)
            //
            //                        FeatureRow(icon: "flame.fill", text: "Track workouts with timer")
            //                        FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Progress graphs")
            //                        FeatureRow(icon: "trophy.fill", text: "Level up system")
            //                        FeatureRow(icon: "shield.fill", text: "Persistent data with SwiftData")
            //                    }
            //                    .padding()
            //                    .background(Color(.secondarySystemBackground))
            //                    .clipShape(RoundedRectangle(cornerRadius: 12))
            //                    .padding(.horizontal)
            //                }
            //                .padding()
            //                .navigationTitle("About")
            //                .navigationBarTitleDisplayMode(.inline)
            //            }
            //            .tabItem {
            //                Label("About", systemImage: "info.circle")
            //            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)

            Text(text)
                .font(.subheadline)

            Spacer()
        }
    }
}

//#Preview {
//    let config = ModelConfiguration(isStoredInMemoryOnly: true)
//    let container = try! ModelContainer(
//        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
//        configurations: config)
//
//    return ContentView()
//        .modelContainer(container)
//}

#Preview {
    return ContentView()
}
