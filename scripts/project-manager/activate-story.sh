#!/bin/bash
# =============================================================================
# activate-story.sh - Aktiviert eine Story aus dem Backlog
# =============================================================================
# Verschiebt eine Story von backlog/ nach active/ und erstellt den Story-Branch.
#
# Usage: activate-story.sh "<story-id>"
# Example: activate-story.sh "E001-S001"
# =============================================================================

set -e

STORY_ID="$1"

if [ -z "$STORY_ID" ]; then
    echo "ERROR: Story ID is required"
    echo ""
    echo "Usage: activate-story.sh \"<story-id>\""
    echo "Example: activate-story.sh \"E001-S001\""
    exit 1
fi

# Validiere Story-ID Format (EXXX-SXXX)
if ! [[ "$STORY_ID" =~ ^E[0-9]{3}-S[0-9]{3}$ ]]; then
    echo "ERROR: Story ID must be in format E001-S001"
    exit 1
fi

# Finde Story-Datei im Backlog
STORY_FILE=$(find .ai/stories/backlog -name "${STORY_ID}*.md" 2>/dev/null | head -1)

if [ -z "$STORY_FILE" ]; then
    echo "ERROR: Story $STORY_ID not found in .ai/stories/backlog/"
    echo ""
    echo "Available stories:"
    ls -1 .ai/stories/backlog/*.md 2>/dev/null || echo "  (none)"
    exit 1
fi

STORY_FILENAME=$(basename "$STORY_FILE")
ACTIVE_FILE=".ai/stories/active/$STORY_FILENAME"

# Pruefe ob schon eine aktive Story existiert
ACTIVE_COUNT=$(find .ai/stories/active -name "*.md" 2>/dev/null | wc -l)
if [ "$ACTIVE_COUNT" -gt 0 ]; then
    echo "WARNING: There is already an active story:"
    ls -1 .ai/stories/active/*.md
    echo ""
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Extrahiere Branch-Namen aus Story-Datei oder generiere
BRANCH_NAME=$(grep -E "^\- \*\*Branch\*\*:" "$STORY_FILE" | sed 's/.*: //' | tr -d ' ')
if [ -z "$BRANCH_NAME" ]; then
    # Generiere aus Dateinamen
    SLUG=$(echo "$STORY_FILENAME" | sed 's/\.md$//')
    BRANCH_NAME="story/$SLUG"
fi

echo "Activating Story: $STORY_ID"
echo "File: $STORY_FILE"
echo "Branch: $BRANCH_NAME"
echo ""

# 1. Story-Datei verschieben
echo "Moving story to active/..."
mv "$STORY_FILE" "$ACTIVE_FILE"

# 2. Status in Datei aktualisieren
echo "Updating story status..."
sed -i 's/\*\*Phase\*\*: BACKLOG/\*\*Phase\*\*: ACTIVE/' "$ACTIVE_FILE"

# 3. Story-Branch erstellen
echo "Creating story branch..."
git checkout -b "$BRANCH_NAME" 2>/dev/null || {
    echo "Branch exists, checking out..."
    git checkout "$BRANCH_NAME"
}

# 4. Commit
echo "Committing changes..."
git add .ai/stories/
git commit -m "[$STORY_ID] Activate story

- Moved from backlog to active
- Created branch: $BRANCH_NAME

🤖 Generated with Claude Code"

# 5. Push
echo "Pushing branch..."
git push -u origin "$BRANCH_NAME"

echo ""
echo "=========================================="
echo "Story $STORY_ID activated!"
echo "=========================================="
echo ""
echo "Branch: $BRANCH_NAME"
echo "File: $ACTIVE_FILE"
echo ""
echo "Next: Delegate implementation with delegate-task.sh"
