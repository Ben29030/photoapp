# Natural Camera für iPhone (`photoapp`)

Machbarkeitsprototyp für eine iPhone-Kamera-App (Referenzgerät: iPhone 16e, rückseitige 1×-Fusion-Hauptkamera), die direkt nach dem Auslösen ein natürlich entwickeltes Foto als HEIF oder JPEG ausgibt – bevorzugt auf Basis von nativem Bayer RAW ohne Apples fertige Standardaufbereitung.

## Geplante Modi

- **P0 – Natural 12**: Einzel-Bayer-RAW (erwartet 12 MP) mit `CIRAWFilter` und versioniertem Preset entwickeln; HEIF-Standardexport, optional JPEG und unverändertes Original-DNG.
- **P1 – Natural HDR**: Reine Dreierreihe (`-2, 0, +2 EV`) in einem `capturePhoto`-Aufruf prüfen, linear zusammenführen und mit Natural-Preset exportieren.
- **P2 – Natural Detail 24**: Experimentelle Hybridfusion aus eigenem 12-MP-RAW-Look und Detail-Ebene eines verarbeiteten 48-MP-Fotos auf ca. 24 MP.
- **Vergleich**: Verarbeitete Apple-Kontrollbilder (24/48 MP) zur objektiven Beurteilung.

Die vollständige Spezifikation und der Testplan stehen in [`product.md`](product.md).

## Aktueller Stand

- **`NaturalCameraCore`** ([`Package.swift`](Package.swift)): Plattformübergreifender SwiftPM-Kern für die P0-Offline-Entwicklung (`NaturalPreset`, `RAWDeveloper`, `ImageExporter`, `DiagnosticRun`) inklusive Swift-Testing-Suite unter `Tests/NaturalCameraCoreTests/`.
- **iOS-App & Hardware-Aufnahme**: Noch nicht angelegt; setzt `Xcode.app` mit iOS-SDK sowie reale Tests auf einem iPhone 16e voraus.

## Projekt-Einstieg

- [`product.md`](product.md): Produktbrief, technische Grenzen, Abnahmekriterien und Testreihenfolge
- [`docs/setup.md`](docs/setup.md): Verifizierter Umgebungsstand, offene Voraussetzungen und Prüfkommandos
- [`PROGRESS.md`](PROGRESS.md): Aktueller Arbeitsstatus, Verifikation und nächster Schritt
- [`AGENTS.md`](AGENTS.md): Verbindliche Arbeits-, Freigabe- und Qualitätsregeln

## Prüfungen

Gemeinsamer Einstieg für lokale Entwicklung und CI (Details und Voraussetzungen in [`docs/setup.md`](docs/setup.md)):

```bash
./scripts/check
```
