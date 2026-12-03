# HabitHero — Sprint 3 Beta (v0.3.0-beta)

A Flutter starter app for the Weeks 16–17 Packages & Beta Polish milestone.

## Included

- **Tier 1:** Welcome screen / simple local sign-in gate.
- **Tier 2:** Dashboard with Create, Read, Update, and Delete actions.
- **Local persistence:** `shared_preferences` saves the display name and item list.
- **Date formatting:** `intl` formats each record's creation date.
- **Material 3:** Seeded color theme, `ChoiceChip` category filters, cards, and modern buttons.
- **Defensive UI:** The editor is scrollable above the keyboard, empty titles are rejected with a `SnackBar`, and corrupted saved JSON is handled without crashing.

## 1. Create or open the Flutter project

If you already have Flutter installed, open a terminal in this project folder and run:

```bash
flutter pub get
flutter run
```

The assignment specifically asks you to install the packages with this command. It is safe to run even though the dependencies are already listed in `pubspec.yaml`:

```bash
flutter pub add shared_preferences intl
```

> This folder contains the Flutter source and package configuration. If you are starting from a completely empty folder, let Flutter generate the platform folders (Android, iOS, web, etc.) with `flutter create .` from this directory before running the app.

## 2. Customize your team's identity

Open `lib/team_crud_template.dart` and edit the six values in **STEP 3 — CUSTOMIZATION ZONE** near the top:

```dart
const String appTitle = 'HabitHero';
const String itemNoun = 'habit';
const String inputHintText = 'Example: Read for 15 minutes';
const IconData itemIcon = Icons.check_circle_outline_rounded;
const Color themeColor = Color(0xFF6750A4);
const List<String> itemCategories = <String>[
  'Wellness', 'Learning', 'Personal',
];
```

The current default concept is **HabitHero**. Change these values if your team was assigned another idea. Keep at least one category in `itemCategories`.

## 3. Run and check the app

1. Start an Android emulator or connect your phone with USB debugging enabled.
2. Run `flutter run`.
3. Enter a display name on the welcome screen.
4. Add at least three sample habits, using different categories.
5. Try editing one item and deleting another.
6. Tap the category chips to filter the list.
7. Tap **Add habit**, leave the title blank, and try saving. A warning SnackBar should appear and the blank item should not be saved.
8. Open the editor while the keyboard is visible and confirm the form scrolls instead of showing yellow/black overflow stripes.
9. Close and reopen the app. Your name and saved items should still be there.

## 4. Build a release APK (optional)

```bash
flutter build apk --release
```

The APK will normally be created at `build/app/outputs/flutter-apk/app-release.apk`.

## 5. GitHub commit and required beta tag

Create a repository on GitHub, then run these commands in the project folder (replace the URL with your own repository URL):

```bash
git init
git add .
git commit -m "Complete Sprint 3 beta app"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main

git tag v0.3.0-beta
git push origin v0.3.0-beta
```

If you already have a Git repository and remote, do not run `git init` or `git remote add origin` again. Commit and push your final changes, then create and push the tag.

## 6. What to submit

The assignment asks for two items:

1. **Screenshot:** A real screenshot from your emulator or phone showing the app title, category chips, and formatted dates. Add a few sample items first so those details are visible.
2. **GitHub URL:** The direct link to your repository, where the `v0.3.0-beta` tag is visible under the repository's Tags/Releases area.

Do not submit a mockup as the app screenshot. Capture the running app on your own device/emulator.

## Notes

- This is a local demo sign-in gate, not a production authentication system.
- Data is stored on the current device; there is no cloud sync or multi-user backend.
- The app has been authored to match the supplied milestone requirements, but it has not been run on an emulator in this environment. Run it on your Flutter setup and fix any environment-specific issues before submitting.
