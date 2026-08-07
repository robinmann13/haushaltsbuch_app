# Projektumfang Haushaltsbuch

Stand: 2026-08-06

## Hauptziel

Die App ist zuerst eine mobile Anwendung zur schnellen Erfassung privater
Haushaltsausgaben. Der wichtigste Ablauf bleibt bewusst kurz:

App oeffnen, neue Ausgabe erfassen, Betrag eingeben, Kategorie waehlen, Person
uebernehmen oder anpassen, Datum pruefen, optional eine Notiz setzen und
speichern.

## MVP-Ziele

- schnelle Erfassung privater Haushaltsausgaben
- monatliche Auswertung
- Auswertung je Kategorie
- Zuordnung zu einer Person
- mehrere Nutzer innerhalb eines Haushalts
- Buchungen bearbeiten und loeschen

Einnahmen koennen technisch erfasst werden, stehen aber nicht im Mittelpunkt des
ersten MVP.

## Aktueller Funktionsstand

| Bereich | Stand |
| --- | --- |
| Login und Registrierung | vorhanden |
| Haushalt/Membership | vorhanden, privater Haushalt wird automatisch erstellt |
| Ausgabe erfassen | als Start-Tab vorhanden |
| Verlauf anzeigen | als eigener Tab vorhanden |
| Eintrag bearbeiten/loeschen | vorhanden |
| Monatsfilter | vorhanden |
| Monatsausgaben | im Auswertungs-Tab vorhanden |
| Jahresausgaben | im Auswertungs-Tab vorhanden |
| Ausgaben je Kategorie | vorhanden |
| App-Navigation mit mehreren Screens | vorhanden |
| Einkaufslisten | gespeichert/geteilt, Mengen, sortieren, abhaken, ausblenden und loeschen |
| To-do-Listen | gespeichert/geteilt, sortieren, abhaken, ausblenden und loeschen |
| Fixkosten | geplant |
| Urlaube | geplant |
| Offline-Sync | spaeter |

## Zielplattformen

- Android und iOS sind die Zielplattformen.
- Web wird aktuell hauptsaechlich fuer Entwicklung, Debugging und Browser-Tests
  verwendet.
- Die Gestaltung ist mobile-first.

## Technische Struktur

- Flutter Frontend
- Firebase Authentication
- Cloud Firestore
- SQLite-Grundlage fuer spaetere lokale Offline-Daten
- Betraege werden technisch als Integer in Cent gespeichert

## Fachliche Datenstruktur

### households

- id
- name
- createdAt
- aktiv

### users

- id
- name
- email
- aktiv

### entries

- id
- householdId
- userId
- type
- datum
- kategorie
- person
- amountCent
- notiz
- yearMonth
- createdAt
- updatedAt

### fixed_costs

- id
- householdId
- bezeichnung
- amountCent
- kategorie
- person
- intervall
- startMonat
- aktiv
- createdAt
- updatedAt

### vacations

- id
- householdId
- name
- startDatum
- endDatum
- aktiv
- createdAt
- updatedAt

### vacation_entries

- id
- householdId
- vacationId
- datum
- kategorie
- person
- amountCent
- notiz
- yearMonth
- createdAt
- updatedAt

### shared_list_items

- id
- householdId
- type
- group
- topic
- title
- quantity
- isDone
- sortOrder
- createdAt
- updatedAt

## Optionale spaetere Zusammenfassungen

### monthly_summaries

- yearMonth
- eintraegeGesamt
- fixkostenGesamt
- urlaubGesamt
- gesamt
- proKategorie
- updatedAt

### yearly_summaries

- year
- eintraegeGesamt
- fixkostenGesamt
- urlaubGesamt
- gesamt
- proKategorie
- updatedAt

## Lokale Sync-Felder fuer spaeter

- syncStatus
- lastSyncedAt

## Aktuelle MVP-Screens

- Eingabe
- Auswertung
- Verlauf
- Listen
- Settings

## Langfristig geplante Screens

- Fixkosten
- Urlaube

Diese Screens sind die langfristige Zielstruktur. Sie muessen nicht alle sofort
implementiert werden.

## Nicht im aktuellen Fokus

- perfektes Desktop-Layout
- vollstaendige Offline-Synchronisation
- CSV-/Excel-Export
- Notizen an Listenpunkten
- komplexe Rechteverwaltung fuer Haushalte
