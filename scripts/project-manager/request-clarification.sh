#!/bin/bash
# =============================================================================
# request-clarification.sh - Fragt den User um Klaerung
# =============================================================================
# Sendet eine Frage an den User und pausiert das Projekt.
# Das Projekt wird fortgesetzt wenn der User antwortet.
#
# Usage: request-clarification.sh "<frage>"
# =============================================================================

set -e

QUESTION="$1"

if [ -z "$QUESTION" ]; then
    echo "ERROR: Question is required"
    echo "Usage: request-clarification.sh \"<frage>\""
    exit 1
fi

RUNTIME_DIR="${RUNTIME_DIR:-/runtime}"

echo "Requesting clarification from user..."
echo "Question: $QUESTION"

# 1. Nachricht senden
if [ -f "$RUNTIME_DIR/tools/dist/send-message.js" ]; then
    node "$RUNTIME_DIR/tools/dist/send-message.js" \
        --message "❓ **Rueckfrage:** $QUESTION" \
        --role "green"
elif [ -f "/app/tools/dist/send-message.js" ]; then
    node "/app/tools/dist/send-message.js" \
        --message "❓ **Rueckfrage:** $QUESTION" \
        --role "green"
fi

# 2. Projekt pausieren
if [ -f "$RUNTIME_DIR/tools/dist/pause-project.js" ]; then
    node "$RUNTIME_DIR/tools/dist/pause-project.js"
elif [ -f "/app/tools/dist/pause-project.js" ]; then
    node "/app/tools/dist/pause-project.js"
fi

echo "Clarification requested. Project paused until user responds."
