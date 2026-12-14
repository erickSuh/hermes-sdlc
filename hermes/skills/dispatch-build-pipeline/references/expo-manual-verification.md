# Manual platform check for Expo apps (AC "runs on iOS + Android")

## Start the app
- iOS: simulator already booted -> `CI=0 npx expo start --ios --port 8081` in a background terminal; it installs the matching Expo Go automatically. Check the Metro log for `iOS Bundled` and no red error.
- Android: boot the AVD (`~/Library/Android/sdk/emulator/emulator -avd <name> -no-snapshot-save -no-audio`, background), poll `adb shell getprop sys.boot_completed` until 1, then stop the other Metro and run `npx expo start --android` (needs `ANDROID_HOME` + platform-tools on PATH). One Metro at a time on port 8081.
- Screenshots: iOS `xcrun simctl io booted screenshot <file>`, Android `adb exec-out screencap -p > file`. Look at them (vision) rather than assuming.

## Driving Android flows (works without extra installs)
- RN `testID` shows up as `resource-id` in `adb shell uiautomator dump`; parse bounds, tap the centre with `adb shell input tap x y`, type with `input text` (spaces as `%s`).
- Write the helper and the flow as files (write_file) and run `python3 flow.py`; inline `python3 -c` is refused in unattended turns.
- Expo Go can show its onboarding/dev-menu sheet over the app, which hides every app element from `uiautomator dump` (tree looks empty, taps say not-found). Open with `exp://…?__expo_disable_onboarding=1&__expo_disable_auto_launch=1&__expo_disable_fab=1`, and single-quote the URL inside the `adb shell am start -d '<url>'` argument: the device shell treats an unquoted `&` as a command separator.
- Only send KEYCODE_BACK to hide the keyboard when `dumpsys input_method` shows `mInputShown=true`; otherwise BACK exits Expo Go. Relaunch with `adb shell am start -a android.intent.action.VIEW -d exp://10.0.2.2:8081 host.exp.exponent`.
- Clear a text field: tap it, KEYCODE_MOVE_END, N x KEYCODE_DEL, then type.
- Assert each flow from the dumped texts (order of items, presence/absence), print PASS/FAIL per flow, and save named screenshots `<platform>-<flow>.png`.

## iOS interaction (AppleScript route, works once Accessibility is granted to the host app)
- Test the grant first: `osascript -e 'tell application "System Events" to tell process "Simulator" to get {position, size} of window 1'` (error -1719 = not granted).
- Tap with `tell application "System Events" to click at {x,y}` (screen coordinates; activate Simulator first), type with `keystroke "text"`, select-all with `keystroke "a" using command down`. A raw CGEvent (swift) click did not register; System Events clicks do.
- Calibrate coordinates, do not guess from window size: `screencapture -x full.png`, find the device screen's top-left and scale (a 390pt-wide device rendered ~0.87x), then map simctl-screenshot pixels `x = X0 + px/3*s`, `y = Y0 + py/3*s`. Verify with row text positions from the AX tree (`position of` static text elements) and fix any >5px error: small touch targets (checkbox circles) are missed by 10px offsets, and a miss may silently focus a nearby input.
- Re-screenshot and view after each tap sequence; assert state by vision since in-app buttons are not reliably AX-pressable.
- Without the grant, simctl cannot tap or type. Before the verification stage, check how taps will be delivered (idb, Accessibility permission for osascript, or the cua-driver computer_use backend) and ask Erick which route to use if none is ready; do this at scaffold time, not after the code is done.
