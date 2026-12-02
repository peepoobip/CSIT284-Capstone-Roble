# Attendance Checker

A QR-based attendance app built with Flutter and Firebase Realtime Database. Teachers create class sessions, and students mark themselves present using the session code or QR.

## Features

- Role selection: teacher or student
- Teacher: create, rename, close, reopen, and delete sessions
- Teacher: live list of sessions and the students marked present
- Student: enter a session code to be marked present (simulated scan, no camera)
- Duplicate check, so a student can only be marked present once per session
- Closed sessions reject new attendance
- Light and dark mode
- Data stored in Firebase Realtime Database

## Tech Stack

- Flutter (Dart)
- Firebase Core
- Firebase Realtime Database (Singapore region)

## Project Structure

```
lib/
  main.dart
  theme.dart
  format.dart
  data/
    attendance_repository.dart
    realtime_attendance_repository.dart
  models/
    sessions.dart
  screens/
    role_select_screen.dart
    teacher_home_screen.dart
    session_detail_screen.dart
    student_screen.dart
  widgets/
    animations.dart
    app_background.dart
```

## Database Structure

```
sessions
  {sessionId}
    title
    createdAt
    isOpen
    attendees
      {studentId}
        studentId
        name
        scannedAt
```

## CRUD Operations

| Operation | Where it happens |
|---|---|
| Create | Teacher creates a new session |
| Read | Teacher views sessions and attendees in real time |
| Update | Teacher renames, closes, or reopens a session; student is marked present |
| Delete | Teacher deletes a session or removes an attendee |

## Getting Started

1. Clone the repository and open the folder in VS Code.
2. Install dependencies:

   ```
   flutter pub get
   ```

3. Make sure your Firebase project has a Realtime Database, and update the config in `lib/main.dart` with your own Firebase options and `databaseURL`.
4. Run the app:

   ```
   flutter run
   ```

## Scope

- One class or section only
- No report export
- Prototype: database rules are open for development and should be restricted before real use

## Status

- [x] Role select screen
- [x] Teacher home and session