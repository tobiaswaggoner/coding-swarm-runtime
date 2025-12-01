#!/bin/bash
# =============================================================================
# complete-story.sh - Schliesst eine Story ab
# =============================================================================
# Verschiebt die Story von active/ nach done/, merged den Story-Branch
# in den Epic-Branch und loescht den Story-Branch.
#
# Usage: complete-story.sh "<story-id>"
# Example: complete-story.sh "E001-S001"
# =============================================================================

set -e

STORY_ID="$1"

if [ -z "$STORY_ID" ]; then
    echo "ERROR: Story ID is required"
    echo ""
    echo "Usage: complete-story.sh \"<story-id>\""
    echo "Example: complete-story.sh \"E001-S001\""
    exit 1
fi

# Extrahiere Epic-ID
EPIC_ID=$(echo "$STORY_ID" | cut -d'-' -f1)

# Finde Story-Datei
STORY_FILE=$(find .ai/stories/active -name "${STORY_ID}*.md" 2>/dev/null | head -1)

if [ -z "$STORY_FILE" ]; then
    echo "ERROR: Story $STORY_ID not found in .ai/stories/active/"
    exit 1
fi

STORY_FILENAME=$(basename "$STORY_FILE")
DONE_FILE=".ai/stories/done/$STORY_FILENAME"

# Extrahiere Branch-Namen
STORY_BRANCH=$(grep -E "^\- \*\*Branch\*\*:" "$STORY_FILE" | sed 's/.*: //' | tr -d ' ')
if [ -z "$STORY_BRANCH" ]; then
    SLUG=$(echo "$STORY_FILENAME" | sed 's/\.md$//')
    STORY_BRANCH="story/$SLUG"
fi

# Finde Epic-Branch
EPIC_BRANCH=$(git branch -r | grep -E "origin/feature/${EPIC_ID}-" | head -1 | tr -d ' ' | sed 's/origin\///')

if [ -z "$EPIC_BRANCH" ]; then
    echo "ERROR: Epic branch for $EPIC_ID not found"
    exit 1
fi

echo "Completing Story: $STORY_ID"
echo "Story Branch: $STORY_BRANCH"
echo "Epic Branch: $EPIC_BRANCH"
echo ""

# 1. Sicherstellen dass wir auf dem Story-Branch sind
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "$STORY_BRANCH" ]; then
    echo "Checking out story branch..."
    git checkout "$STORY_BRANCH"
    git pull origin "$STORY_BRANCH" 2>/dev/null || true
fi

# 2. Story-Datei verschieben
echo "Moving story to done/..."
mv "$STORY_FILE" "$DONE_FILE"

# 3. Status aktualisieren
echo "Updating story status..."
sed -i 's/\*\*Phase\*\*: [A-Z_]*/\*\*Phase\*\*: DONE/' "$DONE_FILE"

# 4. Commit auf Story-Branch
echo "Committing story completion..."
git add .ai/stories/
git commit -m "[$STORY_ID] Mark story as done

🤖 Generated with Claude Code"
git push

# 5. Zum Epic-Branch wechseln
echo "Switching to epic branch..."
git checkout "$EPIC_BRANCH"
git pull origin "$EPIC_BRANCH"

# 6. Story-Branch mergen
echo "Merging story branch..."
git merge "$STORY_BRANCH" -m "[$STORY_ID] Merge completed story

Story: $STORY_ID
Branch: $STORY_BRANCH

🤖 Generated with Claude Code"

# 7. Push
echo "Pushing epic branch..."
git push

# 8. Story-Branch loeschen (remote und lokal)
echo "Cleaning up story branch..."
git push origin --delete "$STORY_BRANCH" 2>/dev/null || true
git branch -d "$STORY_BRANCH" 2>/dev/null || true

echo ""
echo "=========================================="
echo "Story $STORY_ID completed!"
echo "=========================================="
echo ""
echo "- Story moved to: $DONE_FILE"
echo "- Changes merged to: $EPIC_BRANCH"
echo "- Story branch deleted: $STORY_BRANCH"
echo ""
echo "Next: Activate next story or complete epic"
