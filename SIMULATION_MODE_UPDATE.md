# Heat Alert V2 - Simulation Mode Update

## What changed

Heat Alert now has a Live Mode and an in-memory Simulation Mode. Both modes use the existing dashboard and existing heat-index formula/classification.

### Modified files
- `lib/screens/home_screen.dart`
  - Adds the shared Live/Simulation mode controls to the existing home dashboard.
  - Uses simulated readings for the existing heat-index hero when Simulation Mode is active.
  - Returns to fetching live weather when Live Mode is selected.
- `lib/screens/weather_screen.dart`
  - Uses the same selected data source as the home dashboard.
  - Keeps the existing heat-index result, classification, and safety guidance UI.
  - Adds a visible simulated-data label when applicable.

- `lib/screens/alerts_screen.dart`
  - Adds a live-updating simulated heat alert/status card to the existing Alerts page.
  - Uses the same simulated heat-index classification and existing category recommendation.
  - Clearly labels the card **SIMULATION ONLY** and explains that it is a test alert, not an official warning.
  - The original static alert reminders remain unchanged and appear in Live Mode as before.

### New files
- `lib/services/simulation_mode_service.dart`
  - Holds the selected mode and temporary simulated readings in memory.
  - Reuses `WeatherService.computeHeatIndexC()`; it does not introduce another formula.
  - Validates temperature (-10°C to 60°C) and relative humidity (0% to 100%).
- `lib/widgets/weather_mode_controls.dart`
  - Provides draggable temperature and humidity sliders and the Apply Simulation / Live Mode controls.
- `test/simulation_mode_service_test.dart`
  - Tests calculation reuse, mode reset, and input validation.

## How to run

1. Extract the project folder.
2. Open `Heat_Alert_Project` in Android Studio or VS Code.
3. Run `flutter pub get`.
4. Run the app using your usual Flutter device/emulator configuration.

No new package dependency was added.

## How to use Simulation Mode

1. Open Heat Alert. It starts in Live Mode and retrieves weather from the existing Open-Meteo integration.
2. On the home dashboard, tap **Try Simulation Mode**.
3. Drag the Temperature and Relative Humidity sliders.
4. Tap **Apply Simulation**.
5. The existing dashboard and Weather screen display the simulated temperature, humidity, heat index, classification, and recommendation.
6. Tap **Live Mode** to return to actual weather readings.

The Weather screen also contains the same mode controls.

## Data and notification behavior

- Simulated values exist only in memory. They are not saved to a database or preferences.
- No database schema or records were changed.
- The original Open-Meteo service and heat-index formula remain unchanged.
- Background and local heat notifications continue to use actual weather fetched by the existing notification service (`checkAndNotify`), unchanged.
- For demos, tapping **Apply Simulation** also shows a local notification titled `[SIMULATION] ...` (via `HeatNotificationService.showSimulatedNotification`) using the same warning text as a real alert for that heat-index category. It is foreground-only, needs notification permission (requested if missing), is not sent for "Not Hazardous", and does not change the saved last-notified category or the real alert settings.
- The Alerts page displays a separate in-app simulation card while Simulation Mode is active. The card disappears automatically when Live Mode is selected; the live alert/reminder content has no simulation label.
- The home screen's 7-day forecast remains the actual API forecast; the simulation changes the current temperature and humidity inputs used for the current heat-index display.

## Validation performed

- Confirmed the supplied ZIP archive can be read and passes ZIP integrity checking.
- Inspected the existing weather service, heat-index service, home dashboard, weather detail screen, and notification service.
- Checked that the new source files and referenced imports are present.
- Added automated unit tests for the simulation controller and input validation.

**Flutter execution limitation:** This working environment does not have the Flutter or Dart SDK installed, so `flutter analyze` and `flutter test` could not be executed here. The added Flutter code therefore still needs to be run through those commands on a machine with the project's Flutter SDK before presenting it as fully verified.

## Remaining limitations

- Simulation mode is session-only. Closing/restarting the app returns it to Live Mode.
- The 7-day forecast remains live and is not simulated.
- The simulation controls are available on the Home and Weather screens. Other informational screens are unchanged.
