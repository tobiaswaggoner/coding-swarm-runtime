#!/bin/bash
# =============================================================================
# validate-env.sh - Validiert Umgebungsvariablen
# =============================================================================
# Prueft ob alle erforderlichen Umgebungsvariablen gesetzt sind.
# Exit-Code 0 = OK, Exit-Code 1 = Fehler
# =============================================================================

set -e

ROLE="${AGENT_ROLE:-developer}"
ERRORS=0

echo "Validating environment for role: $ROLE"
echo ""

# Funktion: Variable pruefen
check_var() {
    local VAR_NAME="$1"
    local REQUIRED="$2"
    local VALUE="${!VAR_NAME}"

    if [ -z "$VALUE" ]; then
        if [ "$REQUIRED" = "required" ]; then
            echo "  [ERROR] $VAR_NAME - Missing (required)"
            ERRORS=$((ERRORS + 1))
        else
            echo "  [SKIP]  $VAR_NAME - Not set (optional)"
        fi
    else
        # Maskiere Secrets
        if [[ "$VAR_NAME" == *"TOKEN"* ]] || [[ "$VAR_NAME" == *"KEY"* ]] || [[ "$VAR_NAME" == *"SECRET"* ]]; then
            echo "  [OK]    $VAR_NAME = ***"
        else
            echo "  [OK]    $VAR_NAME = $VALUE"
        fi
    fi
}

# Security Check
echo "Security Checks:"
if [ -n "$ANTHROPIC_API_KEY" ]; then
    echo "  [ERROR] ANTHROPIC_API_KEY is set - This is forbidden!"
    ERRORS=$((ERRORS + 1))
else
    echo "  [OK]    ANTHROPIC_API_KEY not set (correct)"
fi
echo ""

# Allgemeine Variablen (alle Rollen)
echo "Common Variables:"
check_var "CLAUDE_CODE_OAUTH_TOKEN" "required"
check_var "GITHUB_TOKEN" "required"
check_var "AGENT_ROLE" "optional"
check_var "TARGET_REPO" "optional"
check_var "TARGET_BRANCH" "optional"
check_var "TASK_PROMPT" "optional"
echo ""

# Runtime Variablen
echo "Runtime Variables:"
check_var "RUNTIME_REPO" "optional"
check_var "RUNTIME_BRANCH" "optional"
check_var "RUNTIME_DIR" "optional"
echo ""

# Rollenspezifische Variablen
case "$ROLE" in
    "project-manager")
        echo "Project Manager Variables:"
        check_var "SUPABASE_URL" "required"
        check_var "SUPABASE_KEY" "required"
        check_var "PROJECT_ID" "required"
        check_var "TRIGGERED_BY_TASK_ID" "optional"
        check_var "CONVERSATION_ID" "optional"
        ;;
    "developer")
        echo "Developer Variables:"
        check_var "STORY_ID" "optional"
        ;;
    "reviewer")
        echo "Reviewer Variables:"
        check_var "STORY_ID" "optional"
        check_var "PR_NUMBER" "optional"
        ;;
esac
echo ""

# Ergebnis
echo "----------------------------------------"
if [ $ERRORS -gt 0 ]; then
    echo "VALIDATION FAILED: $ERRORS error(s) found"
    exit 1
else
    echo "VALIDATION PASSED: All required variables set"
    exit 0
fi
