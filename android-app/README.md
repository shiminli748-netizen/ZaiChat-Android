# Z.ai Chat — Android WebView Wrapper

A minimal, no-white-border Android WebView wrapper for **https://chat.z.ai/**.

- Targets **Android 14 (API 34)**, min SDK 24 (Android 7.0+)
- **Edge-to-edge** layout — transparent status & navigation bars, content auto-pads to safe area
- No action bar, no splash, no padding around the web content
- Default WebView User-Agent (chat.z.ai's bot detection accepts it)
- Built with the raw Android SDK toolchain (aapt2 + d8 + apksigner) — **no Gradle, no AndroidX, no Gradle deps to download**

## Features

| Feature | Status |
|---|---|
| Loads chat.z.ai on launch | ✅ |
| Edge-to-edge, no white borders | ✅ |
| Status bar / nav bar do NOT cover content | ✅ (uses `WindowInsets` padding) |
| Day & night theme follow system | ✅ |
| File upload (`<input type=file>`) | ✅ (multi-select + camera capture) |
| Camera / microphone permission for in-page use | ✅ |
| Download manager integration | ✅ |
| Fullscreen video / web fullscreen | ✅ (immersive mode) |
| Back button: exit fullscreen → go back → exit app | ✅ |
| External links open in system browser | ✅ |
| Cookies (incl. third-party) persisted | ✅ |
| WebView remote debugging (`chrome://inspect`) | ✅ |

## Project Layout

```
android-app/
├── AndroidManifest.xml
├── res/
│   ├── values/                       # default (light) theme + strings + colors
│   ├── values-night/                 # dark theme overrides
│   ├── values-v29/                   # API 29+ disables contrast scrim
│   ├── values-night-v29/
│   ├── drawable/ic_launcher_foreground.xml   # vector "Z" letter
│   └── mipmap-anydpi-v26/            # adaptive icon (API 26+)
└── src/com/zai/webchat/MainActivity.java

scripts/
└── build-apk.sh                      # raw toolchain build (aapt2 + d8 + apksigner)

download/
└── ZaiChat_v1.3.apk                  # signed release APK (from GitHub Releases)
```

## Build

The build script uses the raw Android SDK command-line tools — no Gradle required.

### Prerequisites

1. **Android SDK** with:
   - `platforms;android-34`
   - `build-tools;35.0.0`
2. **JDK 11+** (only `javac` + `keytool` + `jar` are used)
3. Set `ANDROID_HOME` to your SDK path

### Steps

```bash
# 1. Edit scripts/build-apk.sh to point at your ANDROID_HOME / JDK paths if needed
# 2. Run:
bash scripts/build-apk.sh
```

Output: `download/ZaiChat_v{VERSION}.apk` (signed with a self-generated keystore).

> ⚠️ The build script will **auto-generate a keystore** on first run (`android-app/zai-release.keystore`). This keystore is **.gitignored** — keep it safe. If you lose it, you won't be able to publish updates that upgrade the existing install (Android refuses signature mismatches).

## Install

1. Transfer the APK to your Android 14 device
2. Allow "install unknown apps" for your file manager
3. Tap to install
4. (Optional) Long-press the icon → App info → disable battery optimization for a smoother experience

## Permissions Used

| Permission | Why |
|---|---|
| `INTERNET` | Load chat.z.ai |
| `ACCESS_NETWORK_STATE` | WebView needs this for cache strategy |

That's it. No camera/mic/storage permission is requested at install time — those are requested at runtime by the WebView only if chat.z.ai's UI triggers them (e.g. voice input button).

## Troubleshooting

- **White screen on launch**: make sure your device's WebView component (Android System WebView / Chrome) is up to date in Play Store
- **Status bar covers the top toolbar**: report an issue with your device model + Android version; the inset logic may need a tweak
- **Crash on launch**: grab `adb logcat | grep ZaiWebChat` and report

## License

MIT — see [LICENSE](LICENSE).

## Acknowledgements

- The Z.ai team for chat.z.ai
- Android Open Source Project for WebView & toolchain
