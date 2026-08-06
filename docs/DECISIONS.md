# Entscheidungen

Stand: 2026-08-06

Diese Datei sammelt Projektentscheidungen, damit ausprobierte Designs,
Architekturideen und fachliche Richtungen spaeter nachvollziehbar bleiben.

## 2026-08-06: Mobile-first bleibt fuehrend

Die App wird zuerst fuer Android/iOS gedacht. Web ist aktuell vor allem fuer
Entwicklung, Debugging und Chrome-Tests wichtig.

Konsequenz:

- kompakte Eingaben priorisieren
- keine Desktop-Dashboard-Optimierung vor dem MVP
- Chrome-Tests duerfen UI-Breite simulieren, aber mobile Bedienbarkeit bleibt
  wichtiger

## 2026-08-06: Betraege bleiben Integer in Cent

Betraege werden intern als `amountCent` gespeichert.

Konsequenz:

- keine Fliesskommawerte fuer Geldlogik
- Eingaben wie `12,50` muessen sauber geparst werden
- Ausgaben werden formatiert angezeigt

## 2026-08-06: Firestore ist zuerst Quelle der Wahrheit

Cloud Firestore traegt den aktuellen MVP. SQLite ist angelegt, aber Offline-Sync
ist ein spaeterer Block.

Konsequenz:

- keine halbe Offline-Sync-Logik in aktuelle Feature-Commits mischen
- lokale Services erst aktiv ausbauen, wenn Offline-Sync geplant wird

## 2026-08-06: Tests brauchen ersetzbare Abhaengigkeiten

Direkte Firebase-Singletons erschweren Widget-Tests.

Konsequenz:

- neue Widgets und Screens sollen Repositories injizierbar halten
- pure Fachlogik soll moeglichst ohne Firebase testbar sein
- der alte Counter-Test wird nicht weiter gepflegt

## 2026-08-06: Eingabe ist der Start der App

Nach erfolgreichem AuthGate startet die App direkt im Eingabe-Modus.
Die MVP-Navigation besteht aus vier Tabs: Eingabe, Auswertung, Verlauf und
Settings.

Konsequenz:

- neue Buchungen werden zuerst als Vollbildformular erfasst
- Auswertung und bearbeitbarer Verlauf bleiben getrennte Tabs
- Settings traegt Konto, Haushalt und Abmelden
- Einkaufslisten, To-do-Listen und Homescreen-Widget werden spaetere Feature-
  Bloecke

## 2026-08-06: Listen sind Haushaltsdaten

Einkaufslisten und To-do-Listen werden als geteilte Haushaltsdaten gespeichert.
Der erste gemeinsame Speicherblock nutzt `shared_list_items` unterhalb des
jeweiligen Haushalts.

Konsequenz:

- alle Haushaltsmitglieder sehen dieselben Listenpunkte
- Einkaufslisten und To-dos koennen ein gemeinsames Repository verwenden
- Loeschen, Sortierung, Historie und Offline-Sync bleiben spaetere Ausbauten
