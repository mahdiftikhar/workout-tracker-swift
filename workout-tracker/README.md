# Workout Tracker for iOS

A comprehensive workout tracking application for iPhone built with SwiftUI and SwiftData. Track exercises, monitor progress, level up through difficulty tiers, and visualize your fitness journey with detailed statistics.

## Features
f
### **Fully Implemented**
- **Exercise Management**: Create, edit, and delete exercises with custom difficulty levels
- **Level Progression System**: Automatic level advancement based on accumulated reps
- **Workout Tracking**: Timer-based session tracking with set-by-set rep counting
- **Comprehensive Statistics**: Weekly summaries, progress tracking, and performance analytics
- **Persistent Data Storage**: SwiftData-backed storage that survives app restarts
- **Progress Visualization**: Progress bars, trend charts, and historical data views

### **Partially Implemented / Planned**
- **Advanced Graph Visualization**: Basic chart placeholders ready for Charts framework integration
- **Manual Level-Up Control**: Automatic progression with option for manual confirmation

## Screenshots
*(Screenshots would be added here after running the app)*

## Getting Started

### Prerequisites
- Xcode 15 or later
- iOS 17.0+ (SwiftData requires iOS 17)
- Swift 5.9+

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/workout-tracker.git
   ```
2. Open `workout-tracker.xcodeproj` in Xcode
3. Select your target device or simulator (iOS 17.0+)
4. Build and run the project (⌘ + R)

## Project Structure

```mermaid
graph TB
    A[workout-tracker] --> B[workout-tracker.xcodeproj]
    A --> C[workout-tracker/]
    C --> D[Models/]
    C --> E[Views/]
    C --> F[Assets.xcassets/]
    C --> G[ContentView.swift]
    C --> H[workout_trackerApp.swift]
    
    D --> D1[Exercise.swift]
    D --> D2[ExerciseLevel.swift]
    D --> D3[WorkoutSession.swift]
    D --> D4[WorkoutSet.swift]
    
    E --> E1[ExercisesListView.swift]
    E --> E2[ExerciseDetailView.swift]
    E --> E3[WorkoutTrackingView.swift]
    E --> E4[WorkoutHistoryView.swift]
    E --> E5[AddEditExerciseView.swift]
    E --> E6[StatisticsView.swift]
    E --> E7[tabs/]
