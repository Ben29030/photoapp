# Tool-Profil: Graphify und Ponytail

Dieses Detailverfahren ergänzt `AGENTS.md`. Vor Einrichtung, Änderung oder Anwendung den aufgabenrelevanten Teil und die versionspassenden Skill-Anweisungen lesen. Die Kernregeln bleiben verbindlich.

Werkzeugunabhängig gelten: betroffenen Code und Auswirkungen verstehen, vorhandene Lösungen prüfen und wesentliche Änderungen angemessen reviewen. Graphify und Ponytail sind das bevorzugte Standardprofil, keine Pflicht für jedes Arbeitspaket. Abweichungen aufgabenbezogen begründen.

Vorhandene Installationen wiederverwenden. Bei Bedarf Einrichtung und Bedienung anhand der offiziellen Repositories, des versionspassenden Skills und der unterstützten Host-Integration ermitteln:

- Graphify: https://github.com/Graphify-Labs/graphify — Paketname `graphifyy` mit zwei `y`, CLI-Befehl `graphify`.
- Ponytail: https://github.com/DietrichGebert/ponytail.

Vor Anwendung die zur Integration gehörenden Skill-Anweisungen und erforderlichen Referenzen lesen. Skills erweitern keine Freigaben: insbesondere Installation, Updates, Hooks und Datenübertragungen an den Abschnitten 2 und 6 der `AGENTS.md` prüfen. Bestehende Projektregeln weder überschreiben noch ungeprüft um generierte Anweisungsblöcke ergänzen.

Version beziehungsweise Commit, Host, Integrationsart, Quelle der geladenen Anweisungen, Konfiguration und tatsächliche Funktionsprüfung in `docs/setup.md` festhalten. Versionen fixieren oder den exakten Stand dokumentieren; keine ungeprüften automatischen Updates.

## 1. Graphify: Einsatz und Verifikationsgrenzen

Bei Struktur- und Auswirkungsanalysen bevorzugt den passenden vorhandenen Graphen verwenden. Abfrageverfahren, Aktualisierung und Graph-Metadaten nach dem versionspassenden Skill beziehungsweise den verfügbaren MCP-Anweisungen handhaben.

Zusätzlich gelten die Projektgrenzen:

- Repository, Graph und relevanten Code-Stand abgleichen; bekannte Abdeckungs- oder Aktualitätslücken berücksichtigen. Bei CLI und MCP den primären Abfrageweg samt Graphbezug in `docs/setup.md` festhalten.
- Änderungsrelevante Aussagen am Quellcode und durch geeignete Prüfungen verifizieren. Fehlende Graphbeziehungen beweisen keine fehlenden Abhängigkeiten.
- Scanumfang, sensible Ausschlüsse und Umgang mit generierten Artefakten gemäß `AGENTS.md`, Abschnitt 6 festlegen.
- Lokale Analyse bevorzugen. Backend und Datenfluss vor semantischer oder externer Verarbeitung prüfen; erforderliche Freigaben einholen. API-Keys oder automatische Backend-Erkennung sind keine Anbieterfreigabe.

## 2. Ponytail: Einsatz und Review-Abnahme

Ponytail bei Implementierung und Vereinfachung nach dem geladenen Skill anwenden. Vor Abschluss wesentlicher Änderungen ein gezieltes Ponytail-Review durchführen, sofern die Host-Integration dies unterstützt. Prüfziel und Code-Stand benennen; Befunde bewerten, beheben oder als offen dokumentieren. Ein projektweiter Audit benötigt einen eigenen Prüfumfang nach `docs/agent/workflows.md`, Abschnitt „Reevaluierung und Bestandsqualität“, Unterabschnitt „Vorgehen und projektweite Reviews“.

Ein Skill-Review ist kein unabhängiger Qualitätsnachweis und ersetzt keine Pflichtprüfungen oder Freigaben. Geladene Regeln, tatsächlich ausgeführte Reviews und manuelle Prüfungen im Nachweis unterscheiden.

## 3. Nichtverfügbarkeit und Fallback

Ursache und Aufgabenbedarf prüfen. Nur bei konkretem Nutzen eine begrenzte, sichere Einrichtung oder Fehlerbehebung innerhalb der Freigaben versuchen. Keine Endlosschleifen oder unverifizierten Ersatzpakete; dokumentierte Einschränkungen erst bei geänderten Voraussetzungen erneut untersuchen.

Bei zwingender Aufgabenabhängigkeit oder nicht ausreichend begrenzbarem Risiko stoppen und nachfragen. Sonst mit gezielter Quellcodeanalyse und manuellem Review nach den Projektregeln fortfahren. Fehlendes Werkzeug, Alternative und relevante Einschränkung in der Übergabe nennen; keinen Skill-Lauf behaupten.
