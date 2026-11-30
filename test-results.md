# Testergebnisse – Natural Camera für iPhone

Dokumentation der ausgeführten Tests gemäß [`product.md`](product.md), Abschnitt 7.

## Übersicht der Modi

| Modus / Bereich | Status | Referenz / Stand |
| --- | --- | --- |
| P0 – Offline-RAW-Entwicklung & Export (`NaturalCameraCore`) | Verifiziert (erstes reales Bayer-DNG) | Lokaler Stand nach `8177bdb`, getestet mit iPhone-16e-DNG |
| P0 – Live-Aufnahme (`AVFoundation` / SwiftUI-App) | Noch nicht getestet | Blockiert durch fehlendes `Xcode.app` und iOS-SDK |
| P1 – Natural HDR (Dreierreihe) | Noch nicht getestet | Steht noch aus |
| P2 – Natural Detail 24 (12-MP-RAW + 48-MP-Hybrid) | Noch nicht getestet | Steht noch aus |

## P0 – Einzel-RAW-Testlauf 1 (iPhone 16e Bayer-DNG)

- **Datum / Umgebung**: 2026-11-30, macOS `27.2.1` (`arm64`), Apple Swift `6.4.2`, `NaturalCameraCore` + `natural-render` CLI.
- **Eingabedatei**: `IDG_20261130_091439_214.DNG` (lokal übergeben, nicht im Git-Repository gespeichert).
- **Gemessene Eingangsdaten**:
  - Gerät / OS: `Apple iPhone 16e`, Software `27.2.1`
  - Dateityp / Größe: `com.adobe.raw-image`, `16,321,914 Bytes`, verlustfrei komprimiertes Bayer-CFA-DNG (`PhotometricInterpretation = 32803`, `Depth = 16`, `Compression = 7`)
  - Sensor-/Native-Maße: `4032 × 3024`, EXIF-Orientierung `6` (Hochformat)
  - Belichtung: ca. `1/165 s` (`0.00606 s`), ISO `125`, eingebettete Vorschau (`previewImage`) `nil`
  - `CIRAWFilter`: `decoderVersion = 8.dng`, `supportedDecoderVersions = ["6.dng", "7.dng", "8.dng", "9.dng"]`, `baselineExposure = 0.53`
  - Unterstützte Anpassungen am Ziel-DNG: `luminanceNoiseReduction`, `colorNoiseReduction`, `sharpness`, `contrast`, `detail`, `localToneMap`, `moire`; **nicht unterstützt**: `lensCorrection`, `despeckle`
- **Reproduzierbare Testschritte**:
  1. `./scripts/check` (bestätigt `gitleaks`, `swift build` und 6/6 Unit-Tests in `NaturalCameraCoreTests`)
  2. `swift run natural-render <pfad-zur-dng> <ausgabeordner>`
- **Ergebnisse und Ausgabegrößen**:
  - `natural_v1`: Eingang `4032 × 3024` -> Ausgang aufrecht `3024 × 4032` (`sRGB IEC61966-2.1`, EXIF-Orientierung `1`), HEIF `5,030,149 Bytes`, JPEG `3,610,425 Bytes`, Laufzeit ~`0.50 s` (HEIF + JPEG zusammen).
  - `natural_v2`: Eingang `4032 × 3024` -> Ausgang aufrecht `3024 × 4032` (`sRGB IEC61966-2.1`, EXIF-Orientierung `1`), HEIF `4,914,531 Bytes`, JPEG `3,519,238 Bytes`, Laufzeit ~`0.31 s` (HEIF + JPEG zusammen).
- **Beobachtete Bildqualität (Gegenlicht-Innenraumszene mit hellen Flächen, dunklen Textilien und feiner Textur)**:
  - **`CIRAWFilter`-Standard** (`localToneMap=1.0, boost=1.0, lumaNR=0.0, sharpness=0.5, detail=0.5`): erhält Zeichnung in sehr hellen Flächen, hebt aber dunkle Schatten flach/grau an und lässt deutliches Luminanzrauschen auf glatten Holzflächen stehen.
  - **`natural_v1`** (`exposure=0.0, boost=0.75, boostShadow=0.95, localToneMap=0.15, contrast=0.25, sat=0.92, lumaNR=0.15, colorNR=0.45, sharpness=0.15`): tiefere Schatten und saubere Rauschkontrolle ohne Glättungsartefakte, clippt jedoch helle Gegenlichtflächen sichtbar früher als der Standard.
  - **`natural_v2`** (`exposure=-0.15, boost=0.90, boostShadow=0.65, localToneMap=0.45, contrast=0.15, detail=0.25, sat=0.93, lumaNR=0.12, colorNR=0.45, sharpness=0.15`): klar bester Kompromiss in diesem Test — bewahrt sichtbare Zeichnung in hellen Projektions-/Fensterbereichen, behält tiefe Schatten mit Zeichnung sowie feine Strick- und Holztextur ohne Halos oder überschärfte Kanten.
  - **Nutzer-Sichtprüfung (2026-11-30)**: Unterschied zwischen `natural_v1` und `natural_v2` insgesamt gering; `natural_v2` minimal bevorzugt.
- **Offene P0-Testlücken**:
  - Weitere DNG-Testmotive gemäß `product.md` stehen noch aus: Hauttöne bei Tages- und Kunstlicht, starkes Gegenlicht im Freien mit Himmel, dunkler Innenraum, feines Laub/Fassade sowie Direktvergleich gegen Apples Standardfoto derselben Szene.
  - Live-Aufnahme am iPhone 16e (`AVCapturePhotoOutput`, `availableRawPhotoPixelFormatTypes`, `maxPhotoDimensions`, `maxBracketedCapturePhotoCount`) noch nicht verifiziert.
