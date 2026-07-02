# 0ne Stack Installer

A reusable, mostly-automated setup for a Mac dev workstation. Run one command and it installs the
toolkit we use everywhere — skipping anything already present, so it's safe to run on a fresh machine
or an existing one.

## The stack

| Tool | Why |
|------|-----|
| Xcode Command Line Tools + git | Base build tools + version control |
| Homebrew | Package manager for everything below |
| Node.js | Runtime Claude Code needs (ships with npm) |
| bun | Fast JS/TS runtime we standardize on |
| Claude Code | The AI assistant engine ("Jarvis") |
| Cursor | AI code editor |
| Obsidian | Markdown app — the 0ne workspace front-end |

## Usage

**Install everything:**
```bash
curl -fsSL https://STACK_URL/install.sh | bash
```

**Dry run — see what's installed/missing, change nothing:**
```bash
curl -fsSL https://STACK_URL/install.sh | bash -s -- --check
```

**Read-before-run (recommended for `curl | bash` caution):**
```bash
curl -fsSL https://STACK_URL/install.sh -o install.sh
less install.sh          # read it
bash install.sh
```

Replace `STACK_URL` with the deployed domain (see Deploy below).

## Why it's safe to re-run

Every install is guarded by a check first (`command -v`, `brew list`, or an app-folder test). If a tool
is already there, the script reports `✓ Already installed` and moves on. It never uninstalls, never
`rm`s anything, and only uses `sudo` where Apple's own installers (Command Line Tools, Homebrew) require it.

## Works on both chip types

The script detects Intel vs Apple Silicon and points Homebrew at the correct prefix
(`/usr/local` on Intel like the 2015 MacBook Pro, `/opt/homebrew` on Apple Silicon).

## Add a tool to the stack

Edit `site/install.sh`:

- **Homebrew formula (CLI tool):**
  ```bash
  ensure_formula <command-name> <brew-formula> "Label (why)"
  ```
- **Homebrew cask (GUI app):**
  ```bash
  ensure_cask <cask-name> "Label (why)" "AppName.app"
  ```

Then add a matching `<li>` row to the "What gets installed" list in `site/index.html`.

## Deploy (static site on Vercel)

The `site/` folder is a static site. From this project directory:
```bash
cd site
vercel --prod
```
After deploy, replace every `STACK_URL` placeholder in `index.html` and `README.md` with the live
domain so the copy-paste command points at the real `install.sh`.

## Files

```
Stack Installer (Jul 2026)/
├── site/
│   ├── install.sh   ← the installer (also served for curl | bash)
│   └── index.html   ← the install website
├── README.md
├── CLAUDE.md        ← instructions for future Claude sessions
└── BUILD-STATE.md   ← session tracking
```