```

## Architecture

### Data Models (SwiftData)

```mermaid
erDiagram
    Exercise ||--o{ ExerciseLevel : "has levels"
    Exercise ||--o{ WorkoutSession : "has workouts"
    WorkoutSession ||--o{ WorkoutSet : "contains sets"
    
    Exercise {
        UUID id PK
        string name
        string description
        datetime createdAt
        int totalReps
        int currentLevelIndex
    }
    
    ExerciseLevel {
        UUID id PK
        string name
        int goalReps
        int order
        int goalRepsCumulative
        UUID exerciseId FK
    }
    
    WorkoutSession {
        UUID id PK
        datetime date
        int totalReps
        UUID exerciseId FK
    }
    
    WorkoutSet {
        UUID id PK
        int reps
        float duration
        int order
        UUID workoutId FK
    }
```

### Model Relationships
- **Exercise** ↔ **ExerciseLevel**: One-to-many (cascade delete)
- **Exercise** ↔ **WorkoutSession**: One-to-many (cascade delete)  
- **WorkoutSession** ↔ **WorkoutSet**: One-to-many (cascade delete)

### Key Model Methods
- `Exercise.updateTotalReps(additionalReps:)`: Updates total reps and automatically levels up
- `Exercise.progressToNextLevel`: Computes progress percentage (0.0-1.0)
- `WorkoutSession.recalculateTotalReps()`: Recalculates from sets

## Navigation Flow

```mermaid
graph TD
    A[ContentView - TabView] --> B[Exercises Tab]
    A --> C[Statistics Tab]
    A --> D[About Tab]
    
    B --> E[ExercisesListView]
    E -->|Select| F[ExerciseDetailView]
    E -->|Add/Edit| G[AddEditExerciseView]
    
    F -->|Start Workout| H[WorkoutTrackingView]
    F -->|View History| I[WorkoutHistoryView]
    I -->|Select| J[WorkoutDetailView]
    
    F -->|Save| K[Update Exercise Reps & Level]
    K --> L[Persist with SwiftData]
    
    C --> M[StatisticsView]
    M -->|Weekly Trends| N[Chart Visualization]
    M -->|Exercise Progress| O[Progress Overview]
```

## Usage Guide

### 1. **Creating Exercises**
- Tap the "+" button in the Exercises tab
- Enter exercise name and optional description
- Add levels with names and goal rep counts
- Save to create the exercise

### 2. **Tracking Workouts**
- Select an exercise from the list
- Tap "Start Workout"
- Use the timer controls (Start/Pause/Reset)
- Enter reps for each set and tap "Add Set"
- Tap "Finish Workout" to save

### 3. **Monitoring Progress**
- View exercise details to see current level and progress
- Check Statistics tab for overall trends
- Review workout history for specific exercises
- Watch the progress bar fill as you approach next level

### 4. **Managing Data**
- Swipe left on exercises to edit or delete
- View detailed workout history with set-by-set breakdown
- All data automatically persists between app sessions

## Technical Implementation

### **SwiftData Integration**
```swift
// Schema configuration in workout_trackerApp.swift
let schema = Schema([
    Exercise.self,
    ExerciseLevel.self,
    WorkoutSession.self,
    WorkoutSet.self,
])

// Model queries throughout the app
@Query(sort: \Exercise.name) private var exercises: [Exercise]
```

### **Key SwiftUI Features**
- **@Model** macro for data models
- **@Query** for reactive data fetching
- **@Environment(\.modelContext)** for data operations
- **NavigationStack** for modern navigation
- **Sheet** presentations for modals
- **@State** and **@Binding** for view state management

### **Performance Considerations**
- Lazy loading with `LazyVGrid` for statistics
- Efficient filtering with `@Query` predicates
- Cascade delete rules for data integrity
- Computed properties minimize database queries

## Statistics & Analytics

The app calculates:
- **Weekly totals**: Workouts and reps completed this week
- **Progress tracking**: Days estimated to reach next level
- **Historical trends**: 7-day workout patterns
- **Performance metrics**: Average reps per workout, set efficiency
- **Level progression**: Current level and progress toward next

## Future Enhancements

### **High Priority**
1. **Charts Framework Integration**: Replace placeholder charts with interactive Swift Charts
2. **Manual Level-Up Confirmation**: Add toggle for automatic vs manual progression
3. **Workout Templates**: Save and reuse common workout routines
4. **Achievements System**: Badges and milestones for motivation

### **Medium Priority**
5. **iCloud Sync**: Cross-device data synchronization
6. **HealthKit Integration**: Import/export workout data
7. **Custom Notifications**: Reminders and goal alerts
8. **Data Export**: CSV/PDF reports of progress

### **Low Priority**
9. **Social Features**: Share progress with friends
10. **Video Demonstrations**: Exercise form guides
11. **Voice Control**: Hands-free workout tracking
12. **WatchOS Companion App**: Apple Watch integration

## Testing

### Manual Test Scenarios
1. **Exercise Management**
   - Create new exercise with multiple levels
   - Edit existing exercise details
   - Delete exercise (should cascade delete related data)

2. **Workout Tracking**
   - Complete workout with multiple sets
   - Verify timer functionality
   - Check data persistence after app restart

3. **Level Progression**
   - Accumulate reps to trigger level up
   - Verify progress calculations
   - Check boundary conditions (max level)

### Unit Test Opportunities
- `Exercise.updateTotalReps()` method
- Progress percentage calculations
- Data model validation rules
- Query predicates and sorting

## Code Quality

### **Best Practices Implemented**
- **Separation of Concerns**: Models, Views, and App logic separated
- **Error Handling**: Comprehensive validation and user feedback
- **Accessibility**: Semantic SwiftUI with appropriate labels
- **Memory Management**: Proper use of SwiftUI lifecycle
- **Data Integrity**: Cascade delete rules and relationship management

### **Code Standards**
- Consistent naming conventions (PascalCase for types, camelCase for properties)
- Comprehensive documentation comments
- Preview providers for all SwiftUI views
- Meaningful error messages

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is available for personal and educational use. For commercial use, please contact the author.

## Acknowledgments

- **SwiftUI** for the declarative UI framework
- **SwiftData** for seamless data persistence  
- **Apple Developer Documentation** for comprehensive guides
- **Mermaid.js** for diagram generation in documentation

---

**Built for fitness enthusiasts everywhere**

*Track your progress, level up your fitness, and achieve your goals!*
