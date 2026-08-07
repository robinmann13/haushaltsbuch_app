# Roadmap

Stand: 2026-08-06

Diese Roadmap ist der Arbeitskompass. Sie soll verhindern, dass neue Features,
Design-Ideen und technische Umbauten durcheinanderlaufen.

## Arbeitsregel

Immer nur einen fachlichen Block aktiv bearbeiten. Ein Block ist fertig, wenn:

- der Code laeuft
- relevante Tests oder manuelle Checks dokumentiert sind
- die Doku bei Bedarf aktualisiert ist
- der Stand in einem sinnvollen Commit steckt

## Milestone 0: Projektsteuerung stabilisieren

Status: aktiv

Ziel: Das Projekt bekommt klare Doku, nachvollziehbare Git-Schritte und einen
Testplan.

Ergebnis:

- README beschreibt den echten Projektstand
- Scope, Roadmap, Testplan, Entscheidungen und Git-Workflow liegen in `docs/`
- aktueller Teststatus ist dokumentiert
- Doku-Stand ist separat committet

## Milestone 1: Buchungs-MVP haerten

Status: naechster Feature-Block

Ziel: Die aktuell offenen Buchungsanpassungen sauber abschliessen.

Umfang:

- Person pro Buchung speichern und anzeigen
- Kategorien final fuer den ersten MVP pruefen
- Notizvorschlaege pro Kategorie pruefen
- Monatsausgaben und Kategorieauswertung pruefen
- Kategorie-Filter im Verlauf pruefen
- leere, vorbereitete Dateien nicht weiter aufblasen

Akzeptanz:

- neue Ausgabe kann gespeichert werden
- gespeicherte Ausgabe ist im richtigen Monat sichtbar
- Bearbeiten aktualisiert Betrag, Kategorie, Person, Datum und Notiz
- Loeschen entfernt den Eintrag
- Kategorieauswertung stimmt fuer mindestens drei Beispielbuchungen

## Milestone 2: Testbasis aufbauen

Status: Baseline umgesetzt, weiterer Ausbau geplant

Ziel: Manuelle Tests werden in wiederholbare Tests ueberfuehrt.

Umfang:

- veralteten Counter-Test ersetzen: erledigt
- pure Logik fuer Betrag, Datum, Monat, Summary und Kategorien testbar machen:
  gestartet
- Firebase-Abhaengigkeiten im Widget-Test durch Fakes/Injections umgehen:
  gestartet fuer Login und Buchungsdialog
- Chrome-Testlauf fuer erste Test-Baseline herstellen: erledigt
- Monatszusammenfassung und Kategorie-Filter als pure Logik testen: erledigt

Akzeptanz:

- `flutter test` laeuft gruen: erledigt
- `flutter test -d chrome` laeuft fuer Unit-, Login- und Dialog-Widget-Baseline
  gruen: erledigt
- Kategorie-Summen, Monatsfilter und Kategorie-Filter sind getestet: erledigt
- Home-Screen zeigt Summary, Liste und Kategorie-Filter mit Fake-Daten:
  erledigt
- AuthGate-Startpfade fuer Login, Home und Household-Fehler sind getestet:
  erledigt
- Buchungsdialog validiert Betrag/Datum und speichert Einnahmen: erledigt
- Home-Screen Lade-, Leer- und Fehlerzustaende sind getestet: erledigt
- Home-Screen Loeschbestaetigung und Delete-Aufruf sind getestet: erledigt
- Home-Screen Bearbeiten aus der Liste ist getestet: erledigt
- manuelle Checkliste bleibt als Backup dokumentiert

## Milestone 3: App-Struktur und Navigation ordnen

Status: gestartet

Ziel: Der Home-Screen wird kleiner, und vorbereitete Screens werden sinnvoll
angebunden oder bewusst zurueckgestellt.

Umfang:

- Monatszusammenfassung und Transaktionszeile aus dem Home-Screen herausziehen:
  erledigt
- App-Shell fuer zentrale Navigation definieren: erledigt
- App-Shell mit AuthGate/Home verbinden: erledigt
- Platzhalterverhalten fuer noch nicht verbundene Tabs festlegen: erledigt
- finale MVP-Tabs Eingabe, Auswertung, Verlauf und Settings definieren:
  erledigt
- Eingabe als Start-Tab anbinden: erledigt
- Auswertung mit Monat und Jahr anbinden: erledigt
- Verlauf mit Bearbeiten und Loeschen anbinden: erledigt
- Verlauf mit Monatssummen und Typ-Filter verbessern: erledigt
- Listen-Tab fuer Einkauf und To-do vorbereiten: erledigt
- To-do-Listen mit gemeinsamen/personenbezogenen Listen, Oberthemen,
  Unteraufgaben und Abhaken lokal vorbereiten: erledigt
- Einkaufslisten und To-do-Listen als geteilte Haushaltsdaten speichern:
  erledigt
- Listenpunkte loeschen und erledigte Punkte ausblenden: erledigt
- Listenpunkte per Drag-and-drop sortieren: erledigt
- Mengen bei Einkaufsartikeln speichern und anzeigen: erledigt
- Settings-Grundlage mit Konto, Haushalt und Abmelden anbinden: erledigt
- wiederverwendbare Eingabewidgets nur dann bauen, wenn sie direkt gebraucht
  werden: gestartet

## Milestone 4: Fixkosten

Status: geplant

Ziel: Wiederkehrende Kosten erfassen und in Monatsuebersichten beruecksichtigen.

## Milestone 5: Urlaube

Status: geplant

Ziel: Urlaubsausgaben getrennt erfassen und auswerten.

## Spaeter

- Jahresuebersicht
- CSV-/Excel-Export
- Offline-Sync
- gemeinsame Haushaltsorganisation
- Einkaufslisten um Notizen erweitern
