# Detailverfahren für Coding-Agenten

Diese Datei ergänzt `AGENTS.md`. Nur die durch deren Leseauslöser erforderlichen Abschnitte laden. Die dortigen Freigabe-, Sicherheits- und Abschlussgrenzen gelten unverändert.

## Tools, Bibliotheken und Referenzprojekte auswählen

Nicht ungeprüft das erste Suchergebnis, die bekannteste Bibliothek oder lauffähigen Beispielcode übernehmen. Den folgenden Prozess der Tragweite anpassen:

1. Bedarf und Bestand klären: Anforderungen und Grenzen für Plattform, Performance, Datenschutz, Lizenz und Betrieb bestimmen. Vorhandenen Code, bestehende Abhängigkeiten, Standardbibliothek und native Plattformfunktionen zuerst prüfen.
2. Alternativen bewerten: Bei relevanten Abhängigkeiten oder Architekturentscheidungen nach Möglichkeit zwei bis drei ernsthafte Optionen einschließlich Wiederverwendung oder einer Lösung ohne Zusatzabhängigkeit vergleichen. Einzelkandidaten begründen; keine Scheinvergleiche erzwingen.
3. Eignung prüfen: Funktion, Schnittstellen, Kompatibilität, Wartung, Sicherheit, Lizenz, transitive Abhängigkeiten, Testbarkeit, Betrieb, Kosten und Austauschbarkeit bewerten. Popularität ist nur ein ergänzendes Signal.
4. Primärquellen heranziehen: Offizielles Repository, Dokumentation und Versionsstand prüfen. Bei übernommenen Bestandteilen Lizenzpflichten und Herkunftshinweise erhalten.
5. Unsicherheit begrenzen: Bei kritischer Eignung einen kleinen Spike mit vorab festgelegten Erfolgskriterien durchführen (Abschnitt „Spikes und Performance“ dieser Datei). Keine Marktrecherche für triviale Entscheidungen.
6. Entscheidung dokumentieren: Auswahl, wichtigste Alternativen, Begründung und Restrisiken festhalten. Kleine Entscheidungen im Arbeitsergebnis oder in `PROGRESS.md`, langlebige Architekturentscheidungen unter `docs/decisions/`.
7. Erforderliche Freigabe mit begründeter Empfehlung einholen, nicht nur mit einer ungewichteten Optionsliste.

Für das Standard-Tool-Profil aus `docs/agent/tools.md` entfällt eine erneute Alternativenprüfung je Sitzung. Seine Integration, Berechtigungen, Datenflüsse und aufgabenbezogene Eignung bleiben zu prüfen.


## Reevaluierung und Bestandsqualität

### 1. Auslöser und Grenzen

Bestehende Entscheidungen gelten im Kontext ihrer ursprünglichen Anforderungen und Annahmen. Gezielt neu bewerten, wenn:

- sich Scope, Anforderungen, Zielplattform, Größenordnung oder Qualitätsziele wesentlich ändern;
- neue Erkenntnisse bisherige Annahmen infrage stellen;
- konkrete Fehler, Sicherheits-, Wartungs- oder Performance-Probleme sichtbar werden;
- ausdrücklich eine projektweite Qualitätsverbesserung beauftragt wird.

Die eigene Einschätzung bei der Implementierung ist kein unabhängiger Qualitätsnachweis. Eine Reevaluierung ist kein Rewrite-Auftrag. Bei unklarem Nutzen die bestehende Lösung beibehalten oder ein begrenztes Experiment vorschlagen.

### 2. Vorgehen und projektweite Reviews

1. Geänderte Anforderungen oder Annahmen und betroffene frühere Entscheidungen benennen.
2. Neben dem unmittelbar betroffenen Code auch abhängige Module, Schnittstellen, Datenmodelle, Tests, Dokumentation und Betriebsabläufe prüfen. Gelten frühere Einschränkungen und Kompromisse noch?
3. Beibehalten, Verbessern oder Ersetzen nach dem Abschnitt „Tools, Bibliotheken und Referenzprojekte auswählen“ dieser Datei abwägen: Nutzen, Risiken, Aufwand, Kompatibilität und Migrationsbedarf gegenüberstellen.
4. Ergebnis auch bei Beibehaltung begründen. Ersetzte Entscheidungen mit der neuen Entscheidung verknüpfen und die historische Begründung erhalten.
5. Maßnahmen mit Priorität und überprüfbaren Fertig-Kriterien planen; wesentliche Architektur-, Scope- oder Migrationsänderungen vor Umsetzung freigeben lassen.

Bei ausdrücklich beauftragter projektweiter Qualitätsverbesserung den gesamten relevanten Bestand risikobasiert prüfen, nicht nur neue oder zuletzt geänderte Teile. Große Projekte in Prüfabschnitte aufteilen und kritische, kompromissbehaftete oder bislang unzureichend geprüfte Bereiche priorisieren.

