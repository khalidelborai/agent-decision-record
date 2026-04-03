# Installation Guide

Step-by-step instructions for adding AgDR to your project with each supported AI tool.

## One-Line Install

Run from your project directory — no clone needed:

```bash
curl -fsSL https://raw.githubusercontent.com/me2resh/agent-decision-record/main/install.sh | bash -s -- --all
```

Or pick specific tools:

```bash
curl -fsSL https://raw.githubusercontent.com/me2resh/agent-decision-record/main/install.sh | bash -s -- --cursor --copilot --git-hooks
```

## Local Setup (from clone)

```bash
git clone https://github.com/me2resh/agent-decision-record.git
cd agent-decision-record
./setup.sh --target /path/to/your/project --all
```

Run `./setup.sh --help` for all options.

## Claude Code

### Option A: Plugin (recommended)

```bash
/plugin marketplace add me2resh/agent-decision-record
/plugin install agent-decision-record@agent-decision-record
```

Then use:

```bash
/agent-decision-record:decide which testing framework to use
```

### Option B: Manual skill

```bash
mkdir -p .claude/commands
curl -o .claude/commands/decide.md \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/commands/decide.md
```

Then use:

```bash
/decide which testing framework to use
```

## Codex

Copy the skill folder to your project's `.agents/skills/` directory:

```bash
mkdir -p .agents/skills/agdr-decide
curl -o .agents/skills/agdr-decide/SKILL.md \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/codex/agdr-decide/SKILL.md
```

Then use:

```text
$agdr-decide which testing framework to use
```

## Cursor

### Modern format (`.cursor/rules/`)

```bash
mkdir -p .cursor/rules
curl -o .cursor/rules/agdr.mdc \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/cursor/agdr.mdc
```

The rule uses `alwaysApply: true` — it activates on every AI interaction automatically.

### Legacy format (`.cursorrules`)

```bash
curl -o .cursorrules \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/cursor/.cursorrules
```

## GitHub Copilot

### Repository-wide instructions

```bash
mkdir -p .github
curl -o .github/copilot-instructions.md \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/copilot/copilot-instructions.md
```

Auto-loaded for all Copilot interactions in the repository.

### Path-specific instructions (for `docs/agdr/` files)

```bash
mkdir -p .github/instructions
curl -o .github/instructions/agdr.instructions.md \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/copilot/agdr.instructions.md
```

Activates only when Copilot works with files matching the `applyTo` glob (`docs/agdr/**`).

## Windsurf

```bash
mkdir -p .windsurf/rules
curl -o .windsurf/rules/agdr.md \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/windsurf/agdr.md
```

Uses `trigger: always_on` — activates on every Cascade interaction.

## System Prompts (any AI)

For AI tools without a rules system, add to your assistant's system prompt or context:

```
Before making any technical decision (choosing libraries, patterns, or architecture),
create an AgDR document following the template at:
https://github.com/me2resh/agent-decision-record
```

For the full enforcement prompt with decision detection patterns, see [tools/system-prompts/agdr-enforcement.md](tools/system-prompts/agdr-enforcement.md).

## Git Hooks

Add a pre-commit hook to flag PRs with undocumented decisions:

```bash
curl -o .git/hooks/pre-commit \
  https://raw.githubusercontent.com/me2resh/agent-decision-record/main/tools/git-hooks/pre-commit-agdr-check.sh
chmod +x .git/hooks/pre-commit
```

## AgDR Review Checklist

For reviewing AgDRs during pull requests or audits, see [agdr-review.md](agdr-review.md).
