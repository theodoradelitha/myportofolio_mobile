# MyPortfolio Mobile

[![CI](https://github.com/theodoradelitha/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/theodoradelitha/myportofolio_mobile/actions/workflows/main.yaml)

**Name:** Delitha Theodora  
**NPM:** 2506553585  
**Class:** PBP KKI  

MyPortfolio Mobile is the Flutter client for my personal portfolio website (built with Django in Assignments 1–6). It reads my projects and experience from the website's Django REST Framework API (`/api/v1/`), and after logging in with a DRF token I can add projects and add or delete experiences from my phone.

- **Backend repository:** [theodoradelitha/myportofolio](https://github.com/theodoradelitha/myportofolio) (the API used by this app is on the `feat/tutorial-ten` branch)
- **Deployed website:** `https://delitha-theodora-myportofolio.pws.cs.ui.ac.id`. This deployment is older than Tutorial 10, so it does not serve the token or experience API yet. Run the backend locally to test the app (see [Backend](#backend)).

---

## Features

- **Profile info cards:** three `InfoCard`s showing my NPM, full name and class.
- **Welcome header:** styled like the hero section of my website, with a serif greeting, my roles (Front-End Developer, UI/UX Design, UX Researcher) as outlined chips, and two tilted stars on the sides.
- **Action menu:** six `ItemCard`s, each with its own icon and background color from my website's palette. Every tap shows a `SnackBar`: *"You pressed the [Button Name] button!"*
  - **View Projects / View Experience:** public lists loaded from `GET /api/v1/projects/` and `GET /api/v1/experiences/` with `FutureBuilder`, pull-to-refresh, and loading, error (with Retry) and empty states. Tapping an item opens a detail page with every field.
  - **Add Project / Add Experience:** validated forms that send `POST` requests with `Authorization: Token <key>`. Opening them asks for login first.
  - **Delete experience:** a logged-in owner can delete an experience from its detail page after confirming. The list reloads afterwards.
  - **About Me:** a bottom sheet with my roles and a link to my experience.
  - **Logout:** a confirmation dialog, then the token is revoked on the server (`POST /api/v1/auth/logout/`) and forgotten locally.
- **Token login:** `LoginPage` exchanges a Django username and password for a DRF token. The token lives in `AuthState` (a `ChangeNotifier`), so the drawer switches between Login and Logout by itself. When the server answers `401` (for example after the token was deleted in Django Admin), the app clears the session, asks to log in again and retries the request once.
- **Drawer navigation:** a `LeftDrawer` on every main screen with Home, View Projects, Add Project, View Experience, Add Experience and Login/Logout. Home goes back to the existing home screen and other screens open on top of it, so the same screen is never stacked twice.
- **Design matching my portfolio website:** the same maroon and cream palette (`AppColors`), fonts (Butler, TT Chocolates, Genty), outlined chips and the star decoration, all set up once in `AppTheme`.
- **Responsive layout:** the pages scroll, the content is width-capped on web/desktop, the action grid uses 2 or 3 columns, and the layout is tested at 320×640 without overflow, including the experience form with the keyboard open.
- **Tests:** 101 unit and widget tests. The API is replaced by a `MockClient` fake backend that follows the real permission rules (public reads, 401 without a valid token, 403 for non-owners, 404 for missing items).
- **CI/CD:** GitHub Actions runs code generation, formatting, analysis and tests on every pull request and push to `main`, then builds a release APK and uploads it as the `app-release-apk` artifact.

## Tech Stack

- Flutter 3.47 (stable), Dart 3.13
- Material 3 with a custom theme in `lib/theme/` (`AppColors` + `AppTheme`) built from my website's palette
- Custom fonts (Butler, TT Chocolates, Genty) bundled as assets and declared in `pubspec.yaml`. The files were converted from the woff2 fonts used on my website.
- `material_ui` for the Material widgets (the package the Material library moves to in Flutter 3.50)
- `http` for API calls, `provider` (`MultiProvider`, `ChangeNotifierProvider`) to share `ApiClient` and `AuthState`, and `json_annotation` + `json_serializable` + `build_runner` to generate the JSON code of the models
- GitHub Actions with [very_good_workflows](https://github.com/VeryGoodOpenSource/very_good_workflows) for CI

## Setup & Running

### Prerequisites

- Flutter SDK (stable, 3.47 or newer) with Dart 3.13. Check your environment with `flutter doctor`.
- For Android: Android Studio with an emulator, or a phone with USB debugging. For the web: Chrome.
- Python 3 for the Django backend.

### Backend

The app needs my Django portfolio running with the Tutorial 10 / Assignment 9 API (token login and the experience endpoints):

```bash
git clone https://github.com/theodoradelitha/myportofolio.git
cd myportofolio
git switch feat/tutorial-ten
python -m venv env
source env/bin/activate            # Windows: env\Scripts\activate
pip install -r requirements.txt
python manage.py migrate           # also creates the authtoken_token table
python manage.py createsuperuser   # only the superuser (portfolio owner) can add or delete
python manage.py runserver
```

Reading projects and experiences needs no account. Adding a project or adding/deleting an experience needs the superuser's username and password in the app's login screen. Other accounts can log in, but the API answers `403` for writes.

> **Deployment note:** the PWS deployment at `https://delitha-theodora-myportofolio.pws.cs.ui.ac.id` has not been updated with this API yet, so run the backend locally as shown. Once the branch above is deployed there, the app can use it with `--dart-define=API_BASE_URL=https://delitha-theodora-myportofolio.pws.cs.ui.ac.id`.

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| POST | `/api/v1/auth/token/` | Public | Exchange username + password for a token |
| POST | `/api/v1/auth/logout/` | `Token <key>` | Revoke the token (`204 No Content`) |
| GET | `/api/v1/projects/` | Public | List projects |
| POST | `/api/v1/projects/` | `Token <key>` (superuser) | Create a project |
| GET | `/api/v1/experiences/` | Public | List experiences, newest first |
| POST | `/api/v1/experiences/` | `Token <key>` (superuser) | Create an experience |
| DELETE | `/api/v1/experiences/<uuid>/` | `Token <key>` (superuser) | Delete an experience |

### App

1. Clone the repository and install the dependencies:
   ```bash
   git clone https://github.com/theodoradelitha/myportofolio_mobile.git
   cd myportofolio_mobile
   flutter pub get
   ```
2. Generate the JSON code for the models. The `*.g.dart` files are not committed, so this is needed after every fresh clone and every change to a file in `lib/models/`:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Run the app. The backend address comes from `API_BASE_URL` (see `lib/config.dart`) and defaults to `http://10.0.2.2:8000`, which is the host computer as seen from the Android emulator:
   ```bash
   # Android emulator, Django on the same computer (default address)
   flutter run

   # Chrome
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

   # A real phone on the same Wi-Fi (start Django with: python manage.py runserver 0.0.0.0:8000
   # and add the computer's IP to ALLOWED_HOSTS), or the deployed backend
   flutter run --dart-define=API_BASE_URL=http://<computer-ip>:8000
   flutter run --dart-define=API_BASE_URL=https://delitha-theodora-myportofolio.pws.cs.ui.ac.id
   ```
   `API_BASE_URL` has no trailing slash. Android allows plain HTTP (`android:usesCleartextTraffic="true"`) for local development only.
4. Check and test the code (the same checks CI runs):
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
5. Build a release APK:
   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=https://delitha-theodora-myportofolio.pws.cs.ui.ac.id
   ```
   Without `--dart-define`, the APK uses `http://10.0.2.2:8000`, which only works inside the Android emulator. The APK built by CI (the `app-release-apk` artifact on the Actions run page) uses that default.

### Testing the end-to-end flow

1. Open View Experience while logged out: the experiences from Django are listed.
2. Tap Add Experience: the login screen opens first. Log in as the superuser and save a new experience. It appears on the Django experience page and in View Experience.
3. Open an experience and delete it (trash icon, then Delete). It disappears from the list and from Django.
4. To check `401` handling: log in, delete your token in Django Admin (*Auth Token → Tokens*), then save the form. The app clears the session, shows *"Your session has expired"* and asks you to log in again.
5. Log out from the drawer or the Logout card.

## Project Structure

```
lib/
├── main.dart                       # MyApp: MultiProvider (ApiClient, AuthState) + MaterialApp
├── config.dart                     # apiBaseUrl from --dart-define=API_BASE_URL
├── models/
│   ├── item_homepage.dart          # Action card data: name, icon, color, optional action
│   ├── project.dart                # @JsonSerializable Project (ProjectSerializer)
│   └── experience.dart             # @JsonSerializable Experience (ExperienceSerializer)
├── data/
│   └── portfolio_data.dart         # Static roles shown in the header and About Me
├── services/
│   ├── api_client.dart             # ApiClient + ApiException: every HTTP call
│   └── auth_state.dart             # AuthState (ChangeNotifier): token, login, logout
├── screens/
│   ├── menu.dart                   # MyHomePage and its action grid
│   ├── login_page.dart             # Token login form
│   ├── project_list_page.dart      # Projects: FutureBuilder + RefreshIndicator
│   ├── project_detail_page.dart    # One project
│   ├── project_form_page.dart      # Add Project (authenticated POST)
│   ├── experience_list_page.dart   # Experience: FutureBuilder + RefreshIndicator
│   ├── experience_detail_page.dart # One experience, with authenticated DELETE
│   └── experience_form_page.dart   # Add Experience (authenticated POST)
├── theme/
│   ├── app_colors.dart             # Color palette from my website's CSS variables
│   └── app_theme.dart              # ThemeData: colors, fonts and component styles
├── utils/
│   └── validators.dart             # Validation rules shared by the forms
└── widgets/
    ├── auth_guard.dart             # ensureLoggedIn + runAuthenticated (login, 401, 403)
    ├── load_states.dart            # Error-with-Retry and pull-to-refresh empty views
    ├── network_image_banner.dart   # 16:9 network image with loading/broken states
    ├── experience_card.dart        # Card for one experience
    ├── project_card.dart           # Card for one project
    ├── info_card.dart              # InfoCard
    ├── item_card.dart              # ItemCard (InkWell + SnackBar)
    ├── left_drawer.dart            # Drawer menu, Login/Logout follow AuthState
    ├── profile_header.dart         # Welcome header with role chips and stars
    ├── about_sheet.dart            # About Me bottom sheet
    ├── summary_dialog.dart         # AlertDialog that summarises a saved form
    └── portfolio_star.dart         # Star decoration from my website (CustomPainter)
test/
├── helpers/fake_backend.dart       # MockClient stand-in for the Django API
├── models/                         # JSON tests for Project and Experience
├── services/                       # ApiClient and AuthState tests
└── widget_test.dart                # Screens, navigation, login, 401/403, delete
.github/workflows/main.yaml         # CI (very_good_workflows) + release APK
```

---

## Weekly Progress

- **Tutorial 08:** Installed Flutter, created the `myportofolio_mobile` project, split `MyHomePage` into `menu.dart`, changed it to a `StatelessWidget`, and built the `InfoCard` and `ItemCard` widgets from the tutorial.
- **Assignment 7:** Replaced the sample data with my own identity, gave every action card its own color through the `ItemHomepage` model, made the layout responsive, and added working View Projects, Add Project (with validation), About Me and Logout-confirmation flows. Moved reusable widgets and models into their own folders, switched the UI text to English, and replaced the default counter test with widget tests. Restyled the app to match my portfolio website: its color palette, fonts (Butler, TT Chocolates, Genty), chip and card styles, and the star decoration, all centralized in `AppTheme`. The work was done on the `feat/assignment-seven` branch with Conventional Commits.
- **Tutorial 09:** Added a `LeftDrawer` for navigating between Home, View Projects and Add Project, extended the Add Project form with a category `DropdownButtonFormField` and an optional, validated project link, showed the submitted data in an `AlertDialog` that resets the form, moved `menu.dart` into `screens/`, and switched the Material imports to `material_ui`. The work was done on the `feat/tutorial-nine` branch.
  - **Navigation choices:** `Navigator.push()` opens View Projects and Add Project from the home cards and the list's button, so Back returns to the previous screen. `Navigator.pop()` closes the drawer and the dialog. The drawer does not use `pushReplacement(MyHomePage())` like the tutorial example, because opening Home that way from another screen leaves two home screens in the stack. Instead, Home uses `popUntil` to go back to the existing home screen, and the other entries use `pushAndRemoveUntil`, so the stack is always home plus one screen.
- **Assignment 8:** Added an Add Experience form (`ExperienceFormPage`) based on the Experience model of my Django portfolio, with a category dropdown, a `showDatePicker` end date, and validation for empty, whitespace-only, too long and malformed input. It opens from a new action card (`Navigator.push`) and a new drawer entry, shows a summary `AlertDialog` after a valid save, and adds the experience to About Me. Moved the link check and the summary dialog into shared code (`Validators`, `showSummaryDialog`) so both forms use the same logic, made the action grid use 2, 3 or 5 columns, and added widget tests for the new navigation, validation, dialog and keyboard layout (30 tests in total). The work was done on the `feat/assignment-eight` branch.
- **Tutorial 10:** Connected the Projects section to the Django REST API. Added `http`, `provider` and `json_serializable`, a `@JsonSerializable` `Project` model, `ApiClient` with a typed `ApiException`, token login through `AuthState`, `LoginPage` and `ensureLoggedIn`, an authenticated Add Project form, and a GitHub Actions workflow (very_good_workflows + release APK). On the backend, enabled `TokenAuthentication`, `django-cors-headers` and token login/logout endpoints.
- **Assignment 9:** Integrated the Experience section with Django. Added an Experience DRF API to the backend (`ExperienceSerializer`, owner-only writes, list/detail endpoints and API tests), rewrote the `Experience` model with `@JsonSerializable`, added `getExperiences`, `createExperience` and `deleteExperience` to `ApiClient`, built the experience list and detail pages, refactored the Assignment 8 form to send an authenticated `POST`, and added authenticated `DELETE` from the detail page. Moved the 401/403 handling into one `runAuthenticated` helper used by both forms and the delete action, replaced the in-memory experience store with the API, and added model, `MockClient` and widget tests (101 tests in total).

---

### Assignment 7

**1. Widget tree and parent-child relationships**

Everything in Flutter is a widget, and widgets are nested inside each other, so the whole UI ends up as a tree. Every widget except the root has one parent. The parent tells its child how much space it's allowed to use (the constraints), the child picks its own size within that, and then the parent decides where to place it. A widget can also read things that an ancestor provides higher up in the tree, like the theme.

This is the main tree of my home page (I left out the `SizedBox` spacers):

```
MyApp
└── MaterialApp (theme: AppTheme.light)
    └── MyHomePage
        └── Scaffold
            ├── AppBar
            └── SingleChildScrollView
                └── Center
                    └── ConstrainedBox (maxWidth: 720)
                        └── Column
                            ├── IntrinsicHeight → Row → 3× Expanded → InfoCard
                            ├── ProfileHeader
                            ├── Text ("Quick Actions")
                            └── _ActionGrid → LayoutBuilder → GridView.count → 4× ItemCard
```

A few places where the parent-child relationship actually mattered in my code:
- `ConstrainedBox` caps its child at 720 px, so on a wide browser window the content doesn't stretch across the whole screen.
- Each `Expanded` forces its `InfoCard` to take exactly one third of the `Row`. `IntrinsicHeight` makes all three cards as tall as the tallest one. That matters because my name wraps onto two lines and the NPM doesn't.
- The `GridView` sits inside a `SingleChildScrollView`, which gives it unlimited height. A scrollable grid can't size itself with unlimited height, so I set `shrinkWrap: true` (only as tall as its items) and `NeverScrollableScrollPhysics` (the page scrolls, not the grid).
- `ItemCard` calls `Theme.of(context)` to get its text style. It can do that because `MaterialApp`, an ancestor, provides the theme.

**2. Widgets used in this project**

*App structure*
- `MaterialApp`: the root of the app. It sets the theme and handles navigation.
- `Scaffold`: the basic page layout (app bar + body) on every page.
- `AppBar`: the maroon top bar with the page title (MyPortfolio, My Projects, Add Project).
- `SafeArea`: keeps the About Me sheet away from the notch and the home indicator.

*Layout*
- `Column` / `Row`: stack widgets vertically / horizontally.
- `Expanded`: makes the three InfoCards share the row width equally.
- `IntrinsicHeight`: keeps the InfoCards the same height. I also use it in the info note on the projects page so the accent bar is as tall as the text.
- `Center`, `Padding`, `SizedBox`: alignment, inner spacing, and fixed gaps.
- `ConstrainedBox`: limits the content to 720 px wide.
- `SingleChildScrollView`: lets the home page scroll on small screens.
- `LayoutBuilder`: reads the available width so the action grid can switch between 2 and 4 columns.
- `GridView.count`: the grid of action cards.
- `ListView`: the scrollable content on the project list, the form, and the About Me sheet.
- `Wrap`: lays out the role chips and tech-stack chips and moves them to the next line when there's no room.
- `Stack` + `Positioned`: place the two stars at the corners of the welcome section, behind the text.
- `Container`: the info note on the projects page (cream box, border, and the burgundy accent bar).
- `FittedBox`: shrinks the NPM slightly on very narrow screens instead of breaking the number in half.

*Content and styling*
- `Text`, `Icon`: text and icons.
- `Card`: the cream surface of the InfoCards and project cards.
- `Chip`: my roles on the home page and the tech stack of each project.
- `ListTile`: each experience entry in the About Me sheet.
- `Divider`: the line under my roles in the About Me sheet.
- `CustomPaint`, `Transform`: used inside `PortfolioStar` to draw the star from my website and to rotate or mirror it.

*Interaction*
- `Material` + `InkWell`: give each action card its own background color and rounded shape, and show the ripple when it's tapped.
- `SnackBar` (shown with `ScaffoldMessenger`): the "You pressed the ... button!" message and the other short notices.
- `AlertDialog` (opened with `showDialog`) with a `TextButton` (Cancel) and a `FilledButton` (Logout): the logout confirmation.
- `showModalBottomSheet`: opens the About Me sheet.
- `Navigator` + `MaterialPageRoute`: open the project list and the Add Project form.
- `FloatingActionButton.extended`: the "Add Project" shortcut on the project list.

*Forms and state*
- `Form` + `TextFormField`: the Add Project inputs and their validators.
- `FilledButton.icon`: the Save Project button.
- `ValueListenableBuilder`: rebuilds the project list whenever `ProjectStore.projects` changes.

*My own widgets*
- `MyApp`, `MyHomePage`, `InfoCard`, `ItemCard`, `ProfileHeader`, `PortfolioStar`, `ProjectCard`, `AboutSheet`, `ProjectListPage` and `ProjectFormPage`.
- The private helpers `_ActionGrid` (in `menu.dart`) and `_DataSourceNote` (in `project_list_page.dart`).

**3. Purpose of `MaterialApp`**

`MaterialApp` is the root of my app (`MyApp` returns it), and it sets up everything the Material widgets underneath it depend on:
- **Theme:** I pass `theme: AppTheme.light`, which holds my website's colors and fonts and the styles for the AppBar, cards, buttons, inputs, chips and SnackBars. Every widget below can read it with `Theme.of(context)`. That's why my widgets don't have colors hardcoded everywhere.
- **Navigation:** it creates the `Navigator`, so I can push the project list and the form as new pages and get a back button for free.
- **SnackBars:** it creates a `ScaffoldMessenger` above the `Navigator`. Because of that, when I tap "View Projects", the "You pressed..." SnackBar stays visible even though a new page opens right after it.
- **Other basics:** text direction and localizations, which widgets like `TextFormField` and `AlertDialog` need.

If I removed it, widgets like `Scaffold`, `AppBar` and `TextFormField` would complain about missing ancestors. That's why it's normally the root widget: it sets all of this up once for the whole app.

**4. `StatelessWidget` vs `StatefulWidget`**

A `StatelessWidget` doesn't keep any data that changes. What it shows depends only on what's passed into its constructor plus what it reads from above (like the theme). A `StatefulWidget` comes with a separate `State` object that survives rebuilds, so it can hold data that changes, call `setState()` to redraw, and use lifecycle methods like `initState()` and `dispose()`.

Most of my app is stateless:
- `MyHomePage`, `InfoCard` and `ItemCard` only display data that doesn't change while the page is open.
- In `MyHomePage`, the NPM, name, class and the list of `ItemHomepage` items are all `static const`, so the page itself can be created with `const MyHomePage()`.

`ProjectFormPage` is my only `StatefulWidget`. Its `State` owns three `TextEditingController`s and a `GlobalKey<FormState>`. These have to stay the same object across rebuilds, otherwise the text I typed would be lost. The controllers also have to be cleaned up, which I do in `dispose()`. I don't actually call `setState()` in the form: the validation messages are handled by the `Form` itself when I call `_formKey.currentState!.validate()`.

The project list works differently. The projects live in `ProjectStore.projects`, a `ValueNotifier<List<Project>>`. `ProjectListPage` stays stateless and uses a `ValueListenableBuilder` to listen to it. When I save a project, `ProjectStore.add()` assigns a *new* list to `projects.value`. Assigning a new list is what notifies the listeners, so the list page rebuilds and shows the new project. Adding to the old list in place wouldn't trigger it.

**5. `BuildContext`**

`BuildContext` is basically a widget's position in the widget tree, and Flutter passes it into every `build` method. Methods like `Theme.of(context)`, `Navigator.of(context)` and `ScaffoldMessenger.of(context)` use that position to look upward and find the nearest ancestor of that type. So which context you use matters, not just that you have one.

How I use it in my app:
- **Theme:** `InfoCard`, `ItemCard`, `ProfileHeader`, `ProjectCard`, `AboutSheet` and `PortfolioStar` all call `Theme.of(context)` for their colors and text styles.
- **SnackBar and actions:** in `ItemCard`, `onTap` first calls `ScaffoldMessenger.of(context)` to show the SnackBar. Then it passes the same `context` into the card's action (`item.onTap?.call(context)`). That's how the static methods in `MyHomePage`, like `_openProjectList`, can call `Navigator.of(context).push(...)` even though they aren't inside a `build` method.
- **Inside a `State`:** in `ProjectFormPage`, the `State` has its own `context`. I use it to show the "added" SnackBar and to `pop()` back after saving.
- **Two contexts in the logout dialog:** `showDialog` gives the builder its own `dialogContext`, and I use that one to close the dialog with `Navigator.of(dialogContext).pop(true)`.
- **`context.mounted`:** `_confirmLogout` is `async` and waits for the dialog with `await showDialog(...)`. While it's waiting, the page could be removed from the tree. So after the `await`, I check `if (confirmed != true || !context.mounted) return;` before using `context` again to show the SnackBar.

**6. Hot reload vs hot restart**

**Hot reload** (`r` in the terminal) injects my changed code into the running app and rebuilds the widgets, but keeps the current state. If I'm on the Add Project form with some text typed in and I change a padding or a color, the change shows up right away and I'm still on the same page with my text still there.

**Hot restart** (`R`) loads the new code too, but throws away all the state and runs the app again from `main()`. I end up back on the home page, and anything kept only in memory is gone. For example, projects I added through the form disappear, because `ProjectStore` only stores them in memory.

Hot reload isn't enough when the change is in code that only runs once:
- **`main()`:** hot reload doesn't run it again.
- **Static fields that are already created:** `ProjectStore.projects` is a static `ValueNotifier` that gets its starting list from `PortfolioData.projects` the first time it's used (for example, when I open View Projects). After that, hot reload won't recreate it. So if I edit the project data in `PortfolioData`, the list keeps showing the old projects until I do a hot restart.

A **full restart** (stopping the app and running `flutter run` again) is needed when the change isn't Dart code at all and has to be built into the app:
- native Android or iOS files, like `AndroidManifest.xml` or Gradle settings;
- changes to `pubspec.yaml`, like adding a package. My fonts are also declared there, so after adding new font files the safest option is to rebuild the app.

---

### AI Disclosure & Reflection (Assignment 7)

**1. Tools Used:** Claude (Claude Code, running in VS Code)

**2. Prompting Strategy:**

For this assignment, I mainly used AI as a learning assistant while implementing the Flutter application myself. Since I was still unfamiliar with some Flutter concepts, I asked questions whenever I encountered something I did not understand. Instead of immediately asking AI to write the code for me, I focused on understanding the concepts, asking for explanations using examples from my own project, and getting guidance on how to implement certain features. I also used it to debug errors, review my code, and understand why certain approaches worked better than others.

**3. Specific Assisted Parts:**

- **Understanding Flutter Concepts:** I asked AI to explain concepts such as the widget tree, `StatelessWidget` vs `StatefulWidget`, `BuildContext`, and how Flutter handles rebuilding widgets. I also asked for examples based on my own implementation so I could understand how these concepts were applied.

- **Widget Composition & Layout:** I consulted AI when deciding how to structure my widgets, reuse components, and organize my Flutter files. I also asked about different layout widgets and how to make the application responsive.

- **State Management:** I asked AI to explain how `ValueNotifier` and `ValueListenableBuilder` work together, particularly how changes to the project list can be reflected in the UI without using `setState()`.

- **Navigation & User Interactions:** I used AI to clarify how navigation works with `Navigator` and `MaterialPageRoute`, as well as how to implement interactions such as SnackBars, dialogs, and form validation.

- **Debugging & Testing:** When I encountered errors or unexpected behavior, I shared the relevant code or error messages and asked AI to help identify the cause. This included debugging widget tests and understanding issues related to `pumpWidget()` and `ListView` lazy loading.

- **UI Styling:** I consulted AI on how to translate the visual design of my existing Django portfolio into Flutter, particularly its color palette, typography, spacing, and overall design consistency.

**4. Critical Analysis of AI Limitations & Manual Fixes:**

- **Understanding Before Implementation:** Sometimes AI provided solutions without fully explaining the reasoning behind them. I had to ask follow-up questions to understand what the code actually did instead of simply copying the suggested solution.

- **Context and Requirements:** Some initial suggestions did not fully match my requirements. For example, I had to clarify that the application and README should use English rather than Indonesian.

- **Debugging:** AI suggestions were not always immediately correct. My widget tests initially failed due to issues involving repeated `pumpWidget()` calls and the lazy building behavior of `ListView`. I had to investigate the errors and understand the suggested fixes before applying them.

- **Git Workflow:** Claude initially suggested merging the feature branch into `main`, which I did not want to do. I clarified that I wanted to keep the branch separate and handle the merge myself.

- **Independent Implementation:** Although AI helped me understand concepts and troubleshoot problems, I still needed to write the code, adapt the suggestions to my project, and make implementation decisions myself. I found that asking questions and understanding the reasoning behind a solution was more useful than simply accepting code without knowing how it worked.

**5. Prompting History/Log:**

- `i dont really understand how the widget tree works. can you explain it using my own app?`

- `what's the difference between statelesswidget and statefulwidget? how do i know which one i should use?`

- `can you explain what buildcontext actually does? im still confused about how it works`

- `how does valuenotifier work with valuelistenablebuilder? can you walk me through the process?`

- `im trying to make this layout responsive. what widgets should i use and why?`

- `can you give me a hint on how to implement this instead of writing the whole code for me?`

- `im getting this error. can you explain why it happens and help me figure out how to fix it?`

- `why isnt my widget test finding the project? can you explain how listview builds its children?`

- `can you review my code and tell me if there are any problems or things i should improve?`

- `can you quiz me about my code so i can understand how it works better?`

---

### Assignment 8

**1. `Navigator.push()`, `Navigator.pushReplacement()` and `Navigator.pop()`**

In Flutter, the `Navigator` manages pages using a stack. The page at the top of the stack is the one currently displayed.

- **`Navigator.push()`:** Adds a new page on top of the current page. The previous page stays underneath, so pressing Back returns to it.
- **`Navigator.pushReplacement()`:** Replaces the current page with a new one. The previous page is removed, so pressing Back skips it.
- **`Navigator.pop()`:** Removes the current page and returns to the page underneath. It can also return a value to the previous page.

In my application, the **Add Experience** action card uses `Navigator.push()`. In `menu.dart`, `_openExperienceForm` calls `Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ExperienceFormPage()))`. This means the navigation stack becomes `[home, experience form]`. When the user presses Back, the experience form is removed and the original home page appears again.

I also use `Navigator.pop()` in a few places:
- Closing the navigation drawer.
- Closing dialogs after the user finishes interacting with them.
- Returning to the previous page when necessary.

For example, my logout confirmation dialog returns `true` or `false` depending on the user's choice. I use `Navigator.pop(true)` when the user confirms and retrieve that value through `await showDialog(...)`.

One interesting part of my implementation is how I handle the **Home** option in the drawer. Instead of using `pushReplacement(MyHomePage())` like the tutorial example, I use `popUntil((route) => route.isFirst)`.

This is because I don't want to create another instance of the home page every time the user navigates back to it. If I used `pushReplacement()` from the experience form, the stack could become `[home, home]`, which means pressing Back would show another home page.

My drawer navigation handles this differently:
1. It first closes the drawer using `navigator.pop()`.
2. If the user selects Home, it uses `navigator.popUntil((route) => route.isFirst)` to return to the original home page.
3. If the user selects another destination, it uses `pushAndRemoveUntil(page, (route) => route.isFirst)` to remove any existing page above Home and open the selected page.

This keeps the navigation stack consistent, with Home as the first page and only one other page above it.

**2. How `Scaffold`, `AppBar` and `Drawer` keep the pages consistent**

In my application, all four main screens (`MyHomePage`, `ProjectListPage`, `ProjectFormPage` and `ExperienceFormPage`) use a `Scaffold`.

A `Scaffold` provides the basic visual structure of a Material Design page. It has several properties that I use consistently:

- **`appBar`:** Displays the top navigation bar and the title of the current page.
- **`drawer`:** Provides the navigation menu on the left side of the screen.
- **`body`:** Contains the main content of each page.

For example, the home page has the title *MyPortfolio*, while the experience form has *Add Experience*. Even though their contents are different, they share the same overall page structure.

I created a reusable `LeftDrawer` widget instead of implementing the drawer separately on every page. Each page passes a different `current` value to indicate which menu item should be highlighted.

This makes it easier to maintain the navigation because I only need to update the drawer in one place if I want to add or modify an entry.

The appearance is also consistent because I use a centralized theme through `AppTheme.light`, which is provided by `MaterialApp`.

For example:
- `AppColors.maroonMain` is used as the background color of the AppBar, the drawer header and the filled buttons.
- `AppColors.cream` is used for text field backgrounds and dialog backgrounds.
- The typography and other component styles are also defined in `AppTheme`.

This means individual pages don't need to repeatedly define their own colors and styles. They can use the same theme, making the application easier to maintain and visually consistent with my original Django portfolio website.

**3. Why the form uses this layout**

The Add Experience form uses a `Form` inside a `SingleChildScrollView`, with a `Column` to arrange its fields vertically.

Its general widget structure looks like this:

```text
Scaffold
└── Form
    └── SingleChildScrollView
        └── Center
            └── ConstrainedBox (maxWidth: 720)
                └── Column
                    ├── Note text
                    ├── TextFormField (Role / Position)
                    ├── DropdownButtonFormField (Category)
                    ├── TextFormField (Description)
                    ├── TextFormField (Thumbnail URL)
                    ├── TextFormField (End date)
                    └── FilledButton (Save Experience)
```

I chose this layout because the form has a relatively small number of fields, so using a `Column` is sufficient.

There are several reasons why I combined these widgets:

- **`Column`:** Arranges all the form fields vertically. Since it builds all its children, the form fields are available when I call `validate()` or `reset()`. This is useful because I don't want to depend on whether a field has been built yet.
- **`SingleChildScrollView`:** Allows the form to scroll when its content is taller than the available screen space. Without it, smaller screens could show a RenderFlex overflow error, and users might not be able to reach the Save button.
- **`Center` and `ConstrainedBox`:** Keep the form centered and prevent it from becoming too wide on desktop or web. I use a maximum width of 720 pixels, similar to my home page.
- **`SizedBox`:** Adds consistent spacing between the fields and the Save button.
- **`Padding`:** Keeps the form content away from the edges of the screen.
- **`crossAxisAlignment: CrossAxisAlignment.stretch`:** Makes the form fields and button fill the available width inside the constrained area.

Another important consideration is the keyboard.

When a user types on a phone, the keyboard takes up part of the screen. Flutter's `Scaffold` normally resizes its body when the keyboard appears because `resizeToAvoidBottomInset` is enabled by default.

The `SingleChildScrollView` allows the user to scroll through the remaining visible space, so the fields and Save button can still be accessed without overflowing.

I also use `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`, which dismisses the keyboard when the user starts dragging the form.

I tested this behavior at a screen size of 320 × 640 pixels with a simulated 300-pixel keyboard. This leaves very little room for the form, but the user can still scroll to the Save button.

One other detail is `isExpanded: true` in my category dropdown. This makes the dropdown use the available width instead of sizing itself based on its longest item. It helps prevent horizontal overflow on smaller screens.

**4. `GlobalKey<FormState>`, `validator` and `validate()`**

In my Add Experience form, I use a `GlobalKey<FormState>` to access and control the form from outside its widget tree.

I create `_formKey` inside the `State` class and pass it to the `Form` widget:

```dart
final _formKey = GlobalKey<FormState>();
```

This allows me to access the form's state through `_formKey.currentState`.

I mainly use it for two operations:

- **`validate()`:** Checks whether all the form fields contain valid input.
- **`reset()`:** Resets the form fields after a successful submission.

Each `TextFormField` has a `validator` function. A validator receives the current field value and returns an error message if the input is invalid, or `null` if the input is valid.

For example, my Role / Position field is required and cannot exceed 255 characters, following the `max_length=255` rule in my Django Experience model.

My other validation rules include:

- **Role / Position:** Cannot be empty or contain only whitespace, and must not exceed 255 characters.
- **Description:** Required.
- **Category:** Must be one of the six available categories from my Django model.
- **Thumbnail URL:** Optional, but if provided, it must be a valid URL starting with `http://` or `https://` and contain a host.
- **End date:** Selected through a date picker. Leaving it empty means the experience is ongoing.

I also moved reusable validation logic into `lib/utils/validators.dart`, so the Add Project and Add Experience forms can share the same validation rules instead of duplicating them.

When the user presses Save, `_submit()` calls:

```dart
_formKey.currentState!.validate()
```

This runs the validators for all the fields. If at least one field is invalid, Flutter displays the corresponding error messages and the submission stops.

If every field is valid, the application creates an `Experience` object, adds it to `ExperienceStore`, and displays a summary dialog containing the submitted information. After the user confirms the dialog, the form is reset.

There are two examples that helped me understand why validation is important:

**Example 1: Whitespace-only input**

If a user enters `"   "` as their role, the field technically contains text. However, it shouldn't count as a valid role.

That's why my validator trims the input using `.trim()` before checking whether it is empty. After removing the whitespace, nothing remains, so the validator returns an error message.

**Example 2: Invalid URL format**

A user might enter `www.example.com/thumb.png` as their thumbnail URL.

Even though this looks like a website address, it doesn't include an HTTP or HTTPS scheme. Also, setting `keyboardType: TextInputType.url` doesn't actually validate the input. It only changes the keyboard layout on supported devices to make entering URLs easier.

I therefore use URL validation to check the scheme and host instead of relying on the keyboard type.

The end date is slightly different because I use a read-only field that opens `showDatePicker()`. The user cannot directly type an arbitrary date. I also restrict the selectable dates to the period between 2000 and today, since an end date should represent an experience that has already finished.

Overall, I learned that input widgets make it easier for users to enter information, while validators are responsible for checking whether that information follows the rules of the application.

---

### AI Disclosure & Reflection (Assignment 8)

**1. Tools Used:** Claude (Claude Code, running in VS Code)

**2. Prompting Strategy:**

For this assignment, I mainly used Claude as a learning assistant while working on my Flutter application. Whenever I encountered something I didn't understand or wasn't sure how to implement, I asked questions to get a better understanding of the concepts and possible solutions.

I used it to discuss my implementation, understand how certain widgets and Flutter features work, and troubleshoot errors that I encountered along the way. I also asked it to explain things using examples from my own code instead of only giving general explanations, since that made it easier for me to understand how everything worked together.

I didn't always understand the first explanation, so I often asked follow-up questions until I understood the reasoning behind a particular implementation. I also used it to review parts of my code and suggest improvements when I felt that something could be simplified or handled better.

**3. Specific Assisted Parts:**

- **Flutter Navigation:** I asked Claude about the differences between `Navigator.push()`, `Navigator.pushReplacement()` and `Navigator.pop()`, especially how they affect the navigation stack in my application.

- **Widget Layout:** I consulted Claude when I was working on the Add Experience form and wanted to understand how `Form`, `Column` and `SingleChildScrollView` work together. I also asked about handling smaller screen sizes and the keyboard.

- **Form Validation:** I asked questions about `GlobalKey<FormState>`, validators and how `validate()` and `reset()` work. I also discussed how to handle inputs such as whitespace-only text and URLs.

- **Code Reusability:** I asked how I could avoid repeating the same validation logic in my Add Project and Add Experience forms, and how to organize shared code into separate files.

- **Debugging:** Whenever I encountered errors or unexpected behavior, I shared the relevant code or error messages and asked for help understanding what was causing them. This included layout overflow, dropdown behavior and widget test issues.

- **Code Review:** I occasionally asked Claude to check my implementation and point out things that could be improved, especially regarding widget structure, navigation and responsiveness.

**4. Critical Analysis of AI Limitations & Manual Fixes:**

- **Understanding Before Using Suggestions:** Sometimes Claude gave explanations or solutions that I didn't immediately understand. I had to ask additional questions and look at how the suggested solution related to my existing code before applying it.

- **Navigation:** I initially considered following the tutorial's approach of using `pushReplacement()` when navigating back to Home. However, after discussing how the navigation stack works, I realized that this could create duplicate home pages. I used `popUntil()` instead to return to the existing home page.

- **Layout and Responsiveness:** My initial grid layout caused some action card labels to overflow at certain screen widths. I had to check the layout at different sizes and adjust the breakpoints rather than assuming the suggested layout would work everywhere.

- **Form Validation:** I learned that some properties don't automatically validate user input. For example, `TextInputType.url` only changes the keyboard layout and doesn't check whether the entered URL is valid. I needed to understand this distinction and use separate validation logic.

- **Existing Project Structure:** Since this assignment continues from my previous tutorial, I had to make sure that new implementations followed the structure of my existing application. Some suggestions needed adjustments to match my Django Experience model and the way I had organized my Flutter project.

- **Testing:** I didn't rely only on whether the code looked correct. I used widget tests and checked the application through `flutter analyze` and `flutter build web` to make sure the implementation worked as expected.

- **Learning Independently:** I realized that getting a solution from AI doesn't necessarily mean I understand it. I found it more useful to ask why something works and how it affects the rest of my application, especially since I might need to explain my code during the evaluation.

**5. How I Verified the Result:**

After completing the implementation, I checked the application using several methods:

- `flutter analyze` reports no issues.
- `flutter test` passes all 30 widget tests:
  - 22 existing tests from Assignment 7 and Tutorial 09.
  - 1 additional SnackBar test for the new action card.
  - 7 new tests for the Add Experience feature.
- `flutter build web` completes successfully.
- I also checked the responsive layout, including the experience form with the keyboard open, to make sure the Save button remained accessible.

**6. Prompting History/Log (excerpts):**

- `im still confused about how navigator works. can you explain the difference between push, pushreplacement and pop using my app?`

- `wait so if i use pushreplacement to go home, does that mean im creating a new homepage?`

- `can you explain what actually happens to the navigation stack when i open the experience form from home?`

- `im adding the experience form now. can you help me understand how i should structure the fields based on my django model?`

- `why do we need both form and singlechildscrollview? cant we just use a column?`

- `what happens to the form when the keyboard opens on a phone? how does flutter handle the remaining space?`

- `im still a bit confused about globalkey. what does it actually let me access?`

- `so validate() basically checks all the validators inside the form? what happens if one of them returns an error?`

- `why is www.example.com not considered a valid url by my validator?`

- `how do i make the validation reusable for both forms without repeating the same code?`

- `my dropdown seems to overflow on a smaller screen. can you explain why this happens?`

- `can you help me check whether my widget structure is unnecessarily complicated?`

- `can you walk me through my experience form code? i want to make sure i actually understand what each part does before my evaluation.`

---

# Assignment 9

### 1. Why use `@JsonSerializable(fieldRename: FieldRename.snake)` and `@JsonKey(includeToJson: false)` instead of sending a raw `Map<String, dynamic>` from the widget? What bug does it prevent in my model?

Using a raw `Map<String, dynamic>` means that each widget has to manually provide the correct key names expected by the Django API. This can become error-prone, especially because Dart uses camelCase while the backend uses snake_case. A typo in a map key might not even cause a Dart error, since the map is still valid.

In my `Experience` model, I use `@JsonSerializable(fieldRename: FieldRename.snake)` so the generated serialization code automatically converts fields such as `endedAt` and `startedAt` into `ended_at` and `started_at`. This means the widgets can work with a typed `Experience` object instead of manually building request maps.

One bug this prevents is sending the wrong key when creating or updating an Experience. For example, if I manually sent `{'endedAt': '2026-11-01'}`, Django REST Framework would not recognize that key and could ignore it. The request might still return `201`, but `ended_at` would remain `null`. As a result, an Experience that should be finished could appear as "Ongoing" in the app and on the website.

Using generated serialization helps prevent this mismatch. I also have tests that check the generated JSON and the request body sent by the form.

I use `@JsonKey(includeToJson: false)` for `id` and `startedAt` because these values are generated by Django. The `id` is generated using `UUIDField(default=uuid4)`, while `startedAt` uses `auto_now_add=True`. The Flutter app still needs to read these fields from the API response, but it should not send its own values when creating an Experience. The backend also enforces this through `read_only_fields`, and its tests check that manually submitted values for these fields are ignored.

There are also a few backend-specific details handled by the model. For example, the `category` field sends the actual value stored by Django, such as `"part-time"` or `"resesarch"`, instead of the label displayed in the dropdown. The spelling `"resesarch"` is already used in the Django model's choices, so the Flutter app needs to match it. I also use a `JsonConverter` for dates so that a date selected in Jakarta is sent as UTC midnight. Without handling the timezone properly, the date could be stored as the previous day.

### 2. Why must the `Future` for `FutureBuilder` be created in `initState()` and not in `build()`, and why should `ApiClient` throw `ApiException` instead of returning `null` for non-2xx responses?

The main reason is that Flutter can call `build()` multiple times while a page is open. For example, this can happen when the keyboard opens, when `setState()` is called, or when another widget causes the page to rebuild.

If I call `getExperiences()` directly inside `build()`, every rebuild can create a new `Future` and send another GET request to the API. This can make the loading indicator appear repeatedly and cause unnecessary requests.

Instead, I create `_experiencesFuture` in `initState()`. This means the initial request is made when the page is created, rather than every time it rebuilds. When I actually want to refresh the data, I call `_reload()` to create a new Future. This is used by features such as pull-to-refresh, Retry, returning from the form, and deleting an item.

I also have a widget test called "View Experience lists experiences from the API once". It checks that the page does not send multiple GET requests just because it rebuilds.

For `ApiClient`, throwing an `ApiException` is better than returning `null` when a request fails because the app needs to distinguish between a successful response with no data and an actual error.

For example, an empty list means that there are currently no Experiences to display. A server error such as `500` means that something went wrong with the request. If both situations returned `null` or an empty list, the page might incorrectly show "No experiences found" instead of an error message.

When `ApiClient` throws an `ApiException`, `FutureBuilder` can detect the error through `snapshot.hasError` and display the appropriate error state with a Retry option. The exception also stores the HTTP status code, which allows the app to handle different errors differently.

For example:
- `401` means the user's authentication is no longer valid, so `runAuthenticated` clears the session and asks the user to log in again.
- `403` means the user is authenticated but does not have permission to perform the action.
- Other errors display an appropriate error message.

I also made sure that the error message shown to users does not expose the raw Django response body. When `DEBUG=True`, Django can return an HTML error page containing a traceback, which should not be displayed directly in the app.

### 3. Compare Django's `SessionAuthentication` with DRF's `TokenAuthentication`. Why does myportfolio_mobile use tokens while sessions stay enabled on the backend?

`SessionAuthentication` and `TokenAuthentication` are two different ways for Django REST Framework to identify an authenticated user.

With `SessionAuthentication`, the user logs in through the website and Django creates a session. The browser stores the session ID in a cookie called `sessionid` and sends it automatically with later requests.

Because browsers automatically include cookies, Django also requires CSRF protection for unsafe requests such as `POST`, `PUT`, `PATCH`, and `DELETE`. In my website, the JavaScript `fetch()` requests send the CSRF token through the `X-CSRFToken` header.

With `TokenAuthentication`, the user first sends a request to `POST /api/v1/auth/token/` to obtain an authentication token. The client then includes that token in the `Authorization` header using the format `Authorization: Token <key>`.

The main difference is that the token is sent explicitly by the client instead of being automatically attached as a browser cookie. Because of this, DRF does not require CSRF validation for these token-authenticated requests. One of the backend tests, `test_owner_token_can_create_project_without_csrf`, checks that a token-authenticated request can create a project without a CSRF token.

Myportfolio_mobile uses `TokenAuthentication` because Flutter is not running inside a browser. The `http` package does not automatically manage Django's session cookies or provide a CSRF token from a Django page. Using a token is more straightforward because the app can store the token in `AuthState` and add it to requests through `ApiClient._authHeader`.

When the user logs out, the app calls `/api/v1/auth/logout/`, which deletes the token from the backend. This makes the token invalid on the server as well.

However, `SessionAuthentication` still needs to stay enabled because the website continues to use Django sessions. The existing Blog and Projects pages use browser requests that rely on the user's login session. Django Admin and the browsable API can also use session authentication.

Both authentication classes are therefore kept in `DEFAULT_AUTHENTICATION_CLASSES`, with `TokenAuthentication` listed first and `SessionAuthentication` second. The order matters because DRF uses the first authentication class when generating the `WWW-Authenticate` header. With token authentication first, an unauthenticated request can return `401` with `WWW-Authenticate: Token`, instead of `403`. This helps the Flutter app recognize when the user needs to log in again.

One limitation of DRF's basic token authentication is that tokens do not expire automatically, and each user has only one token. This means logging out from one device can invalidate the token used by another device. For my single-owner portfolio, this is acceptable, but a larger application would probably need a more advanced authentication system with expiring tokens.

### 4. What do the `build` (very_good_workflows) and `build_apk` jobs in `.github/workflows/main.yaml` do, and why is `*.g.dart` in `.gitignore` even though CI needs those files?

The GitHub Actions workflow is used to automatically check the project when code is pushed to `main` or a pull request is created. It also builds an APK after the CI checks have passed.

The `build` job uses the reusable workflow from `VeryGoodOpenSource/very_good_workflows`. It handles several checks, including:

- Checking out the project and setting up Flutter stable.
- Installing the required packages.
- Running the project's setup command.
- Running `build_runner` to generate files such as `project.g.dart` and `experience.g.dart`.
- Checking the code format using `dart format --set-exit-if-changed lib test`.
- Running `flutter analyze lib test`.
- Running the tests using `very_good test`.

The tests are also run with randomized ordering. This helps check whether tests depend on each other or accidentally rely on a specific execution order.

The workflow also excludes generated `.g.dart` files from the coverage report because they are generated automatically rather than written manually. The `min_coverage: 0` setting means there is no minimum coverage percentage required for the workflow to pass.

After the `build` job succeeds, the `build_apk` job can run because it has `needs: build`. It sets up Flutter again, installs the packages, runs `build_runner`, and builds the release APK using `flutter build apk --release`.

The resulting APK is uploaded as a GitHub Actions artifact named `app-release-apk`. The `if-no-files-found: error` setting makes the job fail if the APK cannot be found, instead of silently completing without producing the expected file.

The reason `*.g.dart` is included in `.gitignore` is that these files are generated from the original Dart models and annotations. For example, `experience.g.dart` is generated from `experience.dart`. The model file is the source of truth, so committing generated files is unnecessary and can cause problems if someone updates the model but forgets to regenerate the corresponding `.g.dart` file.

Instead, CI runs `build_runner` to generate these files before analyzing and testing the project. This means the generated code is based on the current source code rather than relying on an older generated file that might not match the model anymore.

I also encountered an issue related to this during the assignment. My initial `Experience` constructor used `this.category = defaultCategory`, which caused the generated code to fail. `flutter analyze` did not catch it because generated `.g.dart` files are excluded in `analysis_options.yaml`, but the tests failed when the generated code could not be loaded. I fixed the constructor by changing it to `this.category = Experience.defaultCategory`.

This helped me understand why generating the files during CI is important. Even though the generated files are not committed, they still need to be generated and checked as part of the workflow.

---

# AI Disclosure & Reflection (Assignment 9)

### 1. Tools Used

I used Claude Code (Claude Opus 5.5) through VS Code as a learning and coding assistant. I provided it with the Assignment 9 and Tutorial 10 materials, as well as access to my existing Flutter and Django projects.

### 2. Prompting Strategy

I started by asking Claude to inspect my existing projects and help me plan how to approach Assignment 9. I wanted to make sure the implementation followed the assignment requirements while still fitting the structure and code I already had, instead of blindly copying the tutorial.

Throughout the assignment, I worked through the implementation with Claude. There were parts that I worked on myself after discussing the approach, and there were also parts where I asked Claude to help with the implementation because I was confused or unsure how to proceed.

When I got stuck, I asked follow-up questions to understand the problem and the suggested solution. I also asked Claude to review the changes and check whether they matched the assignment requirements. I did not simply accept every suggestion without reviewing it, especially when something did not work as expected.

### 3. Parts Where I Used AI Assistance

I used Claude's assistance in several parts of the assignment, with different levels of involvement:

- **Planning and understanding the project:** Reviewing the existing Flutter and Django structures, identifying what needed to be added, and deciding how the new Experience feature should fit into the existing project.
- **Backend implementation:** Getting help with the Experience API, including the model, serializer, views, permissions, and API behavior.
- **Flutter implementation:** Getting help with connecting the app to the API, handling authentication, and implementing the Experience-related pages and interactions.
- **Testing and debugging:** Asking Claude to help identify errors, review test results, and fix issues that appeared during implementation.
- **Documentation:** Getting help updating the README to reflect the changes made for the assignment.

Some implementation work was done with Claude's help, while other parts involved me following the suggested approach and working through the changes myself. I used Claude more actively when I was unfamiliar with a concept or had difficulty figuring out how to implement something.

### 4. Critical Analysis and Manual Adjustments

One thing I learned during this assignment was that having code generated does not mean it will automatically work correctly with the rest of the project.

For example, I initially assumed that the backend already had the Experience API, but after inspecting the project, I realized that it needed to be implemented. I had to clarify the direction of the assignment and work through the decision to add the Experience API rather than use an existing endpoint.

I also encountered several issues during implementation:

- The Django category choices included the spelling `"resesarch"`. Although it looked like a typo, it was the value already defined in the backend, so the Flutter app needed to send that exact value.
- The initial `Experience` constructor used `this.category = defaultCategory`, which caused an issue in the generated code. I changed it to `Experience.defaultCategory`.
- I encountered date-formatting issues and had to check how dates were being converted between Flutter and Django.
- There were also issues with an automated edit that resulted in an incorrect date display and duplicated content. These needed to be reviewed and corrected instead of assuming the generated changes were correct.

These experiences reminded me that I still needed to understand the code and check how the different parts of the application worked together. I also learned that generated code and automated checks do not necessarily catch every issue, so reviewing the actual implementation is still important.

### 5. Testing and Verification

I used automated tests and local checks to verify the implementation. The checks I ran included:

- 80 Django backend tests.
- Running `build_runner` to generate the required Dart serialization files.
- `dart format` to check formatting.
- `flutter analyze` to check for issues in the Flutter code.
- 101 Flutter tests, including running tests with randomized ordering.
- A Flutter web release build.
- A release APK build.
- HTTP checks against a temporary Django test server to check successful requests, error responses, and authentication behavior.

However, passing automated tests does not mean every user flow has been manually verified. I still need to check the following flows in the actual app:

- [x] Viewing the public Experience list.
- [x] Adding an Experience while logged in and checking that it is saved.
- [x] Deleting an Experience and confirming that it is also removed from Django.
- [x] Checking that an invalidated token requires the user to log in again.
- [x] Logging out through the drawer and home screen.
- [x] Checking the GitHub Actions workflow and confirming that the APK artifact is uploaded.

I also initially had difficulty with the Android SDK setup before I was able to build the APK locally.

### 6. Prompting History / Log

My prompting process was mainly iterative. I first asked Claude to inspect the existing projects and help me plan the implementation based on the assignment and tutorial. After that, I asked for help with specific parts when I encountered problems or did not understand how to proceed.

Some examples of the prompts and follow-up instructions I used during the process include:

**1. Understanding the existing project and planning the implementation**

> I have provided the Assignment 9 and Tutorial 10 materials. First, inspect my existing Flutter and Django projects. Help me understand what needs to be implemented and create a step-by-step plan that follows the assignment requirements while adapting to my current project structure. Don't blindly copy the tutorial if my project already has a different implementation.

**2. Clarifying the backend implementation**

> Can you inspect my Django backend and check whether the Experience API already exists? Explain what is currently available and what still needs to be implemented. Help me decide how to approach this without unnecessarily changing the existing website features.

**3. Understanding the Flutter and API integration**

> I'm still confused about how the Flutter app should communicate with the Django API. Walk me through how the API client, authentication, and Experience model work together. Explain the purpose of each part before making changes.

**4. Getting help when stuck during implementation**

> I'm having trouble understanding this part of the implementation. Can you explain what is causing the issue, why the current approach isn't working, and what the possible solutions are? Help me fix it while keeping the existing project structure.

**5. Reviewing and debugging the implementation**

> Please review the changes against the assignment requirements. Check for incorrect behavior, missing cases, and possible issues between the Flutter and Django implementations. Don't assume the implementation is correct just because it passes the current tests.

**6. Testing and final verification**

> Help me identify which tests and checks I should run before submitting. Explain what each check verifies, help me investigate any failures, and distinguish between things that have passed automated tests and things that still need to be tested manually.

These prompts represent the general approach I used throughout the assignment. I also asked additional follow-up questions and requested adjustments whenever I encountered errors or needed clarification.