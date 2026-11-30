# PROGRESS.md

Aktueller Übergabesnapshot, kein Ereignisprotokoll.

## Aktueller Stand

- Update: 2026-11-30
- Ziel / Scope: M0 nach `docs/agent/bootstrap.md` sowie P0-Offline-Kern `NaturalCameraCore` und ersten realen Bayer-DNG-Render-Test nach [`product.md`](product.md) durchführen.
- Arbeitsstatus: Blockiert
- Letztes Ergebnis: Erstes echtes Bayer-DNG vom iPhone 16e (`4032 × 3024`, iOS `27.2.1`) erfolgreich über `RAWDeveloper` und `ImageExporter` zu sRGB-HEIF und JPEG entwickelt (`test-results.md`). Auf Basis des A/B-Vergleichs wurden `detailAmount` ergänzt, `NaturalPreset.naturalV2` kalibriert und das `natural-render`-CLI (`Sources/NaturalRenderCLI/`) ergänzt. Remote-CI bleibt durch das GitHub-Account-Billing blockiert; lokale Änderungen nach `8177bdb` wurden daher nicht gepusht.

## Verifikation

- Geprüfter Stand: Basis-Commit `8177bdb` (`main` auf `origin/main`) plus lokale, noch uncommittete Änderungen (`Package.swift`, `Sources/NaturalCameraCore/NaturalPreset.swift`, `Sources/NaturalCameraCore/RAWDeveloper.swift`, `Sources/NaturalRenderCLI/NaturalRenderCLI.swift`, `Tests/NaturalCameraCoreTests/NaturalCameraCoreTests.swift`, `.gitignore`, `docs/setup.md`, `test-results.md`, `PROGRESS.md`).
- Pflichtprüfungen und Ergebnisse:
  - `./scripts/check`: bestanden mit Exit-Code `0` (`gitleaks dir` ohne Leaks auf `104.64 KB`, `swift build` inkl. `natural-render` erfolgreich, `NaturalCameraCoreTests` 6/6 Tests bestanden).
  - `swift run natural-render <iPhone-16e-DNG> <scratch>`: `natural_v1` (`4032x3024` -> `3024x4032`, HEIC `5,030,149 B`, JPG `3,610,425 B`) und `natural_v2` (`4032x3024` -> `3024x4032`, HEIC `4,914,531 B`, JPG `3,519,238 B`) verifiziert, siehe [`test-results.md`](test-results.md).
  - GitHub Actions Workflow `Check` (Run `46378757318` auf `macos-15`): wegen GitHub-Billing/Spending-Limit nicht gestartet.
- Offene Prüflücken / Risiken:
  - **CI-Blocker**: `.github/workflows/check.yml` läuft auf GitHub wegen Billing/Spending-Limit auf privaten Runnern nicht an.
  - Weitere P0-Testmotive (Tageslicht-Hauttöne, Außen-Gegenlicht, dunkler Innenraum, Laub/Fassade sowie Vergleich zum Apple-Standardfoto) stehen noch aus.
  - Kein iOS-App-Target und kein Live-Capture-Test (`Xcode.app` fehlt lokal).

## Blocker und offene Entscheidungen

- **GitHub Actions Billing/Spending-Limit** blockiert die Ausführung von `.github/workflows/check.yml` auf `Ben29030/photoapp` (Run `46378757318`).

## Geltende Freigaben

- 2026-11-30: Nutzerfreigabe („Ja“) für Installation von `gitleaks` (und optional `xcodegen`), Anlage/Push des privaten GitHub-Repositorys `Ben29030/photoapp` sowie Einrichtung des SwiftPM-Kernpakets `NaturalCameraCore` für P0.

## Nächster konkreter Schritt

1. Entscheidung zu GitHub-Actions-Billing bzw. einer Prüfausnahme für Remote-CI einholen und den geprüften Stand lokal committen/pushen.
2. Bei Bedarf weitere DNGs (z. B. Tageslicht/Hauttöne/Vergleichs-HEIC der Apple-Kamera) mit `swift run natural-render` gegen `naturalV2` vergleichen; iOS-App-Gerüst anlegen, sobald `Xcode.app` installiert ist.

Fertig, wenn: M0-CI geklärt ist und P0 sowohl mit dem erweiterten DNG-Testset als auch am echten iPhone 16e verifiziert ist.
