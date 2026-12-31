<p align="center"><img src="assets/banner.jpg" alt=".agents" width="720"></p>

<h1 align="center">~/.agents</h1>

<p align="center">One folder for all my agent config, shared by every harness.</p>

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
