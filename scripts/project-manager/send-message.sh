#!/bin/bash
# =============================================================================
# send-message.sh - Sendet eine Nachricht an den User
# =============================================================================
# Speichert eine Nachricht in der messages-Tabelle, die im Cockpit
# angezeigt wird.
#
# Usage: send-message.sh "<nachricht>"
# =============================================================================

set -e

MESSAGE="$1"

if [ -z "$MESSAGE" ]; then
    echo "ERROR: Message is required"
    echo "Usage: send-message.sh \"<nachricht>\""
    exit 1
fi

RUNTIME_DIR="${RUNTIME_DIR:-/runtime}"

echo "Sending message to user..."

# Nutze das CLI-Tool
if [ -f "$RUNTIME_DIR/tools/dist/send-message.js" ]; then
    node "$RUNTIME_DIR/tools/dist/send-message.js" \
        --message "$MESSAGE" \
        --role "green"
elif [ -f "/app/tools/dist/send-message.js" ]; then
    node "/app/tools/dist/send-message.js" \
        --message "$MESSAGE" \
        --role "green"
else
    echo "ERROR: send-message.js not found"
    exit 1
fi

echo "Message sent successfully!"
