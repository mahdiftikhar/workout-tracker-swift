import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        ExercisesListView()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self, WorkoutSession.self, WorkoutSet.self,
        configurations: config)

    return ContentView()
        .modelContainer(container)
}
