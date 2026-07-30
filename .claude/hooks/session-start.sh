#!/bin/bash
# Claude Code SessionStart hook — Personal AI Dev Studio
# Loads project context at session start. Outputs context to stdout, which
# Claude sees when a session begins.

echo "=== Personal AI Dev Studio — Session Context ==="

BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [ -n "$BRANCH" ]; then
    echo "Branch: $BRANCH"
    echo ""
    echo "Recent commits:"
    git log --oneline -5 2>/dev/null | while read -r line; do
        echo "  $line"
    done
fi

STATE_FILE="production/session-state/active.md"
if [ -f "$STATE_FILE" ]; then
    echo ""
    echo "=== ACTIVE SESSION STATE DETECTED ==="
    echo "A previous session left state at: $STATE_FILE"
    echo "Read this file to recover context and continue where you left off."
    echo ""
    echo "Quick summary:"
    head -20 "$STATE_FILE" 2>/dev/null
    TOTAL_LINES=$(wc -l < "$STATE_FILE" 2>/dev/null)
    if [ "$TOTAL_LINES" -gt 20 ]; then
        echo "  ... ($TOTAL_LINES total lines — read the full file to continue)"
    fi
    echo "=== END SESSION STATE PREVIEW ==="
fi

MEMORY_INDEX="memory/MEMORY.md"
if [ -f "$MEMORY_INDEX" ]; then
    echo ""
    echo "=== PROJECT MEMORY INDEX ==="
    cat "$MEMORY_INDEX"
    echo "=== END PROJECT MEMORY INDEX ==="
fi

echo "==================================="
echo "Tip: run /start for full guided onboarding (loads CLAUDE.md, directives,"
echo "session-log, project-overview, and lists available skills)."
exit 0
