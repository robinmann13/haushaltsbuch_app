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
- der Login-Screen wird mit einem Fake-Auth-Repository getestet
- `flutter test` laeuft gruen
- `flutter test -d chrome` laeuft gruen

Der naechste Testausbau betrifft AuthGate/Home-Widget-Tests mit ersetzbaren
Firebase-Abhaengigkeiten.

## Zielbild

Tests sollen in drei Stufen aufgebaut werden:

1. Unit-Tests fuer pure Logik
2. Widget-Tests mit Fakes statt echter Firebase-Verbindung
3. Browser-Smoke-Test auf Chrome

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

## Erste automatisierte Tests

### Unit

- Betrag `12,50` wird zu `1250` Cent: erledigt
- Betrag `12.5` wird zu `1250` Cent: erledigt
- ungueltiger Betrag wird abgelehnt: erledigt
- Datum erzeugt `yearMonth` im Format `YYYY-MM`: erledigt
- Kategorien werden passend zu Ausgabe/Einnahme geliefert: erledigt
- Notizvorschlaege werden passend zur Kategorie geliefert: erledigt

### Widget

- Login-Screen zeigt Formularaktionen: erledigt
- Login-Screen uebergibt getrimmte E-Mail und Passwort: erledigt
- Login-Screen oeffnet Registrierung mit Fake-Repository: erledigt
- AuthGate ohne Nutzer zeigt Login.
- Angemeldeter Nutzer mit Haushalt zeigt Home.
- Neuer Eintrag Dialog validiert leeren Betrag.
- Neuer Eintrag Dialog validiert leere Person.

### Chrome-Smoke

- App wird im Chrome-Test geladen.
- Startzustand kann ohne echte Produktivdaten kontrolliert werden.

## Voraussetzung fuer gute Tests

- Firebase-Zugriffe duerfen in Tests nicht direkt aus Default-Singletons kommen.
- Repositories/Services muessen im Test ersetzbar bleiben.
- Kleine Logikfunktionen sollten aus grossen Widgets herausgezogen werden, wenn
  sie fachlich wichtig sind.
