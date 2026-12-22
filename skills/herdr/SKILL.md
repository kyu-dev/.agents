---
name: herdr
description: "Drive the Herdr desktop app (window, spaces, tabs, panes) and herdr-core (hc: persistent terminals and coding agents). Use when the user mentions Herdr, or asks to open/split a pane, tab or space, or to start, read, message or wait on another agent or program in a terminal, while HC_TERMINAL_ID is set."
---

# Herdr (desktop app + hc)

Check you run inside Herdr:

```bash
test -n "${HC_TERMINAL_ID:-}"
```

If it fails, say you are not in a Herdr terminal and stop.

The real instructions ship with the installed binaries and follow every update. Before the first command, read the one that fits, in full:

```bash
herdr-app --skill
hc --skill
```

- `herdr-app`: what the person sees (spaces, tabs, panes, focus). `herdr-app ls`, `herdr-app status`, `herdr-app commands`, `herdr-app do <command> ...`.
- `hc`: starting, reading, messaging, waiting on and cleaning up terminals and agents.

Rules:

- Never run bare `herdr-app` (it opens the window) or bare `hc` (it attaches).
- Never stop, signal or restart the app or herdr-core.
- `$HC_TERMINAL_ID` is your terminal address, not a pane ID. Get pane IDs from `herdr-app ls`.
- Create spaces and tabs only when asked; keep focus with `--focus false` for background work.
- The `herdr` CLI and `HERDR_ENV` belong to the older terminal multiplexer: do not use them.
