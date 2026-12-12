<img src="assets/robot.gif" alt="Pixel-art robot stamping skills on a conveyor belt" width="100%">

# ~/.agents

One place for my agent config: skills, global instructions, subagents and commands.
Every harness reads it through symlinks created by `scripts/sync-harness.sh`.

```
AGENTS.md       → ~/.claude/CLAUDE.md, ~/.pi/agent/AGENTS.md
skills/<name>/  → ~/.claude/skills/<name>   (pi, Codex… read ~/.agents/skills directly)
agents/         → ~/.claude/agents
commands/       → ~/.claude/commands, ~/.pi/agent/prompts
```

## Usage

```sh
git clone <repo> ~/.agents && ~/.agents/scripts/sync-harness.sh   # new machine
sync-harness                                               # after adding a skill
```

`sync-harness` links everything, moves skills installed straight into `~/.claude/skills`
back here, removes broken links, and reports conflicts. Safe to run anytime.

`sync-harness --prune-langfuse` also lists the skills that exist in Langfuse but no longer here,
and deletes them after confirmation.

## Third-party skills

```sh
npx skills add <owner/repo> -s <skill>
sync-harness
```

`.skill-lock.json` is managed by the `skills` CLI — don't edit it.
