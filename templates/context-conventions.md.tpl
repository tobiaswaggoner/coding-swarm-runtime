# Coding Conventions

## Allgemein

- Sprache: {{LANGUAGE}}
- Code-Sprache: Englisch
- Kommentare: {{COMMENT_LANGUAGE}}

## Datei-Struktur

- Eine Komponente pro Datei
- Tests neben dem Code: `foo.ts` → `foo.test.ts`
- Typen in separaten Dateien: `types.ts`

## Naming

| Element | Konvention | Beispiel |
|---------|------------|----------|
| Dateien | kebab-case | `user-profile.tsx` |
| Komponenten | PascalCase | `UserProfile` |
| Funktionen | camelCase | `getUserProfile` |
| Konstanten | UPPER_SNAKE | `MAX_RETRIES` |
| Typen/Interfaces | PascalCase | `UserProfile` |

## Git

### Commit Messages

```
[{EPIC-ID}-{STORY-ID}] Kurze Beschreibung

- Detail 1
- Detail 2

🤖 Generated with Claude Code
```

### Branch Namen

- Epic: `feature/E001-epic-name`
- Story: `story/E001-S001-story-name`

## Code Style

{{CODE_STYLE_NOTES}}

## Tests

- Framework: {{TEST_FRAMEWORK}}
- Mindestabdeckung: {{MIN_COVERAGE}}
- Namenskonvention: `describe('ComponentName', () => { ... })`
