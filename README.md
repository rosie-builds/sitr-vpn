# سِتر — WireGuard VPN client

A small, good-looking WireGuard client for Android, plus the server kit that gives it something to connect to.

- **Real tunnel, no mock.** The app is a thin UI over the official WireGuard for Android tunnel library (`com.wireguard.android:tunnel`), the same embeddable library the WireGuard app itself is built on. `setState(UP)` only returns once the tunnel is up; if Android has not granted VPN consent it throws and the UI shows the failure.
- **Arabic first.** RTL by default, English one tap away in settings.
- **Server list, import, QR.** Import a wg-quick `.conf` from a file or by pasting it; the app validates keys and endpoint, measures a real TCP round trip to each endpoint, and can show a config as a QR for another device.

## How the tunnel actually works

```
Flutter UI  ──MethodChannel "sitr/vpn"──►  MainActivity
                                             │
                                             ▼
                                        VpnController (Kotlin)
                                             │  Config.parse(wg-quick text)
                                             │  GoBackend.setState(tunnel, UP, config)
                                             ▼
                    com.wireguard.android:tunnel  (GoBackend.VpnService)
                                             │  creates the TUN interface
                                             │  hands the fd to wireguard-go
                                             ▼
                                  encrypted UDP to the server:51820
```

- `VpnController.kt` parses the config with the library's own parser, brings the tunnel up on a background thread, streams state changes back over an `EventChannel`, and polls `totalRx()/totalTx()` once a second for the live counters.
- `MainActivity.kt` handles the one system dialog: `VpnService.prepare()` → consent → `onActivityResult`.
- The library's own manifest declares `GoBackend$VpnService` with `BIND_VPN_SERVICE`; this app adds only `INTERNET` and `ACCESS_NETWORK_STATE`.
- If the tunnel drops without the user asking (consent revoked, service killed), the engine reports `DOWN` and the UI stops claiming it is connected.

## What is verified, and what is not

Verified on the build machine:

- `flutter analyze` clean, `flutter test` green (8 tests over the config parser).
- Release APK builds and is signed: `apksigner verify` passes (v2 scheme, CN=Sitr VPN).
- The APK contains `lib/arm64-v8a/libwg-go.so`, `libwg-quick.so`, `libwg.so` from the tunnel library, `libapp.so` for arm64, and the merged manifest declares `com.wireguard.android.backend.GoBackend$VpnService` with `android.permission.BIND_VPN_SERVICE`.

Not verified here, because there is no Android device or emulator in the build box:

- An actual handshake with a live server (the UI was exercised on the web build, the Android path is compile-and-package verified only).
- Behaviour on a specific OEM's battery manager.

## Screenshots

`screenshots/` holds renders of the running app. See `screenshots/README.md` for exactly how they were produced.

## Build

```bash
flutter pub get
flutter build apk --release --target-platform android-arm64
```

Signing: create `android/key.properties` with `storePassword`, `keyPassword`, `keyAlias`, `storeFile` pointing at a keystore next to it. Without that file the build falls back to debug signing. `.github/workflows/android.yml` builds and publishes a signed APK on a `v*` tag, and generates a throwaway key when the `ANDROID_*` secrets are absent.

## Layout

```
lib/
  main.dart, app.dart          entry, shell, tabs
  app_state.dart               connection state machine, server list, settings
  engine.dart                  VpnEngine: Android platform channel + web preview
  wg_config.dart               wg-quick parser and validation
  store.dart                   shared_preferences persistence
  ui/                          home, servers, import sheet, settings, widgets
android/app/src/main/kotlin/com/mohamednitro/sitr/
  MainActivity.kt              VPN consent + platform channels
  VpnController.kt             WireGuard tunnel library bridge
```
