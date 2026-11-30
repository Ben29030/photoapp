# PROGRESS.md

Aktueller Übergabesnapshot, kein Ereignisprotokoll.

## Aktueller Stand

- Update: 2026-11-30
- Ziel / Scope: Xcode `27.2` + iOS-SDK/Simulator-Toolchain verifizieren und Projekt-Setup für den iOS-App-Start (P0 nach [`product.md`](product.md)) aktualisieren.
- Arbeitsstatus: Technisch fertig
- Letztes Ergebnis: `xcodes 2.2.1` installiert, aktives `Xcode 27.2` (`27B52`, `/Applications/Xcode-27.2.0.app/Contents/Developer`) samt `iOS 27.2` SDK und Simulator-Runtimes verifiziert sowie alle 6 Tests von `NaturalCameraCoreTests` erfolgreich auf dem `iPhone 17e` iOS-Simulator (`arm64-apple-ios17.0-simulator`) ausgeführt.

## Verifikation

- Geprüfter Stand: Commit `34a5f89` (`main` auf `origin/main`) plus Doku-Aktualisierung (`docs/setup.md`, `PROGRESS.md`).
- Pflichtprüfungen und Ergebnisse:
  - `./scripts/check` unter `Xcode 27.2`: Exit-Code `0` (`gitleaks` `123.18 KB` ohne Leaks, `swift build` erfolgreich, `NaturalCameraCoreTests` 6/6 auf macOS bestanden).
  - `xcodebuild test -scheme NaturalCameraCore-Package -destination 'platform=iOS Simulator,name=iPhone 17e'`: `** TEST SUCCEEDED **` (`6/6` Tests auf `iOS 27.2` Simulator bestanden).
  - `xcode-select -p` / `xcodebuild -version` / `xcodebuild -showsdks` / `xcrun simctl list runtimes`: `Xcode 27.2 (27B52)`, `iphoneos27.2`, `iphonesimulator27.2` und `iOS 27.2` Simulator-Runtimes bestätigt.
- Offene Prüflücken / Risiken (für nachfolgende Ausbaustufen):
  - Noch kein physisches iPhone 16e über `xcrun xctrace list devices` sichtbar; kein iOS-App-Target (`CaptureService`, `CaptureCapabilities`, SwiftUI-Sucher) angelegt.
  - Erweiterte P0-DNG-Motive (Tageslicht-Hauttöne, Außen-Gegenlicht, dunkler Innenraum, Laub/Fassade + Apple-Standardvergleich) stehen noch aus.

## Geltende Freigaben

- 2026-11-30: Nutzerfreigabe („mit brew“) für Installation von `xcodes` via Homebrew.
- 2026-11-30: Frühere Freigaben (Repo `Ben29030/photoapp` öffentlich, `gitleaks`, `NaturalCameraCore` für P0) bestehen weiter.

## Nächster konkreter Schritt

1. Kurzen P0-App-Plan (iOS-Target via `xcodegen` + `project.yml` oder `.xcodeproj`, `CaptureCapabilities` / `CaptureService` / SwiftUI-Sucher mit `NaturalCameraCore`) abstimmen und freigeben lassen, danach Gerätecheck auf dem iPhone 16e ausführen.

Fertig, wenn: Das minimale P0-iOS-App-Target unter `xcodebuild` baut und am iPhone 16e den ersten Bayer-RAW-Fähigkeits- und Capture-Test dokumentiert.
