#!/bin/bash
# =============================================================================
# update-story-notes.sh - Aktualisiert die Implementation Notes einer Story
# =============================================================================
# Fuegt Implementation Notes zur aktiven Story-Datei hinzu.
#
# Usage: update-story-notes.sh "<notes>"
# =============================================================================

set -e

NOTES="$1"

if [ -z "$NOTES" ]; then
    echo "ERROR: Notes are required"
    echo ""
    echo "Usage: update-story-notes.sh \"<notes>\""
    exit 1
fi

# Finde aktive Story
STORY_FILE=$(find .ai/stories/active -name "*.md" 2>/dev/null | head -1)

if [ -z "$STORY_FILE" ]; then
    echo "WARNING: No active story found in .ai/stories/active/"
    echo "Notes not saved."
    exit 0
fi

echo "Updating Implementation Notes in: $STORY_FILE"

# Pruefe ob "## Implementation Notes" existiert
if grep -q "## Implementation Notes" "$STORY_FILE"; then
    # Ersetze den Inhalt nach "## Implementation Notes"
    # Bis zur naechsten ## Sektion oder Ende der Datei

    # Einfacher Ansatz: Haenge an
    echo "" >> "$STORY_FILE"
    echo "### Update $(date +%Y-%m-%d\ %H:%M)" >> "$STORY_FILE"
    echo "" >> "$STORY_FILE"
    echo "$NOTES" >> "$STORY_FILE"
else
    # Fuege Sektion hinzu
    echo "" >> "$STORY_FILE"
    echo "## Implementation Notes" >> "$STORY_FILE"
    echo "" >> "$STORY_FILE"
    echo "$NOTES" >> "$STORY_FILE"
fi

echo "Implementation Notes updated!"
