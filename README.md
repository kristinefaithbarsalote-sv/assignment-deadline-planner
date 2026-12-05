# Student Planner (Assignment & Deadline Planner)

A Flutter app that helps students keep track of assignment deadlines and reminds them before they are due. It works offline and saves all data on the device.

## Problem and objectives

Students handle assignments from many subjects at once, and deadlines are often kept in notebooks or chat groups. It is easy to forget one, and a missed deadline can mean lower grades and stress.

**Objectives**

1. Let a student add assignments with a subject, due date, due time, and priority.
2. Check the input and show clear error messages.
3. Show what is pending, due today, overdue, and completed.
4. Let the student filter assignments and see deadlines on a calendar.
5. Save the data on the device so it is still there after the app is closed.
6. Remind the student before each deadline.

**Intended users:** high school and college students.

## Features

- Add an assignment: title, subject, description, due date, due time, priority (Low, Medium, High)
- Input validation with error messages
- Home dashboard: Pending, Due Today, Overdue, and Completed counts, plus upcoming deadlines
- Tasks list with filters: All, Pending, Completed, Overdue, High
- Calendar with a marker on dates that have deadlines, and a list of what is due on the selected date
- Mark an assignment as completed, or delete it (with a confirmation)
- Local storage with Hive (data stays after closing the app)
- Reminder notifications: 1 day before, 1 hour before, and at the deadline (past reminders are skipped)

## Screens

| Screen | What it does |
| --- | --- |
| Home | Dashboard cards and the next upcoming deadlines |
| Tasks | Full list of assignments with filters |
| Calendar | Monthly calendar with deadline markers |
| Add Assignment | Form to create a new assignment |

## How to run

Requirements: Flutter (Dart 3.14 or newer) and, for the phone, Android Studio's Android SDK.

```
flutter pub get
```

**On an Android phone** (USB debugging on):

```
flutter devices
flutter run
```

**In Chrome** (notifications need a regular Chrome window, so use the web server and open the address in Chrome):

```
flutter run -d web-server --web-port 8090
```

Then open `http://localhost:8090`.

**Build the installable APK:**

```
flutter build apk --release
```

The file is at `build/app/outputs/flutter-apk/app-release.apk`. Send it to the phone as a file and do not rename it.

## Project structure

```
lib/
  main.dart                          App entry point and theme
  models/
    task.dart                        Task data class
  services/
    task_storage.dart                Hive storage (add, read, update, delete, toggle)
    notification_service.dart        Schedules and cancels reminders
    web_notifier.dart                Chooses the browser or the empty version
    web_notifier_web.dart            Browser notifications (Chrome)
    web_notifier_stub.dart           Empty version used on Android
  screens/
    main_screen.dart                 Bottom navigation and New Task button
    dashboard_screen.dart            Home
    task_list_screen.dart            Tasks
    calendar_screen.dart             Calendar
    add_task_screen.dart             Add Assignment form
  widgets/
    task_card.dart                   One assignment card
    dashboard_stat_card.dart         One count card on Home
```

## Data storage

Assignments are saved with **Hive** in a box named `tasks`. Each assignment is stored as a record with: id, title, subject, description, due date, priority, completed status, and creation time. The data stays on the device after the app is closed. There is no login and no cloud.

## Input validation

| Field | Rule | Message |
| --- | --- | --- |
| Title | Required | Assignment title is required. |
| Title | At least 3 characters | Enter at least 3 characters. |
| Subject | Required | Subject is required. |
| Due date | Must be chosen | Please select a due date. |
| Due time | Must be chosen | Please select a due time. |
| Deadline | Cannot be in the past | The deadline cannot be in the past. |

## Notifications

- **Android:** reminders are scheduled with the phone's alarm system, so they can appear even when the app is closed. No internet is needed. Android 13 and above asks for notification permission the first time. Reminders may arrive a few minutes late, and some phones (for example with battery saver or auto-start limits) can block them. If so, set the app's battery option to unrestricted.
- **Chrome:** a browser cannot schedule notifications for later, so a timer inside the page shows them. They appear only while the tab is open, and Chrome asks for permission the first time you save an assignment.

## Packages used

| Package | Purpose |
| --- | --- |
| hive, hive_flutter | Local storage |
| table_calendar | Calendar screen |
| intl | Date and time formatting |
| flutter_local_notifications | Reminder notifications |
| timezone | Notification time zones |
| web, flutter_web_plugins | Browser notifications in Chrome |
| cupertino_icons, material_ui | Declared in `pubspec.yaml` (the screens use Flutter's built-in Material widgets and icons) |
| flutter_lints | Code style checks (development only) |

## AI disclosure

[Fill in. Example: "We used an AI assistant, Claude by Anthropic, to help generate and debug parts of the source code, the proposal, and the presentation script. We reviewed the code, tested the app, and can explain how it works. The parts we wrote or changed ourselves are: ..."]

## Team

| Member | Role |
| --- | --- |
| [Member 1] | [For example: UI design, Figma, screens] |
| [Member 2] | [For example: storage, validation, notifications, testing] |

Figma wireframes: [paste link]

## Testing

Test cases, results, and the user manual with screenshots: [add the link or file name].

Tested on: Infinix Hot 30 Play (Android 13) and Google Chrome.

## Limitations and future work

- No login or cloud sync, so data stays on one device.
- Assignments cannot be edited after saving; they can only be completed or deleted.
- Reminders can be delayed or blocked by some phones' battery settings, and in Chrome they work only while the tab is open.
- Future work: editing assignments, cloud backup, and recurring assignments.
