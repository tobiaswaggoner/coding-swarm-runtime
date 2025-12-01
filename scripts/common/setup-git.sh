#!/bin/bash
# =============================================================================
# setup-git.sh - Konfiguriert Git-Credentials
# =============================================================================
# Richtet GIT_ASKPASS fuer sichere Token-basierte Authentifizierung ein.
# Muss vor Git-Operationen aufgerufen werden.
# =============================================================================

set -e

# Pruefe ob GITHUB_TOKEN gesetzt ist
if [ -z "$GITHUB_TOKEN" ]; then
    echo "ERROR: GITHUB_TOKEN is not set"
    exit 1
fi

# Git-Benutzer konfigurieren
git config --global user.email "${GIT_USER_EMAIL:-ai-agent@coding-swarm.local}"
git config --global user.name "${GIT_USER_NAME:-Coding Swarm Agent}"

# GIT_ASKPASS Script erstellen
GIT_ASKPASS_SCRIPT="$HOME/.git-askpass.sh"
cat > "$GIT_ASKPASS_SCRIPT" << 'EOF'
#!/bin/bash
echo "$GITHUB_TOKEN"
EOF
chmod 700 "$GIT_ASKPASS_SCRIPT"

# Git fuer Token-Auth konfigurieren
export GIT_ASKPASS="$GIT_ASKPASS_SCRIPT"
export GIT_TERMINAL_PROMPT=0

# URL-Rewriting fuer GitHub
git config --global url."https://x-access-token@github.com/".insteadOf "https://github.com/"

# GitHub CLI Token setzen
export GH_TOKEN="$GITHUB_TOKEN"

echo "Git credentials configured successfully"
