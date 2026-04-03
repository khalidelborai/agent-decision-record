#!/bin/bash
# AgDR Setup Script
# Installs Agent Decision Record integrations into your project.
#
# Usage:
#   ./setup.sh --target /path/to/project --cursor --copilot --git-hooks
#   ./setup.sh --target . --all
#   ./setup.sh --all          # defaults to current directory
#
# Options:
#   --target DIR       Target project directory (default: current directory)
#   --claude-code      Install Claude Code skill (.claude/commands/)
#   --codex            Install Codex skill (.agents/skills/)
#   --cursor           Install Cursor rules (.cursor/rules/)
#   --copilot          Install GitHub Copilot instructions (.github/)
#   --windsurf         Install Windsurf rules (.windsurf/rules/)
#   --git-hooks        Install pre-commit hook (.git/hooks/)
#   --all              Install all integrations
#   --help             Show this help message

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="."
TOOLS=()
INSTALLED=()

usage() {
    sed -n '2,/^[^#]/{ /^#/s/^# \?//p }' "$0"
    exit 0
}

log_ok() { echo "  ✓ $1"; }
log_skip() { echo "  ✗ $1 (skipped)"; }
log_info() { echo "  ℹ $1"; }

install_claude_code() {
    mkdir -p "$TARGET_DIR/.claude/commands"
    cp "$SCRIPT_DIR/commands/decide.md" "$TARGET_DIR/.claude/commands/decide.md"
    log_ok "Created .claude/commands/decide.md"
    log_info "Use: /decide which testing framework to use"
    log_info "Or install as plugin: /plugin marketplace add me2resh/agent-decision-record"
    INSTALLED+=("claude-code")
}

install_codex() {
    mkdir -p "$TARGET_DIR/.agents/skills/agdr-decide"
    cp "$SCRIPT_DIR/tools/codex/agdr-decide/SKILL.md" "$TARGET_DIR/.agents/skills/agdr-decide/SKILL.md"
    log_ok "Created .agents/skills/agdr-decide/SKILL.md"
    log_info "Use: \$agdr-decide which testing framework to use"
    INSTALLED+=("codex")
}

install_cursor() {
    mkdir -p "$TARGET_DIR/.cursor/rules"
    cp "$SCRIPT_DIR/tools/cursor/agdr.mdc" "$TARGET_DIR/.cursor/rules/agdr.mdc"
    log_ok "Created .cursor/rules/agdr.mdc"
    INSTALLED+=("cursor")
}

install_copilot() {
    mkdir -p "$TARGET_DIR/.github/instructions"
    cp "$SCRIPT_DIR/tools/copilot/copilot-instructions.md" "$TARGET_DIR/.github/copilot-instructions.md"
    cp "$SCRIPT_DIR/tools/copilot/agdr.instructions.md" "$TARGET_DIR/.github/instructions/agdr.instructions.md"
    log_ok "Created .github/copilot-instructions.md"
    log_ok "Created .github/instructions/agdr.instructions.md"
    INSTALLED+=("copilot")
}

install_windsurf() {
    mkdir -p "$TARGET_DIR/.windsurf/rules"
    cp "$SCRIPT_DIR/tools/windsurf/agdr.md" "$TARGET_DIR/.windsurf/rules/agdr.md"
    log_ok "Created .windsurf/rules/agdr.md"
    INSTALLED+=("windsurf")
}

install_git_hooks() {
    if [ ! -d "$TARGET_DIR/.git" ]; then
        log_skip "No .git directory found — initialize git first"
        return
    fi
    mkdir -p "$TARGET_DIR/.git/hooks"
    if [ -f "$TARGET_DIR/.git/hooks/pre-commit" ]; then
        log_skip "Pre-commit hook already exists — back up or remove it first"
        return
    fi
    cp "$SCRIPT_DIR/tools/git-hooks/pre-commit-agdr-check.sh" "$TARGET_DIR/.git/hooks/pre-commit"
    chmod +x "$TARGET_DIR/.git/hooks/pre-commit"
    log_ok "Created .git/hooks/pre-commit"
    INSTALLED+=("git-hooks")
}

install_docs() {
    if [ -d "$TARGET_DIR/docs/agdr" ]; then
        return
    fi
    mkdir -p "$TARGET_DIR/docs/agdr"
    cat > "$TARGET_DIR/docs/agdr/README.md" << 'EOF'
# Agent Decision Records

This directory contains Agent Decision Records (AgDR) for this project.

| ID | Decision | Status | Date |
|----|----------|--------|------|
| — | — | — | — |

## Creating a New AgDR

Use your AI tool's AgDR integration, or create manually:

1. Find the next ID: `ls AgDR-*.md 2>/dev/null | sort -V | tail -1`
2. Copy the template from [agdr-template.md](https://github.com/me2resh/agent-decision-record/blob/main/agdr-template.md)
3. Save as `AgDR-{NNNN}-{slug}.md`

Reference: https://github.com/me2resh/agent-decision-record
EOF
    log_ok "Created docs/agdr/ with starter README"
}

# Parse arguments
if [ $# -eq 0 ]; then
    usage
fi

while [ $# -gt 0 ]; do
    case "$1" in
        --target)
            if [ -z "${2:-}" ] || [[ "$2" == --* ]]; then
                echo "Error: --target requires a directory argument"
                exit 1
            fi
            TARGET_DIR="$2"
            shift 2
            ;;
        --claude-code) TOOLS+=("claude-code"); shift ;;
        --codex)       TOOLS+=("codex"); shift ;;
        --cursor)      TOOLS+=("cursor"); shift ;;
        --copilot)     TOOLS+=("copilot"); shift ;;
        --windsurf)    TOOLS+=("windsurf"); shift ;;
        --git-hooks)   TOOLS+=("git-hooks"); shift ;;
        --all)         TOOLS=("claude-code" "codex" "cursor" "copilot" "windsurf" "git-hooks"); shift ;;
        --help)        usage ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

if [ ${#TOOLS[@]} -eq 0 ]; then
    echo "Error: No tools specified. Use --all or pick specific tools."
    echo "Run ./setup.sh --help for usage."
    exit 1
fi

# Resolve target
RESOLVED="$(cd "$TARGET_DIR" 2>/dev/null && pwd)" || {
    echo "Error: Target directory does not exist: $TARGET_DIR"
    exit 1
}
TARGET_DIR="$RESOLVED"

echo ""
echo "AgDR Setup"
echo "────────────────────────────────"
echo "  Source: $SCRIPT_DIR"
echo "  Target: $TARGET_DIR"
echo ""

# Install selected tools
for tool in "${TOOLS[@]}"; do
    case "$tool" in
        claude-code) install_claude_code ;;
        codex)       install_codex ;;
        cursor)      install_cursor ;;
        copilot)     install_copilot ;;
        windsurf)    install_windsurf ;;
        git-hooks)   install_git_hooks ;;
    esac
done

# Always create docs/agdr/ if any tool was installed
if [ ${#INSTALLED[@]} -gt 0 ]; then
    install_docs
fi

echo ""
echo "Done! AgDR installed for: $(IFS=', '; echo "${INSTALLED[*]}")"
echo ""
