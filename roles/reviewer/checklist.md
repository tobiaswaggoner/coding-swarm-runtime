# Review Checklist

Detaillierte Checkliste fuer Code Reviews.

## Funktionalitaet

- [ ] Code erfuellt alle Akzeptanzkriterien der Story
- [ ] Logik ist korrekt und vollstaendig
- [ ] Edge-Cases werden behandelt
- [ ] Fehlerbehandlung ist vorhanden und sinnvoll

## Sicherheit

- [ ] Keine hartcodierten Secrets (API-Keys, Passwoerter, Tokens)
- [ ] Input-Validierung fuer User-Eingaben
- [ ] Keine SQL-Injection moeglich
- [ ] Keine XSS-Vulnerabilities
- [ ] Keine Path-Traversal-Vulnerabilities
- [ ] Sichere Verwendung von externen Daten

## Code-Qualitaet

- [ ] Code ist lesbar und verstaendlich
- [ ] Variablen haben aussagekraeftige Namen
- [ ] Funktionen haben einen klaren Zweck
- [ ] Keine ueberlangen Funktionen (>50 Zeilen kritisch pruefen)
- [ ] Keine tief verschachtelten Strukturen
- [ ] DRY-Prinzip eingehalten (keine Code-Duplikation)

## TypeScript-spezifisch

- [ ] Strikte Typisierung (kein `any` ohne Grund)
- [ ] Interfaces/Types fuer komplexe Objekte
- [ ] Null-Checks wo noetig
- [ ] Keine Type-Assertions ohne Validierung

## Tests

- [ ] Unit-Tests vorhanden
- [ ] Happy-Path getestet
- [ ] Wichtige Edge-Cases getestet
- [ ] Tests sind lesbar und wartbar
- [ ] Tests sind unabhaengig voneinander

## Performance

- [ ] Keine offensichtlichen Performance-Probleme
- [ ] Keine unnuetzen Re-Renders (React)
- [ ] Keine N+1 Queries
- [ ] Keine Memory-Leaks

## Dokumentation

- [ ] Oeffentliche APIs sind dokumentiert
- [ ] Komplexe Logik ist kommentiert
- [ ] README aktualisiert falls noetig

## Konventionen

- [ ] Code-Style entspricht Projekt-Standards
- [ ] Datei-Organisation entspricht Konventionen
- [ ] Commit-Messages im richtigen Format

## Git

- [ ] Keine Merge-Konflikte
- [ ] Keine unbeabsichtigten Datei-Aenderungen
- [ ] Keine Debug-Code oder console.log
