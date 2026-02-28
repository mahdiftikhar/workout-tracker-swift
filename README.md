# Workout Tracker

A native iOS workout tracking application built with SwiftUI and SwiftData, designed for progressive exercise programs with level-based progression tracking.

## Personal Project

This app was built for my personal fitness journey. I wanted a clean, focused tool to track progressive exercises (like pull-ups, dips, and other bodyweight movements) where I could define difficulty levels and track advancement over time. It's not meant to be a general-purpose fitness app—it's a personal utility tailored to how I train.

## Technical Stack

- **UI Framework**: SwiftUI
- **Data Persistence**: SwiftData
- **Minimum iOS Version**: 17.0
- **Architecture**: MVVM-free, leveraging SwiftUI's native state management
- **Language**: Swift 5.9+

## Data Model

```mermaid
erDiagram
    Exercise ||--o{ ExerciseLevel : "has many"
    Exercise ||--o{ WorkoutSession : "has many"
    WorkoutSession ||--o{ WorkoutSet : "has many"

    Exercise {
        uuid id PK
        string name
        string desc
        date createdAt
        int totalReps
        int currentLevelIndex
    }

    ExerciseLevel {
        uuid id PK
        string name
        int goalReps
        int order
        uuid exerciseId FK
    }

    WorkoutSession {
        uuid id PK
        date date
        int levelIndex
        uuid exerciseId FK
    }

    WorkoutSet {
        uuid id PK
        int reps
        double duration
        int order
        uuid workoutId FK
    }
```

## Features

- **Exercise Management**: Create and manage exercises with multiple difficulty levels
- **Level Progression**: Track progress across levels with goal-based rep targets
- **Workout Logging**: Record sets, reps, and duration for each workout session
- **Progress Visualization**: View personal bests and progress percentages per level
- **History Tracking**: Complete workout history with date-based organization
- **Statistics Dashboard**: Aggregate stats across all workouts

## Project Structure

```
workout-tracker/
├── Models/
│   ├── Exercise.swift          # Core exercise entity with level management
│   ├── ExerciseLevel.swift     # Difficulty level with goal reps
│   ├── WorkoutSession.swift    # Single workout event
│   └── WorkoutSet.swift        # Individual set within a session
├── Views/
│   ├── ExercisesListView.swift       # Main exercise list
│   ├── ExerciseDetailView.swift      # Exercise details & level progress
│   ├── AddEditExerciseView.swift     # Exercise creation/editing
│   ├── WorkoutTrackingView.swift     # Active workout logging
│   ├── WorkoutHistoryView.swift      # Historical workout data
│   └── Components/                   # Reusable UI components
├── ContentView.swift
└── workout_trackerApp.swift    # App entry point with data injection
```

## Key Implementation Details

- **SwiftData Relationships**: Uses `@Relationship` with cascade delete rules for automatic cleanup
- **Computed Properties**: Level progress, personal bests, and totals computed dynamically
- **JSON Data Injection**: Initial exercise data loaded from bundled JSON on first launch
- **Launch Animation**: Branded launch screen with animated transition to main content

## Building

1. Open `workout-tracker.xcodeproj` in Xcode
2. Select an iOS 17+ simulator or device
3. Build and run (Cmd+R)
