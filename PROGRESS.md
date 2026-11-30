# PROGRESS.md

Aktueller Übergabesnapshot, kein Ereignisprotokoll.

## Aktueller Stand

- Update: 2026-11-30
- Ziel / Scope: P0-iOS-App-Gerüst (`NaturalCamera` über `XcodeGen` mit `CaptureCapabilities`, `CaptureService`, `CameraPreviewView`, `CaptureViewModel`, `ContentView` und `NaturalCameraAppTests`) auf Basis von `NaturalCameraCore` nach [`product.md`](product.md) umsetzen und in `./scripts/check` integrieren.
- Arbeitsstatus: Technisch fertig
- Letztes Ergebnis: `xcodegen 2.49.0` installiert, [`project.yml`](project.yml) + `NaturalCamera.xcodeproj` sowie die P0-SwiftUI-/`AVFoundation`-App unter `App/NaturalCamera/` und 3 Unit-Tests in `App/NaturalCameraTests/` erstellt; `./scripts/check` inkl. Device-SDK-Build (`generic/platform=iOS`) und Simulator-App-Tests (`./scripts/test-ios`) verifiziert.

## Verifikation

- Geprüfter Stand: Arbeitsbaum auf `main` (auf Basis von Commit `09a5c96`), bereit für Commit und Push nach abschließendem `./scripts/check`.
- Pflichtprüfungen und Ergebnisse:
  - `./scripts/check`: bestanden mit Exit-Code `0` (`gitleaks dir` `187.53 KB` ohne Leaks, `swift build` erfolgreich, `./scripts/test-swift` 6/6 bestanden, `xcodebuild build ... generic/platform=iOS CODE_SIGNING_ALLOWED=NO` ohne Warnungen bestanden, `./scripts/test-ios` 3/3 `NaturalCameraAppTests` bestanden).
  - Ponytail-Review auf `App/NaturalCamera/`: Zoom-Lock-Fehlerbehandlung in `CaptureService.swift` nachgeschärft (`failEarly`, kein stilles Übergehen fehlgeschlagener `lockForConfiguration`-Aufrufe bei Zoom ≠ 1.0) und `TARGETED_DEVICE_FAMILY: "1"` + `UIRequiresFullScreen: YES` in `project.yml` gegen Orientierungs-Warnung ergänzt.
- Offene Prüflücken / Risiken (für den nächsten Hardware-Schritt):
  - `AVCaptureSession`, `AVCapturePhotoOutput.isBayerRAWPixelFormat`, `maxPhotoDimensions`, `maxBracketedCapturePhotoCount` und echte Live-DNG-Aufnahme konnten ohne gekoppeltes iPhone 16e im Simulator nicht am Sensor verifiziert werden (Simulator liefert kontrolliert `rearWideCameraUnavailable`).
  - Für Device-Deployment muss in Xcode einmalig das persönliche Apple-Signing-Team im Target `NaturalCamera` gewählt werden.

## Geltende Freigaben

- 2026-11-30: Nutzerfreigabe („Ja“) für Installation von `xcodegen` und Anlage des minimalen P0-iOS-App-Targets (`NaturalCamera`).
- 2026-11-30: Bestehende Freigaben (öffentliches Repo `Ben29030/photoapp`, `gitleaks`, `xcodes`, `NaturalCameraCore`).

## Nächster konkreter Schritt

1. `NaturalCamera.xcodeproj` in Xcode öffnen, persönliches Signing-Team setzen, auf dem iPhone 16e starten und die gemessenen `CaptureCapabilities`-Werte sowie die erste Live-Bayer-DNG-Aufnahme (inkl. `natural_v2`-Export und Vergleich zum Standardfoto) in [`test-results.md`](test-results.md) festhalten.

Fertig, wenn: Auf dem physischen iPhone 16e mindestens ein echtes Bayer-DNG samt HEIF- und JPEG-Export und Diagnosedaten aufgenommen, erneut entwickelt und in [`test-results.md`](test-results.md) abgenommen ist.
