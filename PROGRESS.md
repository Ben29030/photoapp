# PROGRESS.md

Aktueller Übergabesnapshot, kein Ereignisprotokoll.

## Aktueller Stand

- Update: 2026-11-30
- Ziel / Scope: M0 nach `docs/agent/bootstrap.md` (verifizierbare Projektbasis, Secret-Scan, CI, Repository) und P0-Offline-Kern `NaturalCameraCore` nach [`product.md`](product.md) einrichten.
- Arbeitsstatus: Technisch fertig
- Letztes Ergebnis: M0-Basis vollständig eingerichtet (`gitleaks 8.30.1`, `.gitleaks.toml`, `scripts/check`, `scripts/test-swift`, `.github/workflows/check.yml`, `.gitignore`, `.claude/settings.json`, `README.md`, `docs/setup.md`) und ersten P0-Offline-Kern `NaturalCameraCore` (`Package.swift`, `NaturalPreset`, `RAWDeveloper`, `ImageExporter`, `DiagnosticRun`) mit 6 bestandenen Swift-Testing-Tests umgesetzt; lokales Repo vorbereitet für Initial-Commit und privates GitHub-Repository `Ben29030/photoapp`.

## Verifikation

- Geprüfter Stand: Arbeitsbaum auf Branch `main` vor dem Initial-Commit (nach Abschluss der letzten Code- und Doku-Änderung erneut mit `./scripts/check` zu prüfen; Commit-Hash und CI-Ergebnis folgen direkt nach Commit/Push).
- Pflichtprüfungen und Ergebnisse:
  - `./scripts/check` (`gitleaks dir --no-banner --redact .`, `swift build`, `./scripts/test-swift`): zuletzt ausgeführt nach finaler Code-Änderung (`RAWDeveloper.swift` Non-RAW-Schutz + Tests) mit Exit-Code `0`; `gitleaks` scannte `98.24 KB` ohne Befunde, `swift build` erfolgreich, `NaturalCameraCoreTests` mit 6/6 bestandenen Tests (`presetNaturalV1DefaultsAreVersionedAndCodable`, `rawDeveloperRejectsEmptyAndNonRawInputs`, `exporterWritesValidHEIFAndJPEGWithExpectedDimensions`, `exporterRejectsInvalidQualityAndEmptyImage`, `exporterPreservesOriginalDNGBytesAndWritesExports`, `diagnosticRunDefaultsUnverifiedHardwareFields`).
  - Ponytail-Review auf `NaturalCameraCore` durchgeführt: deckte auf, dass `CIRAWFilter` JPEG/HEIF-Daten still mit `supportedDecoderVersions = [.none]` dekodiert hätte; durch explizite Prüfung (`unsupportedNonRAWInput`) + Test geschlossen.
- Offene Prüflücken / Risiken:
  - `RAWDeveloper` wurde mangels realer iPhone-16e-DNG-Testdatei bisher nur gegen Fehlerpfade und JPEG/HEIF-Abweisung getestet; echter Bayer-DNG-Entwicklungstest steht noch aus.
  - Kein iOS-App-Target und kein `xcodebuild`-Lauf möglich, da `Xcode.app` (iOS-SDK/Simulator) fehlt.
  - `xcodegen` wurde bewusst erst nach Verfügbarkeit von `Xcode.app` zurückgestellt.

## Geltende Freigaben

- 2026-11-30: Nutzerfreigabe („Ja“) für Installation von `gitleaks` (und optional `xcodegen`), Anlage/Push des privaten GitHub-Repositorys `Ben29030/photoapp` sowie Einrichtung des SwiftPM-Kernpakets `NaturalCameraCore` für P0.

## Nächster konkreter Schritt

1. Sobald `Xcode.app` installiert ist (oder Test-DNGs vom iPhone 16e vorliegen): echten Render-Test mit Bayer-DNGs gegen `RAWDeveloper` (`NaturalPreset.naturalV1`) ausführen bzw. iOS-App-Target mit `CaptureService` / `CaptureCapabilities` für den ersten iPhone-16e-Gerätecheck anlegen.

Fertig, wenn: Ein echtes Bayer-DNG vom iPhone 16e mit `RAWDeveloper` + `ImageExporter` reproduzierbar als sRGB-HEIF/JPEG entwickelt wurde und der iOS-Capture-Pfad am Zielgerät verifiziert ist.
