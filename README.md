# My To-Do List

A simple two-screen To-Do List app built with Flutter. Tasks are saved on the device with `shared_preferences`, so they are still there when the app is opened again.

## What the app does

1. **Home screen ("My To-Do List")**
   - Type a task in the box and tap **Add** (or press Enter on a keyboard).
   - Tick the checkbox to mark a task as done; its text becomes grey and crossed out.
   - Tap the edit icon to open the second screen.
   - Tap the delete icon to remove a task; an **Undo** button appears in the snackbar at the bottom.
   - The line above the list shows how many tasks are left ("All tasks are done!" when everything is ticked).
2. **Edit Task screen**
   - Change the task title.
   - Turn **Completed** on or off.
   - Tap **Save Changes** to go back and see the update, or **Cancel** / the back arrow to discard changes.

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

## Other useful commands

```powershell
flutter analyze    # check for code problems
flutter test       # run the tests
```

## Project files

| File | Purpose |
| --- | --- |
| `lib/main.dart` | Loads saved tasks and starts the app |
| `lib/app.dart` | App title and simple blue Material theme |
| `lib/screens/home_screen.dart` | Screen 1: task list, add, mark done, delete + Undo |
| `lib/screens/edit_task_screen.dart` | Screen 2: edit title and status, save/cancel |
| `lib/models/todo.dart` | Task data and JSON conversion |
| `lib/data/todo_store.dart` | Saves and loads tasks with `shared_preferences` |
| `lib/state/todo_controller.dart` | Task list logic and the undo snapshot |
| `test/` | Unit tests and widget tests |

## AI use and manual work

AI was used for this project. Here is the split between AI-assisted technical work and the parts that were done manually.

### Technical work done manually 

- **Flutter project setup** — creating the app, adding packages, and keeping the app name and ID the same.
- **Home screen code** — the add row, task cards, checkboxes, edit/delete buttons, "tasks left" summary, and Undo snackbar. 
- **Edit Task screen** — the title field, Completed switch, empty-title validation, and Save/Cancel buttons. 
- **README** — the run steps, browser steps, project file list, and this section. *Why AI was used:* AI keeps the instructions matched to the current code and explains the steps clearly.

### Technical work done with AI, and why AI was used


- **Task data, saving, and Undo logic** — the task model, local storage with `shared_preferences`, and returning a deleted task to its old position. *Why AI was used:* JSON saving and undo bookkeeping need care with edge cases, and AI can handle that reliably.
- **Tests** — unit tests for the task logic and storage, plus widget tests for add, mark done, delete with Undo, and edit. *Why AI was used:* writing checks for every step takes time, and AI can generate and update them quickly when the UI changes.
