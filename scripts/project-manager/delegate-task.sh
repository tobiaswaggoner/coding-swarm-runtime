#!/bin/bash
# =============================================================================
# delegate-task.sh - Delegiert Arbeit an einen Developer
# =============================================================================
# Erstellt einen Task in der Datenbank, der von der Spawning Engine
# aufgegriffen und als K8s Job gestartet wird.
#
# Usage: delegate-task.sh "<task-prompt>" "<branch>" "[story-id]"
#
# Der <task-prompt> ist der WICHTIGSTE Teil - er wird zum TASK_PROMPT
# des Developers und definiert dessen Aufgabe!
# =============================================================================

set -e

TASK_PROMPT="$1"
TARGET_BRANCH="$2"
STORY_ID="$3"

if [ -z "$TASK_PROMPT" ]; then
    echo "ERROR: Task prompt is required"
    echo ""
    echo "Usage: delegate-task.sh \"<task-prompt>\" \"<branch>\" \"[story-id]\""
    echo ""
    echo "Example:"
    echo "  delegate-task.sh \\"
    echo "    \"Implementiere die Snake-Bewegung gemaess .ai/stories/active/E001-S002-snake-movement.md\" \\"
    echo "    \"story/E001-S002-snake-movement\" \\"
    echo "    \"E001-S002\""
    exit 1
fi

# Defaults
TARGET_BRANCH="${TARGET_BRANCH:-$INTEGRATION_BRANCH}"
RUNTIME_DIR="${RUNTIME_DIR:-/runtime}"

echo "Delegating task to Developer..."
echo "  Branch: ${TARGET_BRANCH:-default}"
echo "  Story: ${STORY_ID:-none}"
echo "  Prompt length: ${#TASK_PROMPT} chars"
echo ""

# Nutze das CLI-Tool um den Task zu erstellen
if [ -f "$RUNTIME_DIR/tools/dist/create-task.js" ]; then
    node "$RUNTIME_DIR/tools/dist/create-task.js" \
        --prompt "$TASK_PROMPT" \
        --branch "$TARGET_BRANCH" \
        --role "developer" \
        --story-id "$STORY_ID"
elif [ -f "/app/tools/dist/create-task.js" ]; then
    node "/app/tools/dist/create-task.js" \
        --prompt "$TASK_PROMPT" \
        --branch "$TARGET_BRANCH" \
        --role "developer" \
        --story-id "$STORY_ID"
else
    echo "ERROR: create-task.js not found"
    echo "Looked in: $RUNTIME_DIR/tools/dist/ and /app/tools/dist/"
    exit 1
fi

echo ""
echo "Task delegated successfully!"
echo "The Spawning Engine will pick it up and start a Developer agent."
