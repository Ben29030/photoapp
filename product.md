# Produktbrief: Natural Camera für iPhone

Status: Entwurf für einen Machbarkeitsprototyp  
Referenzgerät: iPhone 16e, rückseitige 1×-Fusion-Hauptkamera  
Zielgruppe dieses Dokuments: Entwickler und Coding-Agenten im Projekt

## 1. Produktidee

Eine iPhone-Kamera-App, die nach einem Auslösen direkt ein natürlich entwickeltes Foto als HEIF oder JPEG liefert. Der bevorzugte Ausgangspunkt ist natives Bayer RAW. Die App soll nicht bloß einen Filter über ein fertiges Apple-Foto legen, sondern Farben, Tonwerte, Rauschminderung und Schärfung bei der eigenen Entwicklung bewusst steuern. Original-DNGs sollen auf Wunsch erhalten bleiben.

Ästhetische Referenzen: der Hasselblad-Master-Modus auf dem OnePlus Open und Halide Process Zero. Sie sind Vergleichspunkte, keine Forderung nach einer identischen Wiedergabe. Ziel sind glaubwürdige Hauttöne, zurückhaltende Sättigung, sanfte Übergänge in hellen Bereichen, Schatten mit Tiefe und sichtbare Textur ohne auffällige Schärfung. Ein wenig sichtbares Rauschen ist akzeptabel, wenn aggressive Glättung sonst Details zerstört.

Die App soll drei Fragen getrennt beantworten:

1. Können wir aus einem 12-MP-Bayer-RAW verlässlich ein fertiges Foto mit eigenem Look erzeugen?
2. Können wir mit einem Auslöser mehrere unterschiedlich belichtete RAWs für einen eigenen HDR-Modus aufnehmen?
3. Können wir den Look eines eigenen RAWs mit feinen Details aus einem verarbeiteten 48-MP-Foto verbinden und sinnvoll in 24 MP ausgeben?

## 2. Aufnahmemodi und Grenzen

| Modus | Eingänge | Gewünschte Ausgabe | Priorität |
|---|---|---|---|
| Natural 12 | Ein natives Bayer-RAW der 1×-Kamera, erwartete Auflösung 12 MP | HEIF, optional JPEG und Original-DNG | P0: Kernfunktion |
| Natural HDR | Drei native Bayer-RAWs mit unterschiedlichen Belichtungen, ein Auslöser | Zusammengeführtes Foto, ca. 12 MP bei voller Bildfläche; optional alle drei DNGs | P1: Machbarkeit und Bildqualität |
| Natural Detail 24 | Ein selbst entwickeltes 12-MP-RAW und ein verarbeitetes 48-MP-Foto desselben Motivs | Eigene Fusion mit ca. 24 MP; Originale optional als Testartefakte | P2: Experiment |
| Vergleich | Verarbeitetes Apple-Foto mit angefragten 24 oder 48 MP; optional ein 48-MP-Foto auf 24 MP skaliert | Kontrollbilder für die Beurteilung; kein Natural-Modus | Diagnose |

Das iPhone 16e besitzt einen 48-MP-Sensor, bietet aber kein Apple ProRAW. Für diesen Prototyp gehen wir von 12 MP bei nativem Bayer RAW aus. Verarbeitete 24/48-MP-Bilder und native RAW-Bilder sind unterschiedliche Aufnahmepfade. Die App darf Auflösung und Format nicht aus dem Sensordatenblatt ableiten. Sie muss die tatsächlich gelieferte Größe und das Format prüfen. Ein auf 24 MP hochskaliertes RAW ist ein Vergleichsbild, kein Detailgewinn und kein erfolgreicher Detailmodus.

„Ohne Apples Standardaufbereitung“ bedeutet hier: keine fertig gerenderte Apple-Aufnahme als Grundlage von Natural 12 und Natural HDR. Öffentliche Apple-Frameworks zur Aufnahme, RAW-Entwicklung und zum Export sind ausdrücklich erwünscht. Natural Detail 24 ist als hybrider Modus gekennzeichnet: Der 48-MP-Eingang enthält Apple-Verarbeitung und kann auch deren Schärfungsartefakte mitbringen. Keine Pixelidentität mit der Photonic Engine versprechen.

