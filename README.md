# task_goat_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# Task Goat

Task Goat is a local-first Flutter task app.

## Features

- Create, edit, complete, and delete tasks
- Persist tasks in SQLite
- Enable or disable a daily local reminder at 9:00 AM
- Completed tasks remain in the list with strikethrough styling

## Reminder behavior

The reminder is a local notification scheduled with the device's local time zone.
The Android release has not requested exact-alarm permission; delivery may be
adjusted by the device. Notification permission is requested only when the daily
reminder is enabled.
