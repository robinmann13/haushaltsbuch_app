# Git-Workflow

Stand: 2026-08-06

## Ziel

Branches und Commits sollen das Projekt ordnen, ohne zu kleinteilig zu werden.
Ein Commit soll eine nachvollziehbare Einheit abschliessen.

## Branch-Namen

- `planning/...` fuer Doku, Roadmap und Projektsteuerung
- `feature/...` fuer neue fachliche Funktionen
- `test/...` fuer Test-Infrastruktur und Testfaelle
- `refactor/...` fuer Umbauten ohne neues Verhalten
- `fix/...` fuer Fehlerkorrekturen

Beispiele:

- `planning/project-baseline`
- `feature/entry-category-summary`
- `test/firebase-free-widget-tests`
- `refactor/home-screen-split`
- `fix/entry-date-validation`

## Commit-Groesse

Gut:

- Doku-Baseline in einem Commit
- Buchungsformular plus zugehoerige Repository-Felder in einem Commit
- Tests fuer eine fertige Fachlogik in einem Commit

Zu kleinteilig:

- ein Commit nur fuer einen einzelnen Textlabel-Wechsel, wenn er Teil eines
  groesseren Features ist
- ein Commit pro Datei ohne fachlichen Grund

Zu gross:

- neue Navigation, Fixkosten und Test-Infrastruktur zusammen
- Design-Experiment plus Datenmodell-Aenderung plus Bugfix

## Commit-Typen

- `docs:` Dokumentation
- `feat:` neues Verhalten
- `fix:` Fehlerkorrektur
- `test:` Tests oder Test-Infrastruktur
- `refactor:` Umbau ohne neues Verhalten
- `chore:` Wartung, Build, Formatierung

## Ablauf fuer neue Arbeit

1. Status pruefen: `git status --short --branch`
2. Branch erstellen: `git switch -c feature/name`
3. Nur einen Arbeitsblock bearbeiten
4. Pruefen: `flutter analyze`, `flutter test`, bei Bedarf `flutter test -d chrome`
5. Sinnvoll stage'n, nicht pauschal alles
6. Commit mit sprechender Message

## Umgang mit offenen Aenderungen

Wenn schon Aenderungen im Working Tree liegen:

- nicht blind rueckgaengig machen
- erst klaeren, welcher fachliche Block darin steckt
- neue Doku- oder Test-Commits nur mit den passenden Dateien stage'n
- Code-Aenderungen getrennt committen, sobald ihr Block fertig ist
