# BUILD-STATE — Stack Installer

**Last Updated:** 2026-07-01
**Status:** v1 built + verified locally; deploy pending Youbel's domain choice.

## Done
- [x] `site/install.sh` — idempotent installer (CLT/git, Homebrew, node, bun, Claude Code, Cursor, Obsidian)
- [x] Intel vs Apple Silicon detection + brew prefix
- [x] `--check` dry-run mode
- [x] `site/index.html` — install website with copy-paste one-liner + per-tool explanations
- [x] README + CLAUDE.md scaffold
- [x] `bash -n` syntax check + `--check` run locally

## Next Session Focus
- Deploy `site/` to Vercel (needs Youbel's domain: subdomain of bluerealtor.com vs vercel.app URL)
- Replace `STACK_URL` placeholders with the live domain
- Run the real installer end-to-end on the 2015 MBP (the Jarvis machine)

## Blockers
- Deploy domain not chosen yet (outward-facing → waiting on Youbel)

## Key Files to Read
- `site/install.sh`, `site/index.html`, `README.md`
