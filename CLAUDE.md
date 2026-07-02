# Stack Installer — Project Instructions

Reusable Mac dev-workstation installer: a static site (`site/index.html`) that hands out a
`curl | bash` one-liner pointing at `site/install.sh`. Built for setting up new machines (started
with Youbel's factory-fresh 2015 Intel MacBook Pro for the "Jarvis" build).

## Key files
- `site/install.sh` — the engine. Idempotent (checks before installing). `--check` = dry run.
- `site/index.html` — the install website (self-contained, inline CSS/JS).
- `README.md` — usage + how to extend the stack.

## Ground rules
- **Idempotent always.** Every new tool must be guarded (`ensure_formula` / `ensure_cask` or a
  `command -v` check). Re-running must never error or duplicate.
- **No destructive commands.** No `rm -rf`, no disk ops, sudo only where Apple/Homebrew require it.
- **Support Intel AND Apple Silicon** — keep the `BREW_PREFIX` detection intact.
- **`STACK_URL` is a placeholder** — replaced with the live Vercel domain at deploy time.
- Deploy target: **Vercel** (account youbel-png), never Cloudflare.
- Verify shell changes with `bash -n site/install.sh` and by running `--check` mode locally.

## The stack (keep index.html list in sync with install.sh)
Xcode CLT/git · Homebrew · Node · bun · Claude Code · Cursor · Obsidian
