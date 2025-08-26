# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Sleep AI is a SwiftUI-based iOS/macOS application built with Swift and SwiftData for persistent storage. The application appears to be in early development stage as a sleep tracking or analysis application.

## Tech Stack

- **Language**: Swift
- **UI Framework**: SwiftUI
- **Data Persistence**: SwiftData
- **Platform**: iOS/macOS (universal app)
- **Minimum Deployment Target**: Check project settings in Xcode

## Architecture

### Core Components

1. **sleep_AiApp.swift**: Main app entry point
   - Sets up SwiftData ModelContainer
   - Configures persistent storage
   - Provides WindowGroup with ContentView

2. **ContentView.swift**: Primary UI view
   - Implements NavigationSplitView pattern
   - Manages Item list with CRUD operations
   - Uses SwiftData @Query for data fetching

3. **Item.swift**: Data model
   - SwiftData @Model for persistence
   - Currently tracks timestamps only

## Development Commands

### Building & Running
```bash
# Open project in Xcode
open "sleep Ai/sleep Ai.xcodeproj"

# Build from command line
xcodebuild -project "sleep Ai/sleep Ai.xcodeproj" -scheme "sleep Ai" build

# Run tests
xcodebuild -project "sleep Ai/sleep Ai.xcodeproj" -scheme "sleep Ai" test
```

### Testing
- **Unit Tests**: Located in `sleep AiTests/`
- **UI Tests**: Located in `sleep AiUITests/`

Run specific test:
```bash
xcodebuild -project "sleep Ai/sleep Ai.xcodeproj" -scheme "sleep Ai" \
  -only-testing:"sleep AiTests/YourTestClass/yourTestMethod" test
```

## Project Structure

```
sleep Ai/
├── sleep Ai.xcodeproj/     # Xcode project configuration
├── sleep Ai/               # Main app code
│   ├── sleep_AiApp.swift   # App entry point
│   ├── ContentView.swift   # Main UI view
│   ├── Item.swift          # Data model
│   └── Assets.xcassets/    # Image and color assets
├── sleep AiTests/          # Unit tests
└── sleep AiUITests/        # UI tests
```

## Key Development Patterns

### SwiftData Integration
- Models use `@Model` macro for automatic persistence
- Views access ModelContext via `@Environment(\.modelContext)`
- Query data using `@Query` property wrapper
- All database operations should be wrapped in `withAnimation` for smooth UI updates

### SwiftUI Best Practices
- Use NavigationSplitView for iPad/Mac compatibility
- Implement proper deletion with `.onDelete` modifier
- Add toolbar items for common actions (Add, Edit)
- Always provide preview providers for SwiftUI views

## Current Implementation Status

The app currently implements a basic item tracking system with:
- Create new items with timestamps
- Display items in a list
- Delete items with swipe gesture
- Navigation to item detail view

## Future Development Considerations

When extending this application for sleep tracking functionality, consider:
- Expanding the Item model to include sleep data (duration, quality, phases)
- Implementing HealthKit integration for sleep data
- Adding charts/visualizations for sleep patterns
- Implementing notifications for sleep reminders
- Adding data export capabilities

## Code Conventions

- Use SwiftUI's declarative syntax
- Follow Swift naming conventions (camelCase for properties, PascalCase for types)
- Keep views small and composable
- Separate business logic from UI code
- Use private functions for view-specific logic
- Always handle errors appropriately (especially with SwiftData operations)