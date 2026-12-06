<p align="center"><img src="docs/icon.svg" width="96" alt="Doorman icon"></p>

<h1 align="center">Doorman</h1>

A personal Android app that decides which notifications deserve your attention.

<p align="center">
  <img src="docs/demo.gif" width="260" alt="Swipe calibration, persona and home screen">
</p>

Doorman reads notifications from the apps you pick and sorts each one into one of three buckets:

- **Show now**: worth interrupting you. It stays in the notification panel.
- **Digest**: can wait. It's removed from the panel and collected in the Digest tab.
- **Dismiss**: noise. It's removed and logged.

It learns your taste from a short swipe calibration. You swipe through 16 sample notifications, a language model turns your answers into a short, editable persona, and a decision model uses that persona to judge each new notification.

## Screens

Screenshots from a real phone, after a day of use.

| Home | Digest | Digest |
| :---: | :---: | :---: |
| <img src="docs/home.jpg" width="230"> | <img src="docs/digest.jpg" width="230"> | <img src="docs/digest-more.jpg" width="230"> |
| Today's counts and listener health | Zepto promos dismissed, with the model's confidence | Flight and shopping offers dismissed |

| Persona | Choose apps |
| :---: | :---: |
| <img src="docs/persona.jpg" width="230"> | <img src="docs/apps.jpg" width="230"> |
| Rules written from the 16 swipes, editable | Per-app stance: Filter, Digest all, Never touch or Off |

## What it never does

- **Touch finance or OTP notifications.** Bank, UPI and broker apps, plus anything that looks like an OTP, a transaction or an account number, are skipped before any network call. The pipeline enforces this, not the UI, and you can add more apps to the blocklist.
- **Hide calls, messages, alarms, reminders or navigation.** These always show.
- **Dismiss when it's unsure.** If the model's confidence is low, or the call fails, the notification goes to the digest instead.

## How it works

```mermaid
flowchart TD
    N([Notification posted]) --> A{App selected?}
    A -- no --> X[Ignored]
    A -- yes --> S{Finance, OTP or<br/>blocklisted?}
    S -- yes --> X
    S -- no --> R{Rule applies?<br/>stance, call/message,<br/>quiet hours}
    R -- yes --> V
    R -- no --> M[Decision model<br/>persona + past answers]
    M --> C{Confidence ≥ 0.6?}
    C -- no --> D
    C -- yes --> V{Verdict}
    V --> P[Show now<br/>stays in panel]
    V --> D[Digest<br/>removed, saved for later]
    V --> Q[Dismiss<br/>removed, logged]

    classDef show fill:#5EEAD4,color:#12141A,stroke:#5EEAD4
    classDef digest fill:#FBBF4C,color:#12141A,stroke:#FBBF4C
    classDef dismiss fill:#FF7A6B,color:#12141A,stroke:#FF7A6B
    class P show
    class D digest
    class Q dismiss
```

Everything up to the model runs on the phone with no network call. Under the hood, a thin Kotlin `NotificationListenerService` hands each notification to a headless Flutter engine through jnigen bindings, and every decision is logged to SQLite before anything is removed.

Per-app stances:

- **Filter**: the model decides.
- **Digest all**: everything from the app goes to the digest.
- **Never touch**: Doorman leaves the app alone.

## How a notification gets judged

Steps 1 to 3 are plain rules that run on the phone. Only a notification that gets through them is sent to a model.

### 1. Calibration builds a persona

During onboarding you swipe 16 sample notifications. They come in contrasting pairs, such as a food delivery offer versus "your order is on the way", or a like versus a direct message. Each swipe gets one of three answers:

| Swipe | Meaning | Rule word |
| --- | --- | --- |
| Right | worth a ping | Ping |
| Left | not worth it | Hold |
| Up | never show this kind | Never |

The persona model (`stealth/tinsel-alpha`) turns those answers into 4 to 7 short rules, under 150 words. The prompt makes it describe kinds of notifications, never app names, so the rules carry over to apps you didn't swipe on. It may only write rules that follow from your answers. For example:

```
- Ping things already underway that need you now: a ride arriving, a meeting starting, a delivery at the door.
- Hold routine promotions and small discounts.
- Never show engagement bait like likes and profile views.
```

You can edit the persona or regenerate it. Every save creates a new version, and each decision records which version it used.

### 2. Each notification becomes a question

For a notification that needs judging, Doorman builds a short text with three parts:

```
Preferences:
<your persona>

Past answers:
- App: "text" -> Ping | Hold | Never      (up to 5)

Notification:
App, Title, Body, Category, Time of day
```

The past answers are your own swipes most like this notification. Doorman scores each one: +10 if it's from the same app, plus points for each word of four or more letters it shares with this notification. It keeps the top five that score above zero.

### 3. The decision model picks a rule

The text goes to the OpenRouter Decisions API with one question and three fixed choices. The choices are worded with the same Ping / Hold / Never words as the persona, so the model matches rules instead of guessing.

> Which of this person's rules does this notification fall under?

| Choice | Criteria given to the model | Doorman does |
| --- | --- | --- |
| `show_now` | Matches a Ping rule, or is clearly urgent and personal | leaves it in the panel |
| `digest` | Matches a Hold rule, or is unclear | removes it and adds it to Digest |
| `dismiss` | Matches a Never rule | removes it and logs it |

The default model is `antdigital/lingdt-decision-fast-1.0:free`, a small model trained for this kind of choice. It returns the chosen option, a probability for each option and a confidence score, usually within 1 to 2 seconds.

### 4. Doorman applies the verdict

- **The result counts only if** the confidence is at least **0.6** and the answer is one of the three choices.
- **Low confidence, a refusal, a timeout or no API key** all mean **digest**. Doorman never dismisses a notification because of an error.
- **Every decision is saved before anything is removed**, with the verdict, confidence, probabilities and persona version. If saving fails, the notification stays in the panel. If removal fails, it's still logged. Either way, nothing is lost silently.
- **Only the package name goes to the debug log.** Notification text never does.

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
