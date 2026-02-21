# AGENTS.md - Coding Guidelines for Workout Tracker

## Build/Test/Lint Commands

### Build & Run
- Don't build and run code yourself, let the developer handle building
- This is an Xcode project - use Cmd+R or Cmd+B in Xcode

### No External Linting
- No SwiftLint or other linters configured
- Follow style guidelines below manually
- Xcode's built-in formatting (Ctrl+I) is acceptable

### Testing
- No test target currently exists
- To run tests: Cmd+U in Xcode (when tests exist)
- To run a single test: Click the diamond icon next to the test function

## Code Style Guidelines

### Imports
- Order: `Foundation` first, then framework-specific imports (SwiftUI, SwiftData)
- Group with blank line between Foundation and UI framework imports
- Example:
```swift
import Foundation
import SwiftData
import SwiftUI
```

### Formatting
- **Indentation**: 4 spaces (no tabs)
- **Line length**: Max 100 characters
- **Trailing whitespace**: Remove before committing
- **Blank lines**: One between methods, two between MARK sections
- Use Xcode's trailing closure syntax where appropriate

### Types & Naming
- **Types**: PascalCase (e.g., `ExerciseLevel`, `WorkoutSession`)
- **Properties/Variables**: camelCase (e.g., `currentLevelIndex`, `totalReps`)
- **Private vars**: Leading underscore not used; mark as `private`
- **Boolean properties**: Use `is`/`has` prefixes (e.g., `isFormValid`)
- **Computed properties**: Place after stored properties, before methods

### SwiftData Models
```swift
@Model
final class Exercise {
    var id: UUID
    var name: String
    
    @Relationship(deleteRule: .cascade, inverse: \ExerciseLevel.exercise)
    var levels: [ExerciseLevel]
    
    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}
```

### SwiftUI Views
```swift
struct ExerciseRowView: View {
    let exercise: Exercise
    @State private var isExpanded = false
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        // Implementation
    }
    
    // MARK: - View Building Blocks
    
    @ViewBuilder
    private var headerView: some View {
        // Extracted view component
    }
}
```

### MARK Organization
Use MARK comments to structure files:
```swift
// MARK: - Properties

// MARK: - Initialization

// MARK: - View Body

// MARK: - View Building Blocks

// MARK: - Helpers

// MARK: - Preview
```

### Error Handling
Define custom errors conforming to `LocalizedError`:
```swift
enum ValidationError: LocalizedError {
    case emptyFields
    case invalidReps(levelIndex: Int)
    
    var errorDescription: String? {
        switch self {
        case .emptyFields: return "Please fill all required fields"
        case .invalidReps(let index): return "Level \(index + 1) must be positive"
        }
    }
}
```

### Comments
- **Documentation comments**: Use `///` for public APIs and helper functions
- **Inline comments**: Use `//` sparingly, prefer self-documenting code
- **Section markers**: Use `// MARK: - Section Name`

### Access Control
- Default to `private` for implementation details
- Use `fileprivate` only when necessary
- Mark classes as `final` when not intended for subclassing

### SwiftUI Patterns
- Use `@ViewBuilder` for complex view composition
- Extract subviews into private computed properties or separate structs
- Use `@State` for local view state, `@Binding` for parent-child communication
- Access `modelContext` via `@Environment`

### Previews
Always include preview providers with sample data:
```swift
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Exercise.self, ExerciseLevel.self,
        configurations: config)
    
    return MyView()
        .modelContainer(container)
}
```

## Project Structure

```
workout-tracker/
├── Models/           # SwiftData @Model classes
├── Views/            # SwiftUI Views
│   └── Components/   # Reusable view components
├── Assets.xcassets/  # Images and colors
├── ContentView.swift # Root tab view
└── workout_trackerApp.swift  # App entry point
```

## Architecture Notes

- **Data Layer**: SwiftData with `@Model` classes (Exercise, WorkoutSession, etc.)
- **UI Layer**: SwiftUI views with `@Query` for data fetching
- **No ViewModels**: Use SwiftUI's built-in state management
- **Relationships**: Define with `@Relationship` and cascade delete rules
- **Dummy Data**: Automatically injected in simulator via `injectDummyDataIfNeeded()`

## Testing

No tests currently exist. When adding tests:
- Create `workout-trackerTests/` target
- Test model logic (progress calculations, validation)
- Use in-memory SwiftData containers for unit tests

## Requirements

- iOS 17.0+ (SwiftData requirement)
- Xcode 15+
- Swift 5.9+
