# Testplan

Stand: 2026-08-06

## Aktueller Befund

Chrome wird von Flutter erkannt:

```powershell
flutter devices
```

Der vorhandene Testbestand ist aber nicht belastbar:

- `test/widget_test.dart` ist noch der Flutter-Counter-Beispieltest.
- Der Test erwartet Texte `0` und `1`, die in der App nicht mehr existieren.
- Beim Pumpen der echten App wird Firebase nicht initialisiert.
- `flutter test -d chrome` startet, scheitert aber aus denselben Gruenden.

Das aktuelle Problem ist also nicht primaer Chrome, sondern fehlende
Testarchitektur.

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

- Betrag `12,50` wird zu `1250` Cent.
- Betrag `12.5` wird zu `1250` Cent.
- ungueltiger Betrag wird abgelehnt.
- Datum erzeugt `yearMonth` im Format `YYYY-MM`.
- Kategorien werden passend zu Ausgabe/Einnahme geliefert.
- Notizvorschlaege werden passend zur Kategorie geliefert.

### Widget

- Login-Zustand ohne Nutzer zeigt Login.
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