## 3. P0 – Einzel-RAW und eigener Look

- Erst einen kleinen Render-Test mit vorhandenen Bayer-DNGs vom Zielgerät bauen. Dasselbe DNG mit unterschiedlichen Einstellungen entwickeln, damit sich Look-Änderungen unabhängig von der Aufnahme beurteilen lassen. Falls keine geeigneten DNGs vorhanden sind, zuerst einen minimalen Capture- und DNG-Speicherpfad anbinden.
- Aufnahme mit `AVFoundation` und `AVCapturePhotoOutput`. Die rückseitige 1×-Kamera explizit auswählen. Ein Bayer-Format aus `availableRawPhotoPixelFormatTypes` auswählen und das gelieferte Ergebnis prüfen. Kein stiller Fallback auf Apple ProRAW, JPEG oder HEIF.
- DNG mit `CIRAWFilter` entwickeln. Weißabgleich, Belichtung, Tonkurve, Sättigung, Rauschminderung und Schärfung in einem versionierten Preset bündeln, statt den Look in der UI oder in Exportoptionen zu verteilen. Erst ein festes Natural-Preset; keine Regler nötig.
- Über `CIContext` als HEIF (Standard) oder JPEG (Option) exportieren. Für den ersten Prototyp normale SDR-Ausgabe mit explizitem Ausgabefarbraum, z. B. sRGB. Orientierung korrekt erhalten oder normalisieren. Das optionale Original-DNG unverändert speichern.
- SwiftUI-Oberfläche: normaler Live-Sucher, Auslöser, Verarbeitungsstatus und Vorschau **des fertigen Exports**. Der Sucher muss den Look anfangs nicht simulieren. Kameraerlaubnis sauber anfragen; Speichern in Fotos optional, zunächst reichen Vorschau und lokaler Export bzw. Teilen.

Abnahme: Auf dem 16e liefert ein Auslösen ein gültiges Bayer-DNG und ein daraus entwickeltes, korrekt ausgerichtetes HEIF; JPEG-Export ist wählbar. Die Diagnose zeigt die tatsächlichen Eingangs- und Ausgangsmaße. Dieselbe DNG-Datei lässt sich erneut mit demselben Preset entwickeln. RAW- und Exportfehler werden sichtbar gemeldet.

## 4. P1 – Eigene HDR-Belichtungsreihe

### Aufnahme prüfen

- Nach Einrichtung der Session `maxBracketedCapturePhotoCount` der aktiven Konfiguration abfragen. Ist Bayer RAW verfügbar und der Wert mindestens `3`, mit `AVCapturePhotoBracketSettings` und `processedFormat: nil` eine reine RAW-Reihe in **einem** `capturePhoto`-Aufruf anfordern.
- Mit −2, 0 und +2 EV relativ zur Automatik starten. Ein Tastendruck soll drei nacheinander belichtete Aufnahmen liefern, nicht drei Bearbeitungen eines Bildes. Später optional eine manuelle Reihe mit fester ISO und unterschiedlichen Belichtungszeiten testen.
- Die Ergebnisse einer Anfrage zuordnen, RAW-Typ und Pixelmaße prüfen und Belichtungszeit/ISO sowie angefragte EV-Stufe festhalten, soweit verfügbar. Erwartete und gelieferte Anzahl protokollieren; nicht auf die Reihenfolge der Rückrufe vertrauen.
- Falls drei RAWs in dieser Konfiguration nicht unterstützt werden oder die Serie unvollständig ist: Modus als nicht verfügbar bzw. Aufnahme als fehlgeschlagen anzeigen. Mehrere Einzelanfragen sind ein separat gekennzeichneter Test, kein Nachweis für eine native Dreierreihe.

### Fusion und Ausgabe

