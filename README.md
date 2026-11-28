# Haushaltsbuch App

Flutter-App zur schnellen Erfassung und Auswertung privater Haushaltsausgaben.
Der aktuelle Fokus liegt auf einem stabilen MVP fuer mobile Nutzung mit
Firebase-Login, Haushalt/Membership, Buchungserfassung und Monatsauswertung.

## Projektstand

Stand: 2026-08-06

- Flutter-Projekt mit Firebase Authentication und Cloud Firestore.
- Login, Registrierung und automatischer privater Haushalt sind vorhanden.
- Buchungen koennen erfasst, angezeigt, bearbeitet und geloescht werden.
- Monatsfilter, Monatssummen und Kategorieauswertung sind in Arbeit.
- Mehrere Screen-, Widget- und Provider-Dateien sind vorbereitet, aber noch leer.
- Eine erste automatisierte Test-Baseline fuer Geld-, Monats- und
  Kategorie-Logik ist vorhanden und laeuft auch in Chrome.

## Dokumentation

- [Projektumfang](docs/PROJECT_SCOPE.md)
- [Roadmap](docs/ROADMAP.md)
- [Testplan](docs/TEST_PLAN.md)
- [Android-Test-Checkliste](docs/ANDROID_TEST_CHECKLIST.md)
- [Entscheidungen](docs/DECISIONS.md)
- [Git-Workflow](docs/GIT_WORKFLOW.md)

## Entwicklung

```powershell
flutter pub get
flutter run -d chrome
```

Weitere sinnvolle Pruefungen:

```powershell
flutter analyze
flutter test
flutter test -d chrome
```

Hinweis: Chrome wird von Flutter erkannt. Die aktuelle stabile Test-Baseline
laeuft mit `flutter analyze --no-pub` und `flutter test --reporter compact`.
Der erste Android-Handy-Test auf dem Pixel 8a war laut Nutzer erfolgreich:
App-Start, Abmelden/Anmelden und Speichern von Ausgaben funktionieren.
Bestaetigte Ergebnisse, lokale Einrichtung und offene Pruefungen stehen in
`docs/ANDROID_TEST_CHECKLIST.md`.

## Arbeitsweise

Neue Arbeit soll in sinnvollen Branches und Commits laufen:

- ein Branch pro fachlichem Arbeitsblock
- ein Commit pro abgeschlossener, nachvollziehbarer Einheit
- keine Mischung aus Planung, Feature-Code und Test-Infrastruktur in einem Commit
- Design- und Architekturentscheidungen in `docs/DECISIONS.md` festhalten
