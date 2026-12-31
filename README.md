<img src="assets/banner.jpg" alt="Agent config banner" width="100%">

# My agent setup

My personal config for coding agents (Claude Code, Codex, Pi), kept in one versioned folder.

It follows the existing conventions: [`AGENTS.md`](https://agents.md) for instructions and [Agent Skills](https://agentskills.io) for skills. A small script links everything into each harness, so a skill or rule I add once works everywhere.

## What's inside

| Path | What it is | Linked to |
| --- | --- | --- |
| `AGENTS.md` | Global instructions | `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.pi/agent/AGENTS.md` |
| `skills/` | Skills, one folder each | `~/.claude/skills/<name>` (Pi and Codex read `~/.agents/skills` directly) |
| `agents/` | Subagents | `~/.claude/agents` |
| `commands/` | Slash commands and prompts | `~/.claude/commands`, `~/.pi/agent/prompts` |

## Setup

On a new machine:

```sh
git clone https://github.com/kyu-dev/.agents.git ~/.agents
~/.agents/scripts/sync-harness.sh
```

## Sync

Run it after adding or removing a skill. It's safe to run anytime.

```sh
sync-harness
```

It does four things:

- links everything into each harness;
- moves skills installed straight into `~/.claude/skills` back here;
- removes broken links;
- reports conflicts and invalid skills.

To also clean up skills that still exist in Langfuse but no longer here (asks before deleting):

```sh
sync-harness --prune-langfuse
```

## Third-party skills

```sh
npx skills add <owner/repo> -s <skill>
sync-harness
```

`.skill-lock.json` is managed by the `skills` CLI, so don't edit it by hand.
