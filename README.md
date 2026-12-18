# My To-Do List

A simple two-screen To-Do List app built with Flutter. Tasks are saved on the device with `shared_preferences`, so they are still there when the app is opened again.

## What the app does

The app has two screens, with their own addresses:

- **Todo List** — `/`
- **Todo Detail** — `/todo/new` for a new todo and `/todo/:id` for an existing one

### 1. Todo List (`/`)

- Shows every todo with its **title**, a **checkbox**, and a **due date** (if one is set).
- **Mark done:** tap the checkbox to mark a todo done or not done. Done todos show their title struck through. Tapping anywhere else on the row does not change the checkbox.
- **Open detail:** tap the todo row (title area) to open its detail screen.
- **Delete:** tap the delete icon to remove a todo; an **Undo** button appears in the snackbar at the bottom.
- **Add:** tap the **+** button to open the detail screen for a new todo.
- **Empty state:** when there are no todos, the list shows a short message and an **Add your first todo** button.
- The line above the list shows how many tasks are left ("All tasks are done!" when everything is ticked).

### 2. Todo Detail (`/todo/:id` and `/todo/new`)

- **Title** — required. **Save** stays disabled while the title is empty.
- **Note** — optional.
- **Due date** — optional; tap **Pick date** to choose one with the date picker, and the **X** button to clear it.
- **Save** saves the todo and returns to the list.
- **Delete** — an existing todo has a **Delete** button; it removes the todo, returns to the list, and shows **Undo**.
- **Wrong id:** opening a todo id that does not exist shows **"Todo not found"**.

## Run it on your Android phone (USB)

The PC need to have Flutter and the Android SDK installed.

### 1. Prepare the phone

1. Open **Settings → About phone** and tap **Build number** seven times. Enter your PIN if asked; you should see "You are now a developer".
2. Open **Settings → System → Developer options** (the exact menu name can vary by phone brand) and turn on **USB debugging**.
3. Connect the phone to the PC with a USB cable that supports data (some cables only charge).
4. On the phone, tap **Allow** on the "Allow USB debugging?" pop-up. Tick "Always allow from this computer", then tap **Allow**.

### 2. Check that the PC sees the phone

Open a terminal in this project folder:

```powershell
flutter devices
```

Your phone should appear in the list with an ID such as `R58M12345`.

If it does not appear, run this in PowerShell (on this PC, `adb` is not on the PATH, so use its full path):

```powershell
& "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe" devices
```

- `device` means the phone is ready. `unauthorized` means you still need to accept the USB debugging pop-up on the phone; then run `flutter devices` again.
- If nothing is listed, change the phone's USB mode from "Charging only" to **File transfer**, unlock the phone screen, and try another USB cable or port.
- `flutter doctor` should show a green tick for the Android toolchain.

### 3. Run the app on the phone

```powershell
flutter run -d <phone-id>
```

Replace `<phone-id>` with the ID that `flutter devices` showed. If only one phone is connected, `flutter run` also lets you choose it.

The first run can take a few minutes while Gradle builds the app. When it finishes, the app opens on the phone and is connected to your terminal. Press `r` to hot reload after changing code, or `q` to stop.

**Wireless debugging (optional, Android 11+):** connect the phone by USB once and enable **Wireless debugging** in Developer options. Open **Pair device with pairing code** and run `adb pair <ip>:<port>` with the code shown, then `adb connect <ip>:<port>` (use the full `adb` path above if needed). After that, `flutter devices` lists the phone at `<ip>:<port>` and `flutter run -d <ip>:<port>` works without the cable. The phone and PC need to be on the same Wi-Fi network.

## Run it in a browser

From the project folder, run:

```powershell
flutter pub get
flutter run -d chrome
```

To use Microsoft Edge instead, run `flutter run -d edge`.

Flutter opens the app in the browser and prints a local address in the terminal, such as `http://localhost:12345`. Keep the terminal open while using the app; if the browser does not open automatically, copy that address into Chrome or Edge. Press `q` in the terminal to stop the app.

The browser address bar shows the current screen: `/` for the list, `/todo/new` for a new todo, and `/todo/<id>` for an existing todo.

## Other useful commands

```powershell
flutter analyze    # check for code problems
flutter test       # run the tests
```

## Project files

| File | Purpose |
| --- | --- |
| `lib/main.dart` | Loads saved tasks, enables clean browser URLs, and starts the app |
| `lib/app.dart` | App title, blue Material theme, and routes (`/`, `/todo/new`, `/todo/:id`) |
| `lib/screens/home_screen.dart` | Screen 1: todo list with checkbox, due date, delete + Undo, + button, and empty state |
| `lib/screens/todo_detail_screen.dart` | Screen 2: title, note, due date picker, Save, Delete, and "Todo not found" |
| `lib/models/todo.dart` | Todo data (title, note, due date, done) and JSON conversion |
| `lib/data/todo_store.dart` | Saves and loads todos with `shared_preferences` |
| `lib/state/todo_controller.dart` | Todo list logic and the undo snapshot |
| `test/` | Unit tests and widget tests |

## AI use and manual work

AI was used for this project. Here is the split between AI-assisted technical work and the parts that were done manually.

### Technical work done manually 

- **Flutter project setup** — creating the app, adding packages, and keeping the app name and ID the same.
- **Todo List screen code** — the task cards, checkboxes, due date label, delete button, + button, "tasks left" summary, and Undo snackbar. 
- **Todo Detail screen** — the title and note fields, due date picker, disabled Save on empty title, Delete button, and "Todo not found" state. 
- **README** — the run steps, browser steps, project file list, and this section. *Why AI was used:* AI keeps the instructions matched to the current code and explains the steps clearly.

### Technical work done with AI, and why AI was used


- **Task data, saving, and Undo logic** — the todo model (including note and due date), local storage with `shared_preferences`, and returning a deleted todo to its old position. *Why AI was used:* JSON saving and undo bookkeeping need care with edge cases, and AI can handle that reliably.
- **Routing and tests** — clean browser URLs with `go_router`, plus unit tests for the todo logic and storage and widget tests for add, mark done, open detail, edit, delete with Undo, due dates, and "Todo not found". *Why AI was used:* wiring routes and writing checks for every step takes time, and AI can generate and update them quickly when the UI changes.
