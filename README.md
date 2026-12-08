# Tooth Bravery 🦷✨

An offline Android app for kids who feel scared about wiggly and lost baby teeth.
Twinkle, a friendly tooth fairy, guides them through short lessons, a smile
photo diary, brave breathing, and a pillow where she leaves fairy coins.

The idea and the main flow (photo → gap button → how many gaps → continue lesson)
came from a 7-year-old who was scared of his wiggly teeth.

No accounts, no ads, no internet. Photos stay on the device.

## Features

- **Check-in, in the child's own flow:**
  1. 📸 **Photo.** The front camera opens with a smile guide, so the child
     can see their teeth change over time.
  2. 🕳️ **Gap button.** "How many gaps do you have?" The child writes the
     number on a big number pad.
  3. 📖 **Continue lesson.** It picks up exactly where they left off.
- **Nine short lessons, each ending with a quiz.** Twinkle reads them aloud:
  - Why teeth wiggle
  - Does it hurt?
  - You're the boss of your tooth
  - Brave breathing
  - When the tooth comes out
  - Hello, big tooth
  - Why let your tooth go? (what happens if a wiggly tooth stays too long)
  - Brave eating (other side, small bites, soft and cold foods)
  - A tiny drop is okay (for kids who are scared of blood)

  The app never tells a child to pull a tooth. The message is "your tooth knows
  when it's ready."
- **🛏️ The pillow.** When the gap count goes up, Twinkle celebrates and gives the
  child the tooth to put under the in-app pillow. The room goes dark, they count
  3-2-1 together, Twinkle flies in, and by morning there's a gold fairy coin to
  tap and collect.
- **🌬️ "I feel scared" button** on every lesson and check-in screen. It opens a
  guided breathing exercise ("smell the flower, blow out the candle").
- **🍽️ "I ate bravely!" button.** Children who are scared of a wiggly tooth (or
  of blood) sometimes stop eating. Every meal earns a star and praise from
  Twinkle, and three meals in a day make a "super eater".
- **📔 Smile diary.** Every check-in, with its date, photo and gap count.
- **🔒 Grown-ups area:** when to see a dentist, voice and sound switches, a
  button to add a tooth to the pillow by hand, and delete all data.

## Install

Download `ToothBravery.apk` from the [latest release](../../releases/latest),
open it on the tablet, and allow "Install unknown apps" when Android asks.
Allow the camera when the app asks, for the smile photos.

## Build it yourself

No Gradle and no Android Studio: `build.sh` calls the Android SDK tools directly.

Requirements: JDK 17 and the Android SDK with `build-tools;35.0.0` and
`platforms;android-35`. On macOS with Homebrew:

```bash
brew install openjdk@17 android-commandlinetools
sdkmanager "build-tools;35.0.0" "platforms;android-35"
./build.sh            # → ToothBravery.apk
```

Elsewhere, set `JAVA_HOME` and `ANDROID_HOME` first.

The first build creates your own signing key (`toothbravery-release.keystore`
plus a password in `signing.env`). Neither is committed. Keep them: Android only
installs an update over an app signed with the same key.

## Twinkle's voice

Twinkle's lines are recorded clips (`assets/voice/`), not live text-to-speech, so
they sound natural and still work offline. They were made with Audio8-TTS
(Realistic-Air, fine-tuned for Kazakh as `audio8-kk-v1`) by cloning the voice of
LibriTTS-R speaker 1116 (LibriTTS-R, CC BY 4.0, Koizumi et al. 2023). Every clip
was checked with Whisper large-v3 and re-generated until it matched the script.
Anything without a clip, such as a new line added later, falls back to the
device's text-to-speech.

## How it's made

- `assets/index.html`: the whole app (HTML, CSS and JavaScript in one file).
  Progress is kept in `localStorage` and photos in IndexedDB.
- `src/.../MainActivity.java`: a small WebView shell that:
  - serves the page from inside the APK under a private `https://` address, which
    Android requires before it allows the camera;
  - handles the camera permission and the gallery fallback;
  - adds Android's offline text-to-speech for Twinkle's voice.

  The app makes no network requests. Android needs the `INTERNET` permission
  declared for that private address.

Built with [Claude Code](https://claude.com/claude-code).

## Not medical advice

Tooth Bravery is for comfort and learning. If a tooth is knocked out by an
injury, a permanent tooth is involved, or there's swelling, fever, ongoing pain,
or bleeding that won't stop, see a dentist.

## License

[MIT](LICENSE)
