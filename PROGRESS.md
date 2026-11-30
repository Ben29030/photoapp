# PROGRESS.md

Aktueller Übergabesnapshot, kein Ereignisprotokoll.

## Aktueller Stand

- Update: 2026-11-30
- Ziel / Scope: M0 nach `docs/agent/bootstrap.md` sowie P0-Offline-Kern `NaturalCameraCore`, `natural-render`-CLI und ersten realen Bayer-DNG-Render-Test nach [`product.md`](product.md) abschließen.
- Arbeitsstatus: Technisch fertig
- Letztes Ergebnis: M0 (`gitleaks`, `.gitleaks.toml`, `scripts/check`, `scripts/test-swift`, `.github/workflows/check.yml`, `.gitignore`, `.claude/settings.json`, `README.md`, `docs/setup.md`) und P0-Offline-Kern (`NaturalCameraCore` mit `NaturalPreset.naturalV1`/`naturalV2`, `RAWDeveloper`, `ImageExporter`, `DiagnosticRun` sowie `natural-render` CLI) fertiggestellt und lokal wie in GitHub Actions (`macos-15`) verifiziert; Repository `Ben29030/photoapp` gemäß Nutzeranweisung öffentlich gestellt.

## Verifikation

- Geprüfter Stand: Commit `c08275d` (`main` auf `origin/main` in `https://github.com/Ben29030/photoapp`), ergänzt um die anschließende Doku-Aktualisierung (`docs/setup.md`, `PROGRESS.md`).
- Pflichtprüfungen und Ergebnisse:
  - `./scripts/check` (`gitleaks dir --no-banner --redact .`, `swift build`, `./scripts/test-swift`): lokal mit Exit-Code `0` bestanden (`gitleaks` ohne Leaks, `swift build` inkl. `natural-render` erfolgreich, `NaturalCameraCoreTests` 6/6 bestanden).
  - `gitleaks git --no-banner --redact`: `2` Commits (`8177bdb`, `c08275d`) ohne Befunde.
  - GitHub Actions Workflow `Check` (Run `46381827967` auf `macos-15` für `c08275d`): bestanden (`success` in `50s`).
  - P0-Real-DNG-Lauf (`swift run natural-render <iPhone-16e-DNG>`): verifiziert (`4032 × 3024` -> aufrecht `3024 × 4032` sRGB HEIC/JPEG für `natural_v1` und `natural_v2`, Details in [`test-results.md`](test-results.md)).
- Offene Prüflücken / Risiken (für nachfolgende Ausbaustufen):
  - Erweiterte P0-DNG-Motive (Tageslicht-Hauttöne, Außen-Gegenlicht, dunkler Innenraum, Laub/Fassade sowie Direktvergleich zum Apple-Standardfoto) stehen noch aus.
  - Das spätere iOS-App-Target (`CaptureService`, `CaptureCapabilities`, SwiftUI-Sucher) sowie P1 (`Natural HDR`) und P2 (`Natural Detail 24`) setzen noch `Xcode.app` (mit iOS-SDK/Simulator) und Live-Tests am iPhone 16e voraus.

## Geltende Freigaben

- 2026-11-30: Nutzerfreigabe („Ja“) für Installation von `gitleaks`, Anlage/Push von `Ben29030/photoapp` sowie Einrichtung von `NaturalCameraCore` für P0.
- 2026-11-30: Nutzeranweisung („Öffentlich stellen“) für die Sichtbarkeitsänderung von `Ben29030/photoapp` auf `public`.

## Nächster konkreter Schritt

1. Weiteres P0-Vergleichsmaterial testen (z. B. Tageslicht-Hauttöne / Außen-Gegenlicht mit DNG + Apple-Standardfoto über `swift run natural-render`) oder nach Installation von `Xcode.app` das iOS-App-Gerüst (`CaptureService` / `CaptureCapabilities` / SwiftUI-Sucher) für den ersten iPhone-16e-Gerätecheck anlegen.

Fertig, wenn: Für den nächsten Schritt (erweitertes DNG-Set oder iOS-App-Gerüst mit `Xcode.app`) eigene Akzeptanzkriterien und Pflichtprüfungen festgelegt und verifiziert sind.
