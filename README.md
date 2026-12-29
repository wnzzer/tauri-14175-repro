# tauri-14175-repro

Minimal reproduction for https://github.com/tauri-apps/tauri/issues/14175.

Installs `AppA` 1.0.0, then runs a 1.0.1 NSIS installer with `/UPDATE`, as the updater plugin does:

- same `productName`: the old version is replaced
- `productName` changed to `AppB`, same `identifier`: a second app is installed next to the old one