- Drei Aufnahmen konsistent entwickeln und auf die mittlere Belichtung ausrichten. Vor der finalen Tonkurve in einem gemeinsamen linearen Arbeitsfarbraum zusammenführen und die unterschiedlichen Belichtungen berücksichtigen.
- Für helle Bereiche die kürzere Belichtung verwenden, für Schatten die längere, für stabile Mitteltöne die normale. Gesättigte oder schlecht ausgerichtete Bereiche von der Fusion ausschließen. Bei Bewegung zunächst lokal auf die mittlere Aufnahme zurückfallen; bei insgesamt unbrauchbarer Ausrichtung die Einzelfassung anzeigen und als Fallback kennzeichnen.
- Danach Natural-Preset und SDR-Tonwertabbildung anwenden. „HDR“ bezeichnet hier den gewonnenen Szenendynamikumfang; HDR-Display-Ausgabe ist kein MVP-Ziel. HEIF/JPEG exportieren, optional die drei unveränderten DNGs aufbewahren.

Abnahme: Ein Auslöser liefert auf dem Zielgerät drei getrennte DNGs mit nachweisbar unterschiedlichen Belichtungen. Bei einer statischen Gegenlichtszene zeigt die Fusion gegenüber dem mittleren RAW sichtbar mehr brauchbare Zeichnung in Lichtern und/oder Schatten. Ein Test mit Bewegung zeigt keine auffälligen Doppelkonturen oder fällt erkennbar auf die mittlere Belichtung zurück. Die Fusion wird nicht als Auflösungsgewinn beworben.

## 5. P2 – RAW-Look und 48-MP-Details als 24-MP-Hybrid

### Aufnahme prüfen

1. An der 1×-Kamera mit `AVCapturePhotoSettings(rawPixelFormatType:processedFormat:)` Bayer RAW und ein verarbeitetes Begleitfoto gemeinsam anfragen. Die höchste unterstützte passende `maxPhotoDimensions` konfigurieren. Nicht voraussetzen, dass die gemeinsame Anfrage ein 12-MP-DNG plus ein 48-MP-Foto ergibt: tatsächliche Maße beider Ergebnisse protokollieren. Eine gemeinsame Anfrage nicht mit identischem Aufnahmezeitpunkt gleichsetzen.
2. Falls die gemeinsame Anfrage kein 48-MP-Begleitbild liefert, getrennte, möglichst kurz aufeinanderfolgende Anfragen testen. Volle Bildfläche, gleiche Kamera und gleicher Bildausschnitt. Einen ersten Test mit unbewegtem Motiv und fixiertem Handy durchführen. Eingänge und Zeitabstand soweit verfügbar protokollieren.
3. Wenn kein verwertbares 48-MP-Bild vorliegt oder die Bilder sich nicht brauchbar ausrichten lassen: Experiment als nicht verfügbar anzeigen oder ausdrücklich zu Natural 12 zurückfallen. Verarbeitete Apple-24-MP-Fotos bleiben ein separater Vergleichspfad.

### Fusion testen

- RAW entwickeln; auf der Zielgröße liefert es Farbe sowie die großflächigen Helligkeits- und Kontrastverläufe. Als 4:3-Zielgröße ohne relevanten Beschnitt kann z. B. 5656 × 4242 dienen. Den gemeinsamen gültigen Bildbereich und etwaigen Beschnitt dokumentieren; Bild nicht verzerren.
- Das 48-MP-Foto geometrisch zur RAW-Basis ausrichten (z. B. Vision-Bildregistrierung). Orientierung, Bildausschnitt und Farb-/Helligkeitsraum vor dem Vergleich harmonisieren. Hochwertig auf die gemeinsame Zielgröße skalieren; etwa mit Lanczos. Bei Perspektiv- oder Bewegungsabweichungen liefert eine globale Ausrichtung allein keine Garantie.
- Aus der Helligkeit des Apple-Bilds eine Detail-Ebene bilden, z. B. Helligkeitsbild minus weichgezeichnetes Helligkeitsbild. Nur diese zurückhaltend und lokal gewichtet in die RAW-Basis mischen. Keine Apple-Farben oder großflächigen Tonwerte übernehmen. In Bereichen mit Bewegung, schlechter Übereinstimmung oder überzogenen Kanten die Beimischung reduzieren oder unterbinden. Auf Halos, Schärfungsartefakte, Rauschen und Doppelkonturen prüfen.
- Testartefakte: RAW-Basis allein auf 24 MP, 48-MP-Apple-Foto allein auf 24 MP, Hybrid und – wenn verfügbar – Apples eigenes verarbeitetes 24-MP-Foto. Ausgabeformat und Kompressionsqualität beim Vergleich einheitlich halten. Pixelmaße und tatsächliche Dateigrößen notieren.

