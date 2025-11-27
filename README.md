# Pomodoro for macOS

A beautiful, native macOS Pomodoro timer app built with SwiftUI. It features a clean interface, customizable timers, and integrated audio controls for a focused work environment.

## Features

- **Customizable Timer**:
  - **Work**: Adjustable duration (default 25 min).
  - **Short Break**: Adjustable duration (default 5 min).
  - **Long Break**: Adjustable duration (default 15 min).
  - **Auto-start**: Options to auto-start work and break timers.
- **Visual Progress**: Circular progress indicator that updates in real-time.
- **Audio Integration**:
  - **Lofi Beats**: One-click toggle to play/pause a curated Lofi playlist on Spotify.
  - **Rain Sounds**: Built-in rain sounds with adjustable volume control.
  - **Smart Audio**: Options to automatically pause audio during breaks.
- **Menu Bar Support**: View the remaining time directly in your menu bar.
- **Floating Window**: The app window floats above other windows for easy visibility.
- **Native Design**: Uses standard macOS visual effects (translucency) and controls.

## Requirements

- macOS 12.0 or later
- Spotify Desktop App (for Lofi Beats integration)

## Installation

1. Clone the repository.
2. Open `pomodoro.xcodeproj` in Xcode.
3. Build and Run (Cmd + R).

## Usage

- **Start/Pause**: Click the large play/pause button in the center.
- **Reset**: Click the reset arrow in the top right.
- **Settings**: Click the gear icon to access:
  - Duration settings for Work, Short Break, and Long Break.
  - Auto-start preferences.
  - Audio behavior settings (pause on break).
  - Quit application.
- **Audio Controls**:
  - Toggle "Lofi Beats" to control Spotify.
  - Toggle "Rain Sounds" for background noise.
  - Adjust rain volume with the slider when enabled.

## Tech Stack

- **SwiftUI**: User Interface.
- **AppKit**: Window management and system integration.
- **AVFoundation**: Audio playback (Rain sounds).
- **AppleScript**: Spotify control integration.
- **Combine**: Reactive state management.

## License

[MIT License](LICENSE)
