# مهام (Tasks) — portfolio app note

**What it does.** A daily task manager in Arabic (RTL) with a full English mode.
Today screen with checkboxes and a circular progress ring; add/edit a task with title,
optional note, priority, due date and list; lists screen with a count per list and
inline task toggles; stats screen with completed-this-week, day streak, a 7-day bar
chart and a per-list breakdown. Light and dark themes, teal accent #0E7C86.
All data is stored locally with shared_preferences — no backend, no network.

**Stack.** Flutter 3.50 / Dart 3.14, Material 3, ChangeNotifier state (no state package),
shared_preferences for local JSON persistence, flutter_localizations for Arabic RTL and
Material strings, Almarai bundled as the UI font, custom painters for the ring and the
chart. `flutter analyze` → No issues found. Golden tests render the screenshots.

## Screenshots

| Today, light | Add task, light |
| --- | --- |
| <img src="screenshots/tasks-today-light.png" width="230" alt="Today screen, light theme"> | <img src="screenshots/tasks-task-editor-light.png" width="230" alt="Add task screen, light theme"> |

| Lists, dark | Stats, dark |
| --- | --- |
| <img src="screenshots/tasks-lists-dark.png" width="230" alt="Lists screen, dark theme"> | <img src="screenshots/tasks-stats-dark.png" width="230" alt="Stats screen, dark theme"> |

**How to run.** Open the folder in Android Studio (or `flutter pub get` then
`flutter run`). Regenerate the screenshots with `flutter test --update-goldens`.

**نبذة للعرض.** تطبيق مهام يومية بالعربي مع دعم كامل للإنجليزي: تنظيم المهام في قوائم،
أولويات ومواعيد، نسبة إنجاز اليوم، سلسلة أيام متواصلة وإحصائيات أسبوعية، ووضع ليلي.
كل البيانات محفوظة على الجهاز بدون إنترنت.
