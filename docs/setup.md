# Setup – Natural Camera für iPhone (`photoapp`)

Dieses Dokument hält den tatsächlich verifizierten Stand der Entwicklungsumgebung, aktive Prüfkommandos sowie offene Voraussetzungen fest (Struktur nach `docs/setup.md.template`).

## Projekt und Stack

- **Projektziel / Zielplattform**: iOS-Kamera-App als Machbarkeitsprototyp für das Referenzgerät **iPhone 16e** (rückseitige 1×-Fusion-Hauptkamera), Spezifikation in [`product.md`](../product.md).
- **Sprache / Frameworks**: Swift 6 (`Apple Swift version 6.4.2`, `swift-tools-version: 6.0`), CoreImage (`CIRAWFilter`, `CIContext`), CoreGraphics, ImageIO, UniformTypeIdentifiers, Swift Testing (`Testing.framework`). Für das spätere iOS-App-Target zusätzlich SwiftUI, AVFoundation und Vision.
- **Laufzeit / lokale Toolchain (verifiziert am 2026-11-30)**:
  - Host: macOS `27.2.1` (Build `26B131`, `arm64-apple-macosx27.2.0`)
  - Aktives Entwicklerverzeichnis (`xcode-select -p`): `/Applications/Xcode-27.2.0.app/Contents/Developer`
  - Xcode & SDKs: `Xcode 27.2` (`Build version 27B52`), `iOS 27.2` (`iphoneos27.2`), `Simulator - iOS 27.2` (`iphonesimulator27.2`), `macOS 27.2` (`macosx27.2`) sowie iOS-27.2-Simulator-Runtimes (getestet mit `iPhone 17e Simulator`)
  - Physische Geräte (`xcrun xctrace list devices`): bisher nur Host-Mac sichtbar; kein physisches iPhone 16e angeschlossen/gekoppelt
- **Paketmanager / Projektformat**:
  - Swift Package Manager (`Package.swift`, Modul `NaturalCameraCore` für `.iOS(.v17)` und `.macOS(.v14)`).
  - iOS-App-Projekt via XcodeGen ([`project.yml`](../project.yml) -> `NaturalCamera.xcodeproj`, Deployment Target `iOS 17.0`, iPhone-only `TARGETED_DEVICE_FAMILY = "1"`).
- **Relevante Manifest-, Skript- und CI-Dateien**:
  - [`Package.swift`](../Package.swift), `Sources/NaturalCameraCore/*.swift`, `Sources/NaturalRenderCLI/*.swift`, `Tests/NaturalCameraCoreTests/*.swift`
  - [`project.yml`](../project.yml), `NaturalCamera.xcodeproj/`, `App/NaturalCamera/*.swift`, `App/NaturalCameraTests/*.swift`
  - [`scripts/check`](../scripts/check), [`scripts/test-swift`](../scripts/test-swift), [`scripts/test-ios`](../scripts/test-ios), [`.gitleaks.toml`](../.gitleaks.toml)
  - [`.github/workflows/check.yml`](../.github/workflows/check.yml) (läuft auf `macos-15`, installiert `gitleaks` bei Bedarf über Homebrew und ruft `./scripts/check` auf)
  - [`.gitignore`](../.gitignore), [`.claude/settings.json`](../.claude/settings.json)

## Einrichtung und lokale Entwicklung

- **Voraussetzungen / installierte Tools**:
  - Verifiziert vorhanden: `git` (`/usr/bin/git`), `gh` (`/opt/homebrew/bin/gh`, angemeldet als `Ben29030`), `xcodebuild` (`Xcode 27.2`), `xcodes 2.2.1` (via `brew install xcodes`), `xcodegen 2.49.0` (via `brew install xcodegen`), `swift` (`/usr/bin/swift`), `gitleaks 8.30.1` (via `brew install gitleaks`), `uv`, `python3`, `brew`, `graphify 0.9.96`.
  - Verifiziert fehlend (optional): `swiftlint`, `swiftformat`.
  - Lokale Git-Identität (nur im Repository `.git/config`): `Ben Burhop` (`77413293+Ben29030@users.noreply.github.com`).
- **Build- und Test-Kommandos (SwiftPM-Kern)**:
  - `swift build`
  - `./scripts/test-swift` (übergibt unter `/Library/Developer/CommandLineTools` automatisch `-Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing`, da CommandLineTools allein `TestingMacros` nicht im Standardsuchpfad lädt; unter `Xcode.app` läuft direkt `swift test`)
- **Konfiguration**: Aktuell keine Umgebungsvariablen oder `.env`-Dateien erforderlich; App arbeitet gemäß `product.md` rein lokal ohne Backend.

## Prüfkommandos

`./scripts/check` ist der gemeinsame Einstieg für Agenten und CI.

