# Smart Event Check-in & Crowd Management App

A complete, production-quality offline-first Flutter application designed for real-world event management during college festivals, hackathons, seminars, and conferences. 

## Overview
This application enables event organizers to:
* Create and manage events with customizable capacities.
* Check-in participants using QR codes or manual ID entry.
* Prevent duplicate check-ins and enforce maximum capacity limits.
* Monitor live crowd analytics through a real-time dashboard.
* Work fully offline, storing data locally, and auto-syncing when internet returns.

## Features
* **Event Setup**: Simple interface for event creation.
* **Smart Check-in**: Fast QR scanning via `mobile_scanner` and manual fallback.
* **Offline-First**: Built completely offline using `Hive` NoSQL database.
* **Auto-Sync**: Automatically detects connectivity (`connectivity_plus`) and syncs offline records.
* **Live Dashboard**: Real-time crowd capacity monitoring with dynamic indicators.
* **Search & Logs**: Full history with case-insensitive search by name or ID.

## Technologies Used
* **Framework**: Flutter
* **State Management**: Riverpod
* **Local Storage**: Hive
* **QR Scanning**: mobile_scanner
* **Connectivity**: connectivity_plus

## Folder Structure
The app uses a modular, clean-architecture structure:
* `models/` - Hive data models
* `providers/` - Riverpod state managers
* `screens/` - UI screens
* `services/` - Business logic for local storage and sync
* `widgets/` - Reusable UI components
* `theme/` - App theming
* `utils/` - Constants and helper functions
* `routes/` - Navigation logic

## Installation & Setup
1. Ensure Flutter SDK is installed.
2. Clone this repository.
3. Run `flutter pub get` to fetch dependencies.
4. Run `dart run build_runner build` to generate Hive adapters.
5. Connect an Android emulator or device.
6. Run `flutter run`.

## Future Scope
* Multiple ongoing events support.
* Cloud database integration (Firebase/Supabase) for real cross-device sync.
* Ticket generation and export logs (CSV/PDF).

## Conclusion
This app demonstrates clean architecture, effective state management, and real-world offline handling suitable for a university practical examination.
