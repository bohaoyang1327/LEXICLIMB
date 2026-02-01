# LEXISCLIMB - Climbing Session Tracker

An iOS app for recording your climbing sessions and tracking the routes you've climbed.

## Features

- **Record Climbing Sessions**: Track your climbing sessions with location, date, and notes
- **Track Routes**: Add routes to each session with:
  - Route name
  - Grade (5.5 - 5.13d, V0 - V10)
  - Type (Top Rope, Lead, Boulder, Auto Belay)
  - Completion status
  - Number of attempts
  - Personal notes
- **View History**: Browse all your past climbing sessions
- **Statistics**: See session statistics including total routes, completed routes, and total attempts
- **Edit & Delete**: Edit sessions and routes, or delete them entirely

## Requirements

- iOS 17.0 or later
- Xcode 15.0 or later
- Swift 5.0

## Setup

1. Open `LEXISCLIMB.xcodeproj` in Xcode
2. Select your development team in the project settings
3. Build and run on your iOS device or simulator

## App Structure

- **Models**: Core Data entities for `ClimbSession` and `ClimbRoute`
- **Views**: SwiftUI views for displaying and editing sessions and routes
- **CoreData**: Persistence controller for managing Core Data stack

## Usage

1. Tap the "+" tab to create a new climbing session
2. Enter the location, date, and optional notes
3. Add routes you climbed during the session
4. View your session history in the "Sessions" tab
5. Tap on any session to see details and add more routes

Enjoy tracking your climbing progress!
