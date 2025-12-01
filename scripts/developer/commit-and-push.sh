#!/bin/bash
# =============================================================================
# commit-and-push.sh - Committet und pusht alle Aenderungen
# =============================================================================
# WICHTIG: Als ephemerer Container MUSS am Ende gepusht werden!
#
# Usage: commit-and-push.sh "<commit-message>" "[story-id]"
# =============================================================================

set -e

COMMIT_MSG="$1"
STORY_ID="$2"

if [ -z "$COMMIT_MSG" ]; then
    echo "ERROR: Commit message is required"
    echo ""
    echo "Usage: commit-and-push.sh \"<commit-message>\" \"[story-id]\""
    echo "Example: commit-and-push.sh \"Implement snake movement\" \"E001-S002\""
    exit 1
fi

# Pruefe ob es Aenderungen gibt
if [ -z "$(git status --porcelain)" ]; then
    echo "No changes to commit"
    exit 0
fi

# Formatiere Commit-Message mit Story-ID
if [ -n "$STORY_ID" ]; then
    FULL_MSG="[$STORY_ID] $COMMIT_MSG"
else
    FULL_MSG="$COMMIT_MSG"
fi

echo "Committing changes..."
echo "Message: $FULL_MSG"
echo ""

# Stage alle Aenderungen
git add -A

# Commit
git commit -m "$FULL_MSG

🤖 Generated with Claude Code"

# Push
echo ""
echo "Pushing to remote..."
git push

echo ""
echo "Changes committed and pushed successfully!"
