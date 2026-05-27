# Akademia App

Akademia App is an iOS SwiftUI prototype for a student learning experience. The app includes an authentication flow, a summary dashboard, course screens, flashcards, services, profile controls, streaks, achievements, and progress tracking.

## Features

- Login flow with email/phone and password steps
- Main summary screen with calendar activity and schedule blocks
- Courses tab with native SwiftUI course UI
- Flashcards tab with session completion feedback
- Services tab for student-facing actions
- Profile modal with sign-out flow
- Days streak screen
- Progress dashboard with XP, level progress, achievements, competitions, and recent activity
- Custom asset catalog for logos, badges, avatars, and backgrounds

## Tech Stack

- Swift
- SwiftUI
- Swift Charts
- Xcode project format
- iOS deployment target: 26.2

## Project Structure

```text
Akademia.xcodeproj/          Xcode project
Akademia/                    App source code and assets
Akademia/AkademiaApp.swift   App entry point
Akademia/LoginView.swift     Authentication flow
Akademia/MainSummaryView.swift
Akademia/CoursesTabView.swift
Akademia/CardsTabView.swift
Akademia/ServicesTabView.swift
Akademia/ProgressTabView.swift
Akademia/Assets.xcassets/    Images, icons, badges, and backgrounds
```

## Requirements

- macOS with Xcode installed
- iOS simulator or physical iPhone supported by the configured deployment target

Because the project currently targets iOS 26.2, use an Xcode version that includes a compatible iOS SDK. If your Xcode version does not support that target, lower `IPHONEOS_DEPLOYMENT_TARGET` in the project settings before building.

## Run Locally

1. Clone the repository:

   ```bash
   git clone https://github.com/vermiliona/Akademia-App.git
   cd Akademia-App
   ```

2. Open the project:

   ```bash
   open Akademia.xcodeproj
   ```

3. Select an iOS simulator in Xcode.

4. Press `Cmd + R` to build and run.

## Notes

This repository intentionally excludes local agent configuration, Codex/Claude helper files, Xcode user data, and other machine-specific files through `.gitignore`.
