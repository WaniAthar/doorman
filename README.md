# Doorman

A personal Android app that decides which notifications deserve your attention.

Doorman reads notifications from the apps you pick and sorts each one into one of three buckets:

- **Show now**: worth interrupting you. It stays in the notification panel.
- **Digest**: can wait. It's removed from the panel and collected in the Digest tab.
- **Dismiss**: noise. It's removed and logged.

It learns your taste from a short swipe calibration. You swipe through 16 sample notifications, a language model turns your answers into a short, editable persona, and a decision model uses that persona to judge each new notification.

## What it never does

- **Touch finance or OTP notifications.** Bank, UPI and broker apps, plus anything that looks like an OTP, a transaction or an account number, are skipped before any network call. The pipeline enforces this, not the UI, and you can add more apps to the blocklist.
- **Hide calls, messages, alarms, reminders or navigation.** These always show.
- **Dismiss when it's unsure.** If the model's confidence is low, or the call fails, the notification goes to the digest instead.

## How it works

```
NotificationListenerService (Kotlin, thin)
  -> jnigen bridge -> headless Flutter engine
     1. selected apps only
     2. blocklist and sensitive patterns (no network)
     3. per-app stance, always-show categories, quiet hours
     4. decision model (OpenRouter), falling back to digest on low confidence
     5. log to SQLite, then remove Digest and Dismiss from the panel
```

Per-app stances:

- **Filter**: the model decides.
- **Digest all**: everything from the app goes to the digest.
- **Never touch**: Doorman leaves the app alone.

## Setup

1. Copy `.env.example` to `.env` and add your [OpenRouter](https://openrouter.ai) API key. `.env` is gitignored.
2. Run the app:
   ```sh
   flutter run --dart-define-from-file=.env
   ```
   In VS Code, the included launch configuration passes `.env` for you.
3. On the phone:
   1. Grant notification access.
   2. Exempt Doorman from battery optimization.
   3. Pick the apps to watch in Settings.

Models, both configurable in `.env`:

| Purpose | Default |
| --- | --- |
| Decisions | `antdigital/lingdt-decision-fast-1.0:free` |
| Persona | `stealth/tinsel-alpha` |

> The API key is compiled into the APK. Build it for your own device only and don't share the APK.

## Development

```sh
flutter analyze
flutter test
```

To regenerate the Kotlin bindings, build once (jnigen reads the compiled classes), then run jnigen:

```sh
flutter build apk --debug
dart run jnigen --config jnigen.yaml
```

The code follows the flutter.dev app architecture: `ui/<feature>/{views,view_models}`, with `data/{repositories,services,models}`, and `provider` for state.

## Limitations

Android shows a notification before any listener app sees it, so Doorman can't stop the first popup or sound. It removes the notification right after. To keep noisy apps fully quiet, turn off their notification sound and popups in Android settings.
