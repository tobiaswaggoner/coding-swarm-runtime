#!/bin/bash
# =============================================================================
# update-ai-files.sh - Committet und pusht Aenderungen im .ai/ Verzeichnis
# =============================================================================
# Staged alle Aenderungen in .ai/, committet mit der angegebenen Message
# und pusht zum Remote.
#
# Usage: update-ai-files.sh "<commit-message>"
# =============================================================================

set -e

COMMIT_MSG="$1"

if [ -z "$COMMIT_MSG" ]; then
    echo "ERROR: Commit message is required"
    echo "Usage: update-ai-files.sh \"<commit-message>\""
    exit 1
fi

# Pruefe ob es Aenderungen gibt
if [ -z "$(git status --porcelain .ai/)" ]; then
    echo "No changes in .ai/ directory"
    exit 0
fi

echo "Committing changes in .ai/..."

# Stage alle .ai/ Aenderungen
git add .ai/

# Commit
git commit -m "$COMMIT_MSG

🤖 Generated with Claude Code"

# Push
echo "Pushing to remote..."
git push

echo "Changes committed and pushed successfully!"
