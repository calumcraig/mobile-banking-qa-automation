# Automation test: Mobile Banking App

## Choice of test framework

Maestro was chosen over Flutter's native `integration_test` framework for two main reasons:

1. **Tool fit for the target project.** The role this challenge is for confirmed the actual project uses Maestro, so prototyping with it directly demonstrates relevant, transferable experience rather than a generic alternative.
2. **Practical familiarity.** Prior hands-on experience is with Maestro specifically, not with Flutter application development — Maestro's black-box, accessibility-tree-driven approach means automation can be built and debugged effectively without needing deep Flutter/Dart expertise, which is a realistic constraint for a dedicated QA/automation engineer working across multiple app stacks.

Beyond those two practical reasons, Maestro is also a reasonable technical fit for a Flutter banking app specifically:

- It drives the app the same way a real user (or screen reader) does, via the OS accessibility tree: this avoids brittle reliance on implementation details like XPath derived locators.
- Flows are plain YAML, which are straight-forward to create and easily.
- It supports targeting Flutter's `Semantics` identifiers which was one of two approaches specified by the task brief. This made stable selectors straightforward to implement app-side.

## App-side changes

Four `Semantics` identifiers were added to `lib/main.dart` to make the smoke flow's target elements addressable:

| Identifier                  | Element                           | Notes                                                        |
| --------------------------- | --------------------------------- | ------------------------------------------------------------ |
| `login_pin`                 | PIN input field                   | Wrapped with `container: true` to stop the `TextField`'s own implicit semantics (label/error text) merging into the identifier node |
| `login_submit`              | Login button                      | Same `container: true` fix, for the same reason (button label text merging) |
| `accounts_screen`           | Accounts screen root (`ListView`) | Lets the flow assert the post-login screen loaded            |
| `account_row_${acct['id']}` | Each account row                  | Identifier is generated per-row from the account's `id`, producing stable, unique selectors (`account_row_1`, `account_row_2`) for each row in the list |

`Semantics.identifier` was used rather than `Key`, because Maestro drives the app through the OS accessibility layer — `Key` is a Flutter-internal construct and isn't exposed there, so it isn't visible to Maestro.

## Running locally

To run the smoke test, the following set up was used:

- Maestro CLI installed, and an 
- Android device connected and authorised over `adb` (a physical device was used for this prototype — no emulator/Android Studio setup involved).

1. Copy the config template and set the PIN value:

```bash
   cp automation/config/.env.example automation/config/.env
   # edit automation/config/.env and set PIN=1234
```

2. Run the smoke flow:

```bash
   ./automation/scripts/run_smoke.sh
```

The script loads `automation/config/.env` and passes the PIN into Maestro via `-e`, so no test data is hard coded in the flow code.

## Smoke flow

`automation/tests/smoke.yml` — 6 steps, 3 assertions:

1. Launch app with a cleared state (ensures the flow is repeatable regardless of prior session state)
2. Tap the PIN field
3. Input the PIN (from config, not hardcoded)
4. Tap the login button
5. Assert the accounts screen is visible
6. Assert both account rows are visible

## CI considerations

`automation/scripts/run_smoke.sh` is written to be usable with CI: it's a single, non-interactive command with config handled via a file rather than manual input.

A real CI pipeline would need some means of running the smoke test. (As noted in development for this task a real device was used connected to the computer running the app and test.) 

Said CI stage would need to either boot a headless emulator (e.g. the `reactivecircus/android-emulator-runner` GitHub Action) or use a cloud device farm (Browserstack, AWS Device Farm etc), plus a build/install step for the app, before this script's stage runs.

A representative pipeline shape:

```yaml
stages:
  - build         # flutter build + install to target device/emulator
  - provision      # boot emulator or acquire device-farm device
  - test           # ./automation/scripts/run_smoke.sh
```

