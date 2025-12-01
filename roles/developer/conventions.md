# Developer Conventions

Allgemeine Coding-Konventionen fuer Developer im Coding Swarm.

**Hinweis:** Projektspezifische Konventionen findest du in `.ai/context/conventions.md`
des jeweiligen Repositories. Diese hier sind Fallback-Defaults.

## Code-Stil

### Allgemein

- Schreibe selbsterklaerenden Code
- Vermeide ueberfluessige Kommentare
- Nutze aussagekraeftige Variablen- und Funktionsnamen
- Halte Funktionen kurz und fokussiert

### TypeScript/JavaScript

```typescript
// Gut
function calculateTotalPrice(items: CartItem[]): number {
  return items.reduce((sum, item) => sum + item.price * item.quantity, 0);
}

// Schlecht
function calc(x: any[]): number {
  let s = 0;
  for (let i = 0; i < x.length; i++) {
    s += x[i].p * x[i].q;
  }
  return s;
}
```

### Dateistruktur

- Eine Komponente/Klasse pro Datei
- Tests neben dem Code: `foo.ts` → `foo.test.ts` oder `__tests__/foo.test.ts`
- Exports am Ende der Datei buendeln

## Git

### Commit Messages

```
[{EPIC-ID}-{STORY-ID}] Kurze Beschreibung (max 72 Zeichen)

- Detail 1
- Detail 2

🤖 Generated with Claude Code
```

### Branch-Namen

- Story-Branch: `story/E001-S001-kurze-beschreibung`
- Keine Leerzeichen, nur Kleinbuchstaben und Bindestriche

## Tests

- Schreibe Tests fuer neue Funktionalitaet
- Mindestens Happy-Path und wichtigste Edge-Cases
- Tests muessen vor dem Push gruene sein

## Dokumentation

- JSDoc fuer oeffentliche APIs
- README.md fuer neue Module/Pakete
- Inline-Kommentare nur fuer nicht-offensichtliche Logik
