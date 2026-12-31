the client app will be made using Flutter
# Features
- Task modification (Create, edit, delete)
- List tasks
- Send a daily local notification

---

## Step-by-Step Plan

### Phase 1: Project Setup
1. Create a new Flutter project (`flutter create task_goat_app`)
2. Add dependencies to `pubspec.yaml`:
   - `sqflite` — local SQLite database for task persistence
   - `flutter_local_notifications` — local notifications
   - `timezone` — schedule notifications in the user's local time zone
   - `intl` — date/time formatting
3. Confirm supported platforms before implementation. The release steps below target Android; add the platform setup and release steps for iOS if it is in scope.
4. Choose and document a unique application ID/package name and the minimum supported OS versions.
5. Set up project folder structure:
   ```
   lib/
     main.dart
     models/
       task.dart
     data/
       database_helper.dart
     screens/
       home_screen.dart
       task_form_screen.dart
     services/
       notification_service.dart
     widgets/
       task_tile.dart
   ```

### Phase 2: Data Model
6. Define `Task` model:
   - `id` (int, auto-generated)
   - `title` (String)
   - `description` (String)
   - `isCompleted` (bool, default false)
   - `createdAt` (DateTime)
   - `updatedAt` (DateTime)
7. Define task behavior:
   - Require a non-empty title; description may be empty.
   - Allow completion to be changed from the task list and persist it.
   - Show tasks with the most recently created first; completed tasks remain visible.
   - Update `updatedAt` whenever a task is edited or its completion changes.

### Phase 3: Database & Persistence
8. Create `DatabaseHelper` singleton:
   - Open/close database with `openDatabase()`
   - `createTable()` — create tasks table on first run
   - `insertTask(Task)` — add new task
   - `getAllTasks()` — fetch all tasks
   - `updateTask(Task)` — update existing task
   - `deleteTask(int id)` — remove task by ID
   - `getTaskById(int id)` — fetch single task (for edit)
9. Handle database errors explicitly and define a schema version/migration approach before adding future schema changes.

### Phase 4: Task CRUD Screens
10. **Home Screen** (list tasks):
   - Display tasks in the defined order and refresh after create, edit, delete, or completion changes
   - Each task shown as a tile: title, description, completion checkbox
   - Completed tasks shown with strikethrough styling
   - Tap tile → navigate to Task Form screen (edit mode) with the selected task
   - Add button → navigate to Task Form screen (create mode)
   - Provide clear loading, empty-list, and error states
11. **Task Form Screen** (Create & Edit, accepting an optional `Task?`):
   - Two text fields: title and description (pre-filled when editing an existing task)
   - Validate that the title is not empty
   - Save button: "Add Task" calls `DatabaseHelper.insertTask()` in create mode; "Update" calls `DatabaseHelper.updateTask()` in edit mode
   - "Delete" button (edit mode only) removes task via `DatabaseHelper.deleteTask()` after confirmation
   - Show save/database errors without losing the user's input; navigate back to Home screen after save or delete

### Phase 5: Notifications
12. Confirm notification behavior: use a local reminder (not a remote push), default to 9:00 AM local time, and let the user enable or disable it. Document whether changing the reminder time is in scope.
13. **Notification Service**:
   - Initialize `FlutterLocalNotificationsPlugin` with the platform-specific settings
   - Channel name: "Task Reminders", channel ID: "task_reminders"
   - Request notification permission at an appropriate point and handle denial
   - Schedule a daily notification using the plugin's supported time-zone-aware scheduling API
   - Ensure the scheduled time follows the user's local time across time-zone changes and device restarts
   - Avoid exact-alarm permissions unless exact delivery is a stated requirement
   - Notification content: "Time to review your tasks!"
   - Handle notification tap → open app to Home screen
   - Verify behavior on each supported platform and OS version

### Phase 6: Styling & Polish
14. Apply consistent theming:
    - Use Material Design 3 (or custom theme) for cohesive look
    - Add padding, rounded corners, and subtle shadows on task tiles
    - Use a clear visual state for completed tasks; do not show a failed state unless one is added to the task model
    - Check text scaling, screen-reader labels, and touch target sizes
15. Add focused tests:
    - Unit tests for task validation and model serialization
    - Database tests for create, read, update, delete, and completion persistence
    - Widget tests for empty/loading/error states, validation, and task interactions
    - Notification tests for permission outcomes, scheduling, and tap handling where supported by the plugin
16. Test on a device or emulator:
    - Verify task CRUD and completion persist after restarting the app
    - Verify notification permission, scheduling, delivery, and tap behavior
    - Check platform-specific issues and record any limitations

### Phase 7: Deployment
17. Set the application ID, app name, version, and release configuration.
18. Build Android release:
    - `flutter build apk --release`
    - Sign with keystore (set up signing config in `android/app/build.gradle`)
    - Keep signing credentials out of source control
19. Publish to Play Store (optional):
    - Create developer account
    - Prepare app listing, screenshots, and privacy policy
    - Complete Play Console testing and policy checks before production release