Abnahme: Auflösung und Herkunft beider Eingänge sind belegt. Der Hybrid zeigt bei statischen Testmotiven in derselben 24-MP-Ansicht sichtbar feinere Textur als das lediglich skalierte RAW, ohne den bevorzugten RAW-Look zu verlieren oder auffällige Artefakte hinzuzufügen. Wenn das nicht reproduzierbar gelingt, bleibt der Modus experimentell oder deaktiviert; Natural 12 bleibt nutzbar.

## 6. Aufbau und Diagnose

- Aufnahme, Verarbeitung und Export trennen. Sinnvolle Bausteine: `CaptureService`, `CaptureCapabilities`, `RAWDeveloper`, `HDRMerger`, `DetailFusion`, `ImageExporter` und `CaptureDiagnostics`. SwiftUI ruft diese Bausteine auf und enthält nicht die Bildverarbeitungslogik.
- Entwicklungs- und Fusionspfade müssen offline mit gespeicherten Eingängen laufen können. Aufnahme und Verarbeitung dürfen die UI nicht blockieren. Render- und Exportfehler getrennt von Aufnahmefehlern erfassen.
- Je Testlauf festhalten: Gerätemodell und iOS-Version, Kamera, angefragter Modus, aktive Konfiguration und `maxPhotoDimensions`, verfügbare Bayer-Formate, `maxBracketedCapturePhotoCount`, tatsächliche Dateitypen und Pixelmaße, Belichtungsdaten soweit verfügbar, Laufzeit, Dateigrößen, Fallback und Grund. Nicht gemessene Fähigkeiten als „nicht verifiziert“ kennzeichnen. Simulator-Tests ersetzen keine Aufnahmeprüfung am Gerät.
- Als Code-Startpunkt Apples Beispiele zur RAW- und Reihenaufnahme nutzen. `scodes73/rawPipeline` und `danwood/CapturingPhotos` sind Lesereferenzen für iOS-Aufnahme/Sucher; `c52e/filcamera` ist eine Architekturreferenz für die Trennung von Sucher und endgültiger Entwicklung. Erster Prototyp ohne Drittanbieter-RAW-Decoder und ohne Portierung einer Desktop- oder Android-Pipeline. Fremdcode und Profile nur nach Lizenzprüfung übernehmen.

## 7. Testplan und Reihenfolge für den Coding-Agenten

1. Bestehendes Repository prüfen und vorhandene Strukturen respektieren. Falls noch kein App-Gerüst vorhanden ist, eine minimale SwiftUI-App anlegen. Beginne mit P0, nicht mit allen Modi auf einmal.
2. Möglichst früh den Gerätecheck für Bayer RAW, Dreierreihe und RAW+48-MP-Paar ausführen oder die Diagnose dafür bereitstellen. Fehlende Messwerte offen lassen, statt Geräteunterstützung aus erfolgreichem Kompilieren abzuleiten.
3. Natural 12 mit DNG-Testset und echter Aufnahme fertigstellen. Testmotive: Hauttöne bei Tages- und Kunstlicht, Gegenlicht mit Himmel oder Fenster, dunkler Innenraum, feine Textur wie Stoff, Laub oder Fassade. Standardfoto und eigener Export in gleicher Ansicht vergleichen.
4. HDR zuerst an statischen Szenen testen, dann mit bewegten Menschen oder Blättern und aus der Hand. Detailfusion erst offline an statischen Bildpaaren, danach am Gerät mit automatisierter Aufnahme testen.
5. Nach jeder Stufe in `test-results.md` dokumentieren: verifiziert, nicht unterstützt oder noch nicht getestet; verwendete Konfiguration, reproduzierbare Testschritte und beobachtete Bildqualität. Nur nachgewiesene Modi für die normale UI freigeben.

Nicht Teil des MVP: Cloud-Backend, Login, editorartige Oberfläche, manueller Profi-Sucher, weitere Objektive, Video, 48-MP-Bayer-RAW, HDR-Display-Export und eine vollständige Nachbildung von Apples Kamera-Pipeline. „Cloud Code“ ist hier die Entwicklungsumgebung, kein Laufzeitbestandteil der App.