| Prüfart | Befehl / Methode | Voraussetzungen | Wann verpflichtend? | Verifikationsstand / Bezug |
| --- | --- | --- | --- | --- |
| Gemeinsamer Prüfeinstieg | `./scripts/check` | `gitleaks`, Swift 6 | Vor jedem Abschluss / Push und in CI | Lokal verifiziert am 2026-11-30 (Exit `0`) und in GitHub CI auf `macos-15` (Run `46381827967`, `success` auf Commit `c08275d`) |
| Secret-Scan | `gitleaks dir --no-banner --redact .` (über `./scripts/check`) | `gitleaks` + `.gitleaks.toml` | Vor jedem Commit / Push | Verifiziert am 2026-11-30: `98.24 KB` gescannt, keine Leaks |
| Build (Offline-Core) | `swift build` (über `./scripts/check`) | Swift 6 (`CommandLineTools` oder `Xcode.app`) | Bei Code-Änderungen | Verifiziert am 2026-11-30: Exit `0` |
| Tests (Offline-Core) | `./scripts/test-swift` (über `./scripts/check`) | Swift 6 + `Testing.framework` | Bei Code-Änderungen | Verifiziert am 2026-11-30: 6/6 Tests bestanden (`NaturalCameraCoreTests`) |
| Tests (Offline-Core, iOS-Simulator) | `xcodebuild test -scheme NaturalCameraCore-Package -destination 'platform=iOS Simulator,name=iPhone 17e'` | `Xcode 27.2` + `iOS 27.2` Simulator | Bei iOS-Plattform-Änderungen | Verifiziert am 2026-11-30: `** TEST SUCCEEDED **` (`6/6` Tests auf `arm64-apple-ios17.0-simulator`) |
| Formatierung / Linting | Noch nicht eingerichtet (optional `swiftformat` / `swiftlint`) | Tool-Freigabe bei Bedarf | Optional / später festzulegen | Offen |
| Echte Bayer-DNG-Entwicklung (P0) | `swift run natural-render <dng> [out_dir]` | Reale DNG-Testdatei vom Zielgerät | Für P0-Look- und Export-Abnahme | Verifiziert am 2026-11-30 mit iPhone-16e-DNG (`4032 × 3024` -> `3024 × 4032` HEIF/JPEG), siehe [`test-results.md`](../test-results.md) |
| Build (iOS-App, Device-SDK) | `xcodebuild build -project NaturalCamera.xcodeproj -scheme NaturalCamera -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO -quiet` (über `./scripts/check`) | `Xcode` + `iOS`-SDK | Bei App-/Capture-Änderungen | Verifiziert am 2026-11-30: Exit `0` (0 Warnungen) |
| Tests (iOS-App, Simulator) | `./scripts/test-ios` (über `./scripts/check`) | `Xcode` + verfügbarer iPhone-Simulator | Bei App-Änderungen | Verifiziert am 2026-11-30: `NaturalCameraAppTests` (`3/3`) bestanden |
| Hardware-Kamera-Prüfung | Manuelle Tests auf iPhone 16e laut `product.md` (`test-results.md`) | `Xcode.app`, Developer-Signing, physisches iPhone 16e | Für Abnahme P0–P2 | Offen (nicht durch Simulator ersetzbar) |

## Verzeichnisse und technische Grenzen

- **Generierte / ausgeschlossene Verzeichnisse (`.gitignore`)**: `.build/`, `.swiftpm/`, `DerivedData/`, `xcuserdata/`, `*.xcuserstate`, `build/`, `*.ipa`, `*.dSYM*`, `graphify-out/`, `.claude/settings.local.json`, lokale Secret-Dateien (`.env`, `.env.local`, `.env.*.local`, `*.p12`, `*.pem`, `*.mobileprovision`). `.env.example` wird nicht ausgeschlossen.
- **Absicherung (`.claude/settings.json`)**:
  - Sperrt `Read` für `.env`, `.env.local`, `.env.*.local`, `secrets/**`, `*.p12`, `*.pem`, `*.mobileprovision` und fragt vor `git push`, `gh pr *` und `rm -rf *` nach.
  - **Grenze**: Diese Regeln gelten nur für die genannten Claude-Code-Toolmuster; Shell-Aufrufe wie `cat .env` umgehen beispielsweise eine `Read`-Regel. Harte Grenzen müssen durch Dateirechte und Host-/Sandbox-Isolation durchgesetzt werden. Andere Agenten nutzen eigene System-/Workspace-Grenzen.
- **Externe Datenflüsse**: Keine Cloud-Anbindung in der App (`product.md`). GitHub-Push erfolgt in das gemäß Nutzerfreigabe öffentliche Repository `Ben29030/photoapp`.

## Tool-Integrationen

- **Ponytail**: Skill unter `~/.agents/skills/ponytail/SKILL.md` gelesen und bei `NaturalCameraCore` angewendet (minimaler P0-Umfang ohne iOS-App-/Capture-Stubs; Review deckte fehlenden Non-RAW-Schutz in `CIRAWFilter` auf, behoben über `supportedDecoderVersions`-Prüfung + Test).
- **Graphify**: `/Users/benburhop/.local/bin/graphify` (`graphify 0.9.96`) vorhanden, für die kleine M0-/Core-Basis aktuell nicht eingesetzt (Fallback: direktes Quellcode-Review).

## Offene Setup-Punkte

1. **Geräte-Signing & iPhone 16e**: In `NaturalCamera.xcodeproj` das eigene Development-Team für das Target `NaturalCamera` auswählen, ein physisches iPhone 16e koppeln und den ersten P0-Gerätecheck (`CaptureCapabilities` + Bayer-DNG-Aufnahme) in [`test-results.md`](../test-results.md) protokollieren.
2. **DNG-Testset**: Weitere Testmotive laut `product.md` aufnehmen und vergleichen.