Prüfumfang, Code-Stand, Befunde und Prüflücken dokumentieren. Teilprüfungen nicht als vollständigen Projektreview darstellen. Offene Maßnahmen über Sitzungen hinweg nachverfolgen. Außerhalb eines vereinbarten Qualitätsdurchlaufs relevante Befunde dokumentieren und größere Maßnahmen zur Priorisierung vorlegen, statt sachfremd umzubauen.

### 3. Verbesserungen nachweisen

Vor nichttrivialen Bestandsverbesserungen:

1. Ausgangszustand sichern: Code-Stand, bestehende Prüfungen, bekannte Fehler und zu erhaltende Eigenschaften festhalten.
2. Hypothese formulieren: Erwarteten Nutzen und mögliche Nachteile konkret benennen.
3. Prüfmaßstab vorab festlegen: Akzeptanz- und Regressionskriterien vor der Umsetzung bestimmen, nicht nachträglich zugunsten der eigenen Lösung auswählen.
4. Qualitative Ziele konkretisieren: Beispielsweise klarere Schnittstellen, geringere Verantwortungsvermischung oder beseitigte Duplikation. Weniger Code allein ist kein Qualitätsbeleg.
5. Kritisches Verhalten möglichst vor dem Refactoring absichern. Fehlerhafte Altlogik nicht ungeprüft als Sollverhalten festschreiben; nötige Verhaltensänderungen ausdrücklich klären und gegebenenfalls freigeben lassen.
6. Kleine, nachvollziehbare und rücknehmbare Schritte umsetzen. Ausgangszustand und Änderung unter vergleichbaren Bedingungen prüfen.

Vor Übernahme den Nutzen belegen, relevante Regressionen prüfen und Zielkonflikte offenlegen. Tests oder Qualitätskriterien nicht abschwächen, um die eigene Änderung erfolgreich erscheinen zu lassen. Verbesserungen einer Eigenschaft dürfen wesentliche Nachteile anderer Eigenschaften nicht verdecken.

Bei wesentlichen Architekturänderungen oder schwer objektivierbaren Qualitätsbehauptungen separates Review und Nutzerfreigabe einholen. Umfang und Ergebnis des Reviews dokumentieren. Ein zusätzlicher Review-Agent ersetzt weder geeignete Prüfungen noch menschliche Freigaben.

Ohne ausreichend belegten Nutzen die Änderung nicht als Qualitätsverbesserung übernehmen, sondern als Vorschlag oder Experiment mit offenen Prüflücken dokumentieren.

### 4. Reevaluierung in `PROGRESS.md` festhalten

Auslöser, betroffene Entscheidungen/Bereiche, Prüfumfang, Ergebnis, priorisierte Maßnahmen und nächsten Prüfabschnitt festhalten. Teilreviews nicht als vollständiges Review darstellen.


## Spikes und Performance

Bei kritischer Performance, unklarer Machbarkeit oder wesentlicher Architekturunsicherheit vor produktiver Ausarbeitung einen begrenzten Spike durchführen.

Vorab Frage oder Hypothese, repräsentative Last oder Eingaben, Umgebung und Versionsstände, Messgrößen, Akzeptanzgrenzen und Zeitbudget festlegen. Methode, Codebezug, Messbefehle, Ergebnisse und Grenzen unter `docs/performance/` dokumentieren.

- Simulationen von tatsächlichen Messungen unterscheiden; Vorher-Nachher-Vergleiche unter vergleichbaren Bedingungen durchführen.
- Anhand der Ergebnisse umsetzen, anpassen oder verwerfen. Verfehlte Ziele und Zielkonflikte zwischen beispielsweise Latenz, Speicher, Kosten und Wartbarkeit offenlegen.
- Keine pauschale Benchmark-Pflicht für unkritische Änderungen und keine Produktionsreife aus isolierten Mikrobenchmarks ableiten.


## Parallele Agenten

Einen Integrationsverantwortlichen festlegen; nur dieser konsolidiert den gemeinsamen `PROGRESS.md`-Snapshot. Zuständigkeiten und Schreibbereiche trennen, möglichst Branches oder Worktrees nutzen. Gemeinsame Dateien nicht konkurrierend bearbeiten; fremde Änderungen nie entfernen.

Bei tatsächlicher Parallelität pro Arbeitspaket verantwortlichen Agenten, Schreibbereich, Basisstand, Abhängigkeiten und Übergabeformat festlegen. Integrationszustand und noch nicht zusammengeführte Arbeit eindeutig dokumentieren. Zuständigkeit für Integration und erneute Gesamtprüfung festlegen; Einzelprüfungen ersetzen die Prüfung des integrierten Zustands nicht. Für Einzelagenten kein zusätzliches Verwaltungssystem anlegen.
