<h1 align="center">Hourly Chime</h1>

<p align="center">
  <img src="assets/ic_logo_rectangle_light.png" width="150" alt="Hourly Chime Light Logo">
  <img src="assets/ic_logo_rectangle_dark.png" width="150" alt="Hourly Chime Dark Logo">
</p>

<p align="center">
  A simple hourly chime app built with Flutter, inspired by the original iOS Hourly Chime.
</p>

## Features

- Hourly chime notifications in the background
- Multiple chime tones to choose from
- Dark & light themed app icon/logos
- Simple, single-page UI with custom switch widget


## Used Flutter Packages

- **State management**
  - Built-in `setState()`

- **Data & models**
  - [freezed](https://pub.dev/packages/freezed) – immutable models & unions
  - [json_serializable](https://pub.dev/packages/json_serializable) – JSON (de)serialization

- **Storage**
  - [shared_preferences](https://pub.dev/packages/shared_preferences) – persist user preferences

- **Notifications**
  - [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) – local notification scheduling

- **App metadata**
  - [icons_launcher](https://pub.dev/packages/icons_launcher) – generate app icons
  - [launcher_name](https://pub.dev/packages/launcher_name) – rename app bundle


## Screenshots
<p align=center>
  <img src="screenshots/1.Hourly Chime-1284x2778.png" width="150">
  <img src="screenshots/2.Hourly Chime-1284x2778.png" width="150">
  <img src="screenshots/3.Hourly Chime-1284x2778.png" width="150">
</p>

## Project Structure

The project follows a layered structure that separates core utilities, data logic, and UI components:
```
lib/
├── main.dart                                     <-- App entry point
├── core/                                         <-- Core utilities shared across the app
│   ├── constants/                                <-- Global constants (keys, colors, etc.)
│   │   ├── chime_tone_key.dart                   <-- Keys/IDs for chime tones
│   │   └── colors.dart                           <-- Centralized color definitions
│   ├── services/                                 <-- Low-level services (platform / system)
│   │   └── notification_service.dart             <-- Handles scheduling & showing notifications
│   └── utils/                                    <-- General-purpose helper functions
│       ├── chime_helpers.dart                    <-- Helpers related to chime logic
│       └── ui_helpers.dart                       <-- Helpers for building / styling UI
│
├── data/                                         <-- Data layer: models, sources, repositories
│   ├── data_sources/                             <-- Raw data access (local storage, APIs, etc.)
│   │   ├── chime_tone_datasource.dart            <-- Provides available chime tones (from constants)
│   │   └── user_preference_datasource.dart       <-- Reads/writes user preferences (e.g. SharedPreferences)
│   ├── model/                                    <-- Data models used across the app
│   │   ├── chime_tone.dart                       <-- Model for a single chime tone
│   │   ├── user_preference.dart                  <-- Freezed model for user preferences
│   │   ├── user_preference.freezed.dart          <-- Freezed generated file (immutability, copyWith, etc.)
│   │   └── user_preference.g.dart                <-- Generated file (e.g. JSON serialization / Hive adapter)
│   └── repositories/                             <-- Abstractions over data sources for the UI/business logic
│       └── user_preference_repository.dart       <-- High-level interface to manage user preferences
│
└── ui/                                           <-- Presentation layer (widgets, pages)
    ├── widgets/                                  <-- Custom made widgets for the app
    │   └── chime_switch.dart                     <-- Custom Switch widget
    └── chime_list_page.dart                      <-- Front Page showing list of chime options

```