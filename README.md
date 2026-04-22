# DailyDraw

DailyDraw is an iOS app that helps you build a daily drawing habit.  
Create one drawing per day, revisit previous days in a calendar, and keep your streak going.

## Features

- Daily canvas for creating and editing today’s drawing
- Calendar view to browse your drawing history
- Per-day drawing detail view
- Streak tracking
- Local persistence for saved drawings
- Notification support to remind you to draw

## Tech Stack

- Swift
- SwiftUI
- PencilKit

## Getting Started

1. Clone this repository.
2. Open `DailyDraw.xcodeproj` in Xcode.
3. Select an iOS Simulator (or a connected device).
4. Build and run the app.

## Project Structure

- `DailyDraw/Views` - SwiftUI screens and reusable UI components
- `DailyDraw/ViewModels` - Presentation logic and state management
- `DailyDraw/Models` - Core app models
- `DailyDraw/Persistence` - Local storage layer
- `DailyDraw/Utilities` - Shared helpers and extensions

## Notes

- Drawings are stored locally on device.
- Notifications require user permission.

## License

No license has been added yet.  
If you plan to make this public, consider adding a license file (for example, MIT).
