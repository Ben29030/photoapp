# Projektstart aus der Vorlage

Dieses Detailverfahren ergänzt `AGENTS.md`. Die dortigen Freigabe-, Sicherheits- und Abschlussgrenzen gelten unverändert. Diese Datei erteilt keine Freigabe.

## M0: verifizierbare Basis einrichten

M0 ist das erste Arbeitspaket eines abgeleiteten Projekts.

1. Repository klären: Bei neuen Projekten ist ein privates GitHub-Repository Standard. Vor Neuanlage, erstem Upload oder Sichtbarkeitsänderung Zielkonto, Name und Freigabe klären; bestehende Freigaben nicht erneut einholen.
2. Einstieg anpassen: `README.md` durch Projektzweck und Einstieg ersetzen. In `PROGRESS.md` Datum, Ziel/Scope und einen Arbeitsstatus nach `AGENTS.md`, Abschnitt 4 setzen.
3. `.gitignore` um projektspezifische Build-, Test- und Tool-Artefakte ergänzen. Bestehende Regeln erhalten.
4. Prüfungen einrichten: Geprüfte Befehle in `CHECKS` von `scripts/check` eintragen und in `docs/setup.md` dokumentieren. Laufzeit und Abhängigkeiten in `.github/workflows/check.yml` ergänzen. Einen Secret-Scanner nach `docs/agent/workflows.md` auswählen und eintragen; bis dahin bleibt der Diff manuell zu prüfen.
5. Absicherung prüfen: `.claude/settings.json` an das Projekt anpassen, ohne Schutz abzuschwächen. Die Regeln decken nur die dort genannten Dateinamen und Befehlsformen ab; beispielsweise umgeht `cat .env` eine `Read`-Regel. Für harte Grenzen die Sandbox oder Dateirechte nutzen und das Ergebnis in `docs/setup.md` festhalten. Andere Agenten separat konfigurieren.
6. Tool-Profil nur bei konkretem Bedarf nach `docs/agent/tools.md` einrichten. Nichtbedarf oder Fallback dokumentieren; nicht verfügbare Tools sind kein pauschaler M0-Blocker.

Fertig, wenn:

- `./scripts/check` lokal mit Exit-Code 0 läuft und die festgelegten Pflichtprüfungen tatsächlich ausführt;
- die CI denselben Befehl ausführt, sofern ein Remote-Repository freigegeben und eingerichtet ist;
- Setup und `.gitignore` reproduzierbar eingerichtet beziehungsweise dokumentiert sind;
- offene Punkte und genehmigte Prüfausnahmen getrennt ausgewiesen sind.

## Kaltstart ohne Setup-Dokument

Wenn `docs/setup.md` fehlt, mit vorhandenen Projektskripten, Manifesten, Lockfiles und CI-Konfigurationen beginnen. Die erste Codeanalyse benötigt kein vollständiges Setup-Dokument. Für das aktuelle Arbeitspaket benötigte Kommandos aus dem Bestand ermitteln, Voraussetzungen prüfen und die Kommandos tatsächlich ausführen, soweit freigegeben und möglich.

Für die erste projektspezifische Setup-Dokumentation `docs/setup.md.template` als Strukturhilfe verwenden. Das Template ist kein Nachweis und muss nicht vor jeder Kleinstaufgabe ausgefüllt werden. In `docs/setup.md` bestätigte Ergebnisse dokumentieren; unbekannte Befehle, fehlende Voraussetzungen und nicht ausgeführte Prüfungen ausdrücklich offen lassen. Keine parallele aktive Dokumentation im Template pflegen. Fehlende Einrichtung oder Befugnisse gemäß den bestehenden Freigabegrenzen behandeln.

Stack, Zielplattform, Paketmanager, Versionen, geprüfte Kommandos, generierte/ausgeschlossene Verzeichnisse und technische Berechtigungsgrenzen in `docs/setup.md` dokumentieren. Offene Werte kennzeichnen. Dokumentation schlank beginnen; relevante Optimierungen früh begründen, ohne unnötige Grundsatzdiskussionen.

## Dokumentationsstruktur

Dateien erst anlegen, wenn konkreter Inhalt vorliegt. Bestehende Konventionen bevorzugen:

```text
AGENTS.md                 # Verbindlicher Kern und Wegweiser
CLAUDE.md                 # Import; nur Claude-spezifische Ergänzungen
PROGRESS.md               # Aktueller Übergabesnapshot
.gitignore                # Konservative Basis; projektspezifisch ergänzen
README.md                 # Projektzweck und Einstieg
.claude/settings.json     # Grundabsicherung für Claude Code
.github/workflows/        # CI ruft scripts/check auf
scripts/check             # Gemeinsamer Prüfeinstieg

docs/
  setup.md                # Stack, Versionen, Setup und Prüfkommandos
  setup.md.template       # Ausfüllhilfe; kein verifiziertes Setup
  architecture.md         # Module, Datenflüsse und Grenzen
  README.md               # Optionaler Dokumentationsindex
  roadmap.md              # Optionale Meilensteine mit Fertig-Kriterien
  integration.md          # Eingriffe in Drittcode oder externe Kernsysteme
  decisions/              # Langlebige Architekturentscheidungen
  performance/            # Spikes und reproduzierbare Messungen
  agent/
    bootstrap.md          # Projektstart, Kaltstart und Struktur
    handover.md           # Geprüfter Zustand, PROGRESS-Blöcke und Kurzmodus
    workflows.md          # Auswahl, Bestandsreviews, Spikes und Parallelität
    tools.md              # Graphify-/Ponytail-Profil und Fallbacks
```
