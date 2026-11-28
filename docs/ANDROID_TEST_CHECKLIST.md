# Android-Test-Checkliste

Stand: 2026-11-28

Diese Checkliste dokumentiert den ersten Handy-Test und die noch offenen
Pruefungen. Nicht alle unten aufgefuehrten Punkte sind bereits getestet.

## Bestaetigter Handy-Test vom 2026-11-28

Vom Nutzer auf einem Pixel 8a mit Android 16 bestaetigt:

- Die App startet auf dem Handy.
- Abmelden und erneutes Anmelden funktionieren.
- Ausgaben lassen sich erfassen und speichern.
- Gespeicherte Daten bleiben nach erneutem Anmelden vorhanden.

Weitere Punkte dieser Checkliste bleiben offen, insbesondere Bearbeiten,
Loeschen, Summenpruefung, Monatswechsel und Listen auf dem echten Geraet.

Bei der Git-Sicherung am 2026-11-28 erneut lokal geprueft:

- `flutter analyze --no-pub`: keine Probleme.
- `flutter test --no-pub --reporter expanded`: alle 38 Tests bestanden,
  einschliesslich der drei Widget-Tests fuer schmale Handy-Layouts.
- Chrome wurde in dieser Sicherungssitzung nicht erneut getestet.

Lokale Entwicklungsumgebung:

- Flutter SDK: `C:\dev\flutter` (zuletzt gemeldet: Flutter 3.41.7).
- JDK 21: `C:\dev\jdk-21` (bei der Sicherung als Temurin 21 bestaetigt).
- Fuer Flutter bei Bedarf: `flutter config --jdk-dir="C:\dev\jdk-21"`.
- Gradle 8.14 scheiterte zuvor mit Android Studios Java 25.0.2.
- Neue Android Command-line Tools melden beim alten Lizenzbefehl, dass
  `--licenses` nicht mehr benoetigt wird; Flutter 3.41.7 kann den Lizenzstatus
  deshalb weiterhin als unbekannt anzeigen.

## Naechste Sitzung: zuerst planen

- Vorhandene Vorschlaege in `Notizen.de` lesen und neue Nutzerideen sammeln.
- Vorschlaege mit dem aktuellen Code und `docs/ROADMAP.md` abgleichen.
- Fehler, Bedienungsverbesserungen und neue Funktionen priorisieren und
  kleine Arbeitsbloecke mit pruefbaren Akzeptanzkriterien festlegen.
- Zunaechst keine Features implementieren; erst nach Freigabe des Plans.
- Danach pro Arbeitsblock am PC pruefen und anschliessend auf dem Pixel
  testen. Browser-Tests ersetzen keine Android-Geraetetests.
- Git sichert Quellcode, Tests und Dokumentation; Firebase-Nutzerdaten und
  lokal installierte SDKs sind nicht Bestandteil dieser Sicherung.

## Vor dem Handy-Test

### Lokale Pruefungen

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --reporter compact
flutter doctor -v
flutter devices
flutter build apk --debug
```

Erwartung:

- Android toolchain ist in `flutter doctor -v` ohne blockierende Fehler.
- Das Zielgeraet erscheint in `flutter devices`.
- `flutter build apk --debug` erzeugt ein Debug-APK.

### Firebase und Firestore

Das Android-Projekt ist in `firebase.json` und
`android/app/google-services.json` fuer das Firebase-Projekt
`haushaltsbuch-app-rm` konfiguriert.

Vor dem Test pruefen:

```powershell
firebase deploy --only firestore:rules
```

Erwartung:

- Die deployten Rules enthalten Zugriff auf
  `households/{householdId}/shared_list_items/{listItemId}` fuer aktive
  Haushaltsmitglieder.
- Testnutzer koennen sich anmelden oder registrieren.
- Mindestens ein Testhaushalt ist vorhanden oder wird beim ersten Login
  automatisch erstellt.

Aktueller Stand der Rules:

- Mitgliedschaftsschutz ist fuer `shared_list_items` vorhanden.
- Feldvalidierung fuer `type`, `group`, `title`, `quantity`, `topic`,
  `sortOrder` und `isDone` ist noch nicht ausgebaut.
- Fuer den ersten privaten Handy-Test ist das ausreichend, vor breiter Nutzung
  sollte die Feldvalidierung nachgezogen werden.

## Erster Lauf auf Android

### Installation und Start

```powershell
flutter run -d <device-id>
```

Pruefen:

- App startet ohne Splash-/Firebase-Fehler.
- Ohne bestehende Session erscheint der Login-Screen.
- Tastatur verdeckt Pflichtfelder und Speichern-Button nicht dauerhaft.
- Bottom Navigation bleibt nutzbar.

### Login und Haushalt

Pruefen:

- Login mit bestehendem Testnutzer funktioniert.
- Registrierung mit neuem Testnutzer funktioniert.
- Nach Login landet die App im Tab `Eingabe`.
- Haushalt/Membership wird geladen.

### Eingabe

Pruefen:

- Betrag `12,50` speichern.
- Kategorie wechseln und speichern.
- Person ist vorbelegt und kann geaendert werden.
- Datum kann geaendert und wieder auf heute gesetzt werden.
- Ungueltige Betraege zeigen Validierung.

### Auswertung und Verlauf

Pruefen:

- Monatsausgaben, Einnahmen und Saldo passen zu Testbuchungen.
- Monatswechsel funktioniert.
- Kategorie-Filter funktioniert.
- Verlauf zeigt neue Buchungen.
- Bearbeiten und Loeschen funktionieren inklusive Bestaetigungsdialog.

### Listen

Pruefen:

- Einkaufsartikel mit Menge in `Supermarkt`, `Online Shopping` und `Drogerie`
  anlegen.
- Artikel abhaken, erledigte ausblenden, wieder anzeigen und loeschen.
- Sortierung per Drag-and-drop testen.
- To-do in `Gemeinsam` und in der eigenen Personenliste anlegen.
- To-do mit Oberthema anlegen, abhaken, ausblenden und loeschen.
- App neu starten und pruefen, ob Buchungen und Listenpunkte wieder erscheinen.

## Bekannte offene Punkte

- App-Name und Android `applicationId` sind noch Flutter-Standardwerte
  (`haushaltsbuch_app`, `com.example.haushaltsbuch_app`).
- Release-Signing ist noch Debug-Signing.
- App-Icon ist noch Standard-Flutter.
- Firestore Rules schuetzen Haushaltsmitgliedschaft, validieren aber noch keine
  Feldschemas.
- Echte Offline-Synchronisation ist nicht Teil dieses Testblocks.
