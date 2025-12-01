#!/bin/bash
# =============================================================================
# github-context.sh - Sammelt GitHub-Kontext fuer Agents
# =============================================================================
# Gibt strukturierte Informationen ueber den aktuellen Repository-Status aus.
# Wird vom Prompt-Generator aufgerufen.
# =============================================================================

set -e

echo "## GitHub Status"
echo ""

# Repository Info
echo "### Repository"
REPO_URL=$(git remote get-url origin 2>/dev/null || echo "nicht verfuegbar")
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "detached")
LAST_COMMIT=$(git log -1 --format='%h - %s (%ar)' 2>/dev/null || echo "keine Commits")

echo "- **URL**: $REPO_URL"
echo "- **Branch**: $CURRENT_BRANCH"
echo "- **Letzter Commit**: $LAST_COMMIT"
echo ""

# Epic/Story Branches
echo "### Aktive Branches"
echo "\`\`\`"
EPIC_BRANCHES=$(git branch -r 2>/dev/null | grep -E "origin/feature/E[0-9]+" | head -5 || echo "Keine Epic-Branches")
STORY_BRANCHES=$(git branch -r 2>/dev/null | grep -E "origin/story/E[0-9]+-S[0-9]+" | head -10 || echo "Keine Story-Branches")

if [ "$EPIC_BRANCHES" != "Keine Epic-Branches" ]; then
    echo "Epic-Branches:"
    echo "$EPIC_BRANCHES"
fi

if [ "$STORY_BRANCHES" != "Keine Story-Branches" ]; then
    echo ""
    echo "Story-Branches:"
    echo "$STORY_BRANCHES"
fi

if [ "$EPIC_BRANCHES" = "Keine Epic-Branches" ] && [ "$STORY_BRANCHES" = "Keine Story-Branches" ]; then
    echo "Keine Epic/Story Branches gefunden"
fi
echo "\`\`\`"
echo ""

# Letzte Commits auf aktuellem Branch
echo "### Letzte Commits (dieser Branch)"
echo "\`\`\`"
git log --oneline -5 2>/dev/null || echo "Keine Commits verfuegbar"
echo "\`\`\`"
echo ""

# Pull Requests (wenn gh CLI verfuegbar)
echo "### Pull Requests"
if command -v gh &> /dev/null && [ -n "$GH_TOKEN" ]; then
    PR_LIST=$(gh pr list --limit 5 --json number,title,headRefName,state 2>/dev/null || echo "")
    if [ -n "$PR_LIST" ] && [ "$PR_LIST" != "[]" ]; then
        echo "\`\`\`json"
        echo "$PR_LIST"
        echo "\`\`\`"
    else
        echo "Keine offenen Pull Requests"
    fi
else
    echo "gh CLI nicht verfuegbar oder nicht authentifiziert"
fi
echo ""

# CI Status (wenn gh CLI verfuegbar)
echo "### CI Status"
if command -v gh &> /dev/null && [ -n "$GH_TOKEN" ]; then
    CI_STATUS=$(gh run list --limit 3 --json status,conclusion,name,headBranch 2>/dev/null || echo "")
    if [ -n "$CI_STATUS" ] && [ "$CI_STATUS" != "[]" ]; then
        echo "\`\`\`json"
        echo "$CI_STATUS"
        echo "\`\`\`"
    else
        echo "Keine CI-Runs gefunden"
    fi
else
    echo "gh CLI nicht verfuegbar oder nicht authentifiziert"
fi
echo ""

# Unstaged Changes
CHANGES=$(git status --porcelain 2>/dev/null | head -10)
if [ -n "$CHANGES" ]; then
    echo "### Lokale Aenderungen"
    echo "\`\`\`"
    echo "$CHANGES"
    echo "\`\`\`"
    echo ""
fi
