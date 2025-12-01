#!/bin/bash
# =============================================================================
# create-epic.sh - Erstellt ein neues Epic
# =============================================================================
# Legt die .ai/ Verzeichnisstruktur an, erstellt epic.md und
# erstellt den Epic-Branch.
#
# Usage: create-epic.sh "<epic-id>" "<epic-name>"
# Example: create-epic.sh "E001" "Snake Game"
#
# Erstellt:
# - Branch: feature/E001-snake-game
# - Datei: .ai/epic/epic.md
# - Verzeichnisse: .ai/stories/{active,backlog,done}, .ai/context, .ai/reviews
# =============================================================================

set -e

EPIC_ID="$1"
EPIC_NAME="$2"

if [ -z "$EPIC_ID" ] || [ -z "$EPIC_NAME" ]; then
    echo "ERROR: Epic ID and name are required"
    echo ""
    echo "Usage: create-epic.sh \"<epic-id>\" \"<epic-name>\""
    echo "Example: create-epic.sh \"E001\" \"Snake Game\""
    exit 1
fi

# Validiere Epic-ID Format (E + 3 Ziffern)
if ! [[ "$EPIC_ID" =~ ^E[0-9]{3}$ ]]; then
    echo "ERROR: Epic ID must be in format E001, E002, etc."
    exit 1
fi

# Branch-Name generieren
BRANCH_SLUG=$(echo "$EPIC_NAME" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | tr -cd 'a-z0-9-')
EPIC_BRANCH="feature/${EPIC_ID}-${BRANCH_SLUG}"

echo "Creating Epic: $EPIC_ID - $EPIC_NAME"
echo "Branch: $EPIC_BRANCH"
echo ""

# 1. Verzeichnisstruktur anlegen
echo "Creating directory structure..."
mkdir -p .ai/epic
mkdir -p .ai/stories/active
mkdir -p .ai/stories/backlog
mkdir -p .ai/stories/done
mkdir -p .ai/context
mkdir -p .ai/reviews

# 2. README erstellen (falls nicht vorhanden)
if [ ! -f ".ai/README.md" ]; then
    cat > ".ai/README.md" << 'EOF'
# .ai/ - AI Project Management

Dieses Verzeichnis enthaelt die Projektverwaltung fuer den Coding Swarm.

## Struktur

```
.ai/
├── epic/              # Aktuelles Epic
│   └── epic.md
├── stories/           # User Stories
│   ├── active/        # In Bearbeitung (max. 1)
│   ├── backlog/       # Warteschlange
│   └── done/          # Abgeschlossen
├── context/           # Projekt-Kontext
│   ├── architecture.md
│   └── conventions.md
└── reviews/           # Review-Ergebnisse
```

## Konventionen

- Epic-IDs: E001, E002, ...
- Story-IDs: S001, S002, ...
- Branch-Format: `story/E{NNN}-S{NNN}-{name}`
EOF
fi

# 3. Epic-Datei erstellen
cat > ".ai/epic/epic.md" << EOF
# Epic $EPIC_ID: $EPIC_NAME

## Status
- **Phase**: PLANNING
- **Branch**: $EPIC_BRANCH
- **Created**: $(date -Iseconds)
- **Updated**: $(date -Iseconds)

## Beschreibung

<!-- Was soll mit diesem Epic erreicht werden? -->

## Akzeptanzkriterien

- [ ] Kriterium 1
- [ ] Kriterium 2
- [ ] Kriterium 3

## Stories

| ID | Name | Status | Branch |
|----|------|--------|--------|
<!-- Wird automatisch aktualisiert -->

## Technische Notizen

<!-- Architektur-Entscheidungen, Abhaengigkeiten, etc. -->

## Offene Fragen

<!-- Klaerungsbedarf -->
EOF

# 4. Branch erstellen und wechseln
echo "Creating and checking out branch..."
git checkout -b "$EPIC_BRANCH" 2>/dev/null || {
    echo "Branch exists, checking out..."
    git checkout "$EPIC_BRANCH"
}

# 5. Initiales Commit
echo "Committing initial structure..."
git add .ai/
git commit -m "[$EPIC_ID] Initialize epic: $EPIC_NAME

- Created .ai/ directory structure
- Created epic.md
- Branch: $EPIC_BRANCH

🤖 Generated with Claude Code"

# 6. Push
echo "Pushing to remote..."
git push -u origin "$EPIC_BRANCH"

echo ""
echo "=========================================="
echo "Epic $EPIC_ID created successfully!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Edit .ai/epic/epic.md to add description and acceptance criteria"
echo "2. Create stories in .ai/stories/backlog/"
echo "3. Use activate-story.sh to start working on a story"
