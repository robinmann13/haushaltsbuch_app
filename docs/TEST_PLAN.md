# Testplan

Stand: 2026-08-06

## Aktueller Status

Chrome wird von Flutter erkannt:

```powershell
flutter devices
```

Die erste Test-Baseline ist hergestellt:

- der alte Flutter-Counter-Test wurde entfernt
- Geldlogik wird in `core/utils/money_utils.dart` getestet
- Monats- und Kategorie-Basics werden getestet
- Monatszusammenfassung und Kategorie-Filter werden getestet
- der Login-Screen wird mit einem Fake-Auth-Repository getestet
- der Buchungsdialog wird mit einem Fake-Entry-Repository getestet
- der Home-Screen wird mit einem Fake-Entry-Repository getestet
- AuthGate wird mit Fake-Auth- und Fake-Household-Repositories getestet
- die App-Shell wird als eigenes Navigations-Widget getestet
- die vier MVP-Tabs werden mit Fake-Daten getestet
- `flutter test` laeuft gruen
- Chrome-basierte Testlaeufe sind in der aktuellen Codex/Chrome-Umgebung noch
  nicht zuverlaessig automatisiert
- Erster Android-Handy-Test vom Nutzer bestaetigt: App-Start,
  Abmelden/Anmelden und persistente Ausgaben. Weitere Checks bleiben offen in
  [`docs/ANDROID_TEST_CHECKLIST.md`](ANDROID_TEST_CHECKLIST.md)

Der naechste Testausbau betrifft neue fachliche UI-Komponenten, sobald sie
ausgebaut werden. Fuer Refactors ohne Verhaltensaenderung reicht aktuell
`flutter analyze --no-pub` plus `flutter test`.

## Zielbild

Tests sollen in vier Stufen aufgebaut werden:

1. Unit-Tests fuer pure Logik
2. Widget-Tests mit Fakes statt echter Firebase-Verbindung
3. Browser-Smoke-Test auf Chrome
4. Android-Smoke-Test auf echtem Geraet

## Manuelle Checkliste fuer den aktuellen MVP

Diese Checks gelten, bis die automatisierten Tests stehen:

- App startet in Chrome.
- Login-Screen erscheint, wenn kein Nutzer angemeldet ist.
- Registrierung/Login fuehrt in den Haushalt.
- Neuer Eintrag kann mit Betrag, Kategorie, Person, Datum und optionaler Notiz
  gespeichert werden.
- Eintrag erscheint im richtigen Monat.
- Monatsausgaben zeigen die Summe der Ausgaben.
- Einnahmen werden separat im Saldo beruecksichtigt.
- Kategorieauswertung gruppiert Ausgaben korrekt.
- Kategorie-Filter zeigt nur passende Ausgaben.
- Bearbeiten aktualisiert Betrag, Kategorie, Person, Datum und Notiz.
- Loeschen entfernt den Eintrag nach Bestaetigung.

Die detaillierte Android-Checkliste steht in
[`docs/ANDROID_TEST_CHECKLIST.md`](ANDROID_TEST_CHECKLIST.md).

## Erste automatisierte Tests

### Unit

- Betrag `12,50` wird zu `1250` Cent: erledigt
- Betrag `12.5` wird zu `1250` Cent: erledigt
- ungueltiger Betrag wird abgelehnt: erledigt
- Datum erzeugt `yearMonth` im Format `YYYY-MM`: erledigt
- Kategorien werden passend zu Ausgabe/Einnahme geliefert: erledigt
- Notizvorschlaege werden passend zur Kategorie geliefert: erledigt
- Monatszusammenfassung berechnet Einnahmen, Ausgaben, Saldo und Kategorien:
  erledigt
- Monatsfilter zeigt nur den gewaehlten Monat und sortiert neueste zuerst:
  erledigt
- Kategorie-Filter zeigt nur Ausgaben der gewaehlten Kategorie: erledigt

### Widget

- Login-Screen zeigt Formularaktionen: erledigt
- Login-Screen uebergibt getrimmte E-Mail und Passwort: erledigt
- Login-Screen oeffnet Registrierung mit Fake-Repository: erledigt
- Buchungsdialog speichert neue Ausgabe mit Betrag, Person, Datum und Notiz:
  erledigt
- Buchungsdialog validiert leere Person: erledigt
- Buchungsdialog aktualisiert vorhandene Buchung: erledigt
- Home-Screen zeigt Monatsausgaben, Einnahmen, Saldo und Kategorien: erledigt
- Home-Screen filtert sichtbare Buchungen per Kategorieauswahl: erledigt
- Home-Screen zeigt Ladezustand: erledigt
- Home-Screen zeigt leeren Monat: erledigt
- Home-Screen zeigt Stream-Fehler: erledigt
- Home-Screen bestaetigt und loescht Buchungen aus der Liste: erledigt
- Home-Screen oeffnet Bearbeiten und aktualisiert Buchungen aus der Liste:
  erledigt
- Home-Screen zeigt die App-Shell-Navigation und Platzhalter fuer offene Tabs:
  ersetzt durch echte MVP-Tabs
- Home-Screen startet im Eingabe-Tab und speichert mit vorbelegter Person und
  Notiz: erledigt
- Eingabe-Tab setzt das Datum per Heute-Shortcut zurueck und ist nach dem
  Speichern wieder bereit fuer die naechste Buchung: erledigt
- Auswertung zeigt Monatskategorien und Jahresausgaben: erledigt
- Verlauf zeigt Buchungen und behaelt Bearbeiten/Loeschen: erledigt
- Verlauf zeigt Monatssummen und filtert Alle/Ausgaben/Einnahmen: erledigt
- Listen-Tab zeigt Einkaufsbereiche Supermarkt, Online Shopping und Drogerie
  sowie To-do-Listen Gemeinsam und pro Person: erledigt
- To-do-Listen legen Aufgaben unter Oberthemen an und koennen Aufgaben
  abhaken: erledigt
- Einkaufslisten legen geteilte Artikel an und koennen Artikel abhaken:
  erledigt
- Listenpunkte koennen geloescht und erledigte Punkte ausgeblendet werden:
  erledigt
- Einkaufslisten speichern Mengen und Listenpunkte koennen per Drag-and-drop
  sortiert werden: erledigt
- Listen-Tab verwendet ein injizierbares Shared-List-Repository statt direkte
  Firebase-Zugriffe im Widget-Test: erledigt
- AuthGate ohne Nutzer zeigt Login: erledigt
- Angemeldeter Nutzer mit Haushalt zeigt Home: erledigt
- AuthGate zeigt Household-Fehler mit Retry und Abmelden: erledigt
- App-Shell zeigt Titel, Inhalt und Navigationsziele: erledigt
- Buchungsdialog validiert leeren/ungueltigen Betrag: erledigt
- Buchungsdialog validiert ungueltiges Datum: erledigt
- Buchungsdialog speichert Einnahmen mit Einnahme-Kategorie: erledigt

### Chrome-Smoke

- App wird im Chrome-Test geladen.
- Startzustand kann ohne echte Produktivdaten kontrolliert werden.
- Aktueller Befund: `flutter test --platform chrome` bleibt in dieser Umgebung
  beim Laden des ersten Tests stehen und wird kontrolliert abgebrochen.

## Voraussetzung fuer gute Tests

- Firebase-Zugriffe duerfen in Tests nicht direkt aus Default-Singletons kommen.
- Repositories/Services muessen im Test ersetzbar bleiben.
- Kleine Logikfunktionen sollten aus grossen Widgets herausgezogen werden, wenn
  sie fachlich wichtig sind.
