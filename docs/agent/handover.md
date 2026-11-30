# Übergabe und Nachweis

Dieses Detailverfahren ergänzt `AGENTS.md`, Abschnitte 4 und 5. Die dortigen Freigabe-, Sicherheits- und Abschlussgrenzen gelten unverändert.

## Geprüfter Zustand

Bei sauberem Arbeitsbaum genügt der Commit als Codebezug. Bei uncommitteten Änderungen zusätzlich Basis-Commit, Zustand des Arbeitsbaums und geprüften Änderungsumfang festhalten; nachträgliche Änderungen ausdrücklich nennen. Betroffene Prüfungen nach prüfrelevanten Änderungen erneut ausführen. Ein Diff-Hash oder anderer Snapshot-Bezug ist bei Bedarf möglich, aber keine allgemeine Pflicht. Der eigene Dokumentationscommit muss nicht zirkulär referenziert werden.

## Zusätzliche Blöcke in `PROGRESS.md`

Zusätzliche Blöcke nur bei tatsächlichem Bedarf führen: aktive Blocker/Risiken, geltende Freigaben, genehmigte Prüfausnahmen, ausdrückliche fachliche Nutzerabnahmen, Reevaluierungen oder parallele Arbeit. Relevante Angaben dürfen nicht durch das Weglassen eines Blocks verschwinden; Umfang und Nachweisregeln bleiben unverändert. Prüfmatrizen nur verwenden, wenn mehrere Prüfungen oder geprüfte Stände eine Tabelle sinnvoll machen. Keine leeren Detailblöcke vorsorglich ausfüllen.

## Kurzmodus für kleine, risikoarme Aufgaben

Bei kleinen, risikoarmen Änderungen genügt eine kurze Aktualisierung von Ergebnis, Verifikation einschließlich relevantem Codebezug/Prüflücken und nächstem Schritt. Bestehende gültige Metadaten nicht wiederholen; Ziel/Scope oder Status nur bei Änderung anpassen. Tabellen, ausführliche Planungen und neue Setup-Dokumentation sind dafür nicht pauschal erforderlich.

Der Kurzmodus reduziert ausschließlich den Dokumentationsaufwand. Akzeptanzkriterien, Pflichtprüfungen, Freigabegrenzen und Abschlussregeln gelten weiter. Risiko nach Auswirkung bewerten, nicht nach Zeilenzahl. Erforderliche Ausnahmen und Freigaben vollständig dokumentieren. Bei unklarer Tragweite keinen Kurzmodus verwenden.
