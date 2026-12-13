# Screenshots

Real pixels from the app running, captured at 390x844 @2x on headless Chromium against
`flutter build web`. They are not mockups and nothing here is hand-drawn.

Why the web build: the build machine has no Android device or emulator, so the Flutter UI was
run as a web build to exercise and photograph the real widget tree, real fonts and real
layout.

What that means for the connect button: a browser has no VpnService, so the app swaps in
`PreviewVpnEngine` and marks every screen it drives with the amber "preview" badge in the
header. `02-connected.png` was rendered with that preview engine so the connected design
could be reviewed. The Android build never constructs it: it always uses `NativeVpnEngine`
-> `VpnController` -> the official WireGuard tunnel library.

Files:
- 01-home.png      idle home screen
- 02-connected.png connected state (preview engine, amber badge visible in the header)
- 03-servers.png   server list with measured latency chips
- 04-import.png    import sheet with the config placeholder and file/paste actions
- 05-settings.png  language, auto-connect, kill-switch explanation, engine line
