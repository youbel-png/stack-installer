#!/usr/bin/env bash
#
# 0ne Stack Installer — sets up a Mac dev workstation with the tools we use:
#   Xcode CLT/git · Homebrew · Node · bun · Claude Code · Cursor · Obsidian
#
# Safe to run more than once — it skips anything already installed.
#
# Usage:
#   curl -fsSL https://STACK_URL/install.sh | bash          # install everything
#   curl -fsSL https://STACK_URL/install.sh | bash -s -- --check   # dry run, changes nothing
#
# Or download it, read it, then run it:
#   curl -fsSL https://STACK_URL/install.sh -o install.sh && less install.sh && bash install.sh
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Pretty output helpers (so you can SEE what each step is doing and why)
# ---------------------------------------------------------------------------
BOLD=$'\033[1m'; DIM=$'\033[2m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'
BLUE=$'\033[34m'; RED=$'\033[31m'; RESET=$'\033[0m'

step()  { printf '\n%s▸ %s%s\n' "$BOLD$BLUE" "$1" "$RESET"; }   # what we're about to do
why()   { printf '  %s%s%s\n'   "$DIM" "$1" "$RESET"; }         # plain-English reason
ok()    { printf '  %s✓ %s%s\n' "$GREEN" "$1" "$RESET"; }       # success / already there
warn()  { printf '  %s! %s%s\n' "$YELLOW" "$1" "$RESET"; }      # heads-up
fail()  { printf '\n%s✗ %s%s\n' "$RED" "$1" "$RESET"; exit 1; } # stop

# ---------------------------------------------------------------------------
# Flags
# ---------------------------------------------------------------------------
DRY=0
for arg in "$@"; do
  case "$arg" in
    --check|--dry-run) DRY=1 ;;
    -h|--help)
      printf 'Usage: install.sh [--check]\n  --check   Report what is installed/missing without changing anything.\n'
      exit 0 ;;
    *) warn "Ignoring unknown argument: $arg" ;;
  esac
done

if [ "$DRY" -eq 1 ]; then
  printf '%s%s0ne Stack Installer — CHECK MODE (nothing will be installed)%s\n' "$BOLD" "$YELLOW" "$RESET"
else
  printf '%s%s0ne Stack Installer%s\n' "$BOLD" "$GREEN" "$RESET"
fi

# ---------------------------------------------------------------------------
# 0. This must be a Mac
# ---------------------------------------------------------------------------
step "Checking this is a macOS machine"
why  "Everything below uses Homebrew and macOS app installers."
if [ "$(uname -s)" != "Darwin" ]; then
  fail "This installer only runs on macOS."
fi
ok "macOS $(sw_vers -productVersion)"

# ---------------------------------------------------------------------------
# 1. Detect chip → decide where Homebrew lives
#    Apple Silicon (M1/M2/M3...) → /opt/homebrew
#    Intel (like the 2015 MacBook Pro) → /usr/local
# ---------------------------------------------------------------------------
step "Detecting processor type"
why  "Homebrew installs to a different folder on Intel vs Apple Silicon Macs."
if [ "$(uname -m)" = "arm64" ]; then
  BREW_PREFIX="/opt/homebrew"; ok "Apple Silicon → Homebrew at $BREW_PREFIX"
else
  BREW_PREFIX="/usr/local";    ok "Intel Mac → Homebrew at $BREW_PREFIX"
fi
BREW_BIN="$BREW_PREFIX/bin/brew"

# ---------------------------------------------------------------------------
# 2. Xcode Command Line Tools (gives us git + compilers Homebrew needs)
# ---------------------------------------------------------------------------
step "Xcode Command Line Tools (git + build tools)"
why  "Homebrew and git both need Apple's command line developer tools."
if xcode-select -p >/dev/null 2>&1 && command -v git >/dev/null 2>&1; then
  ok "Already installed ($(git --version))"
elif [ "$DRY" -eq 1 ]; then
  warn "MISSING — would run: xcode-select --install"
else
  warn "Opening Apple's installer — CLICK 'Install' in the popup window, then wait."
  xcode-select --install >/dev/null 2>&1 || true
  # Wait for the GUI install to finish (up to ~20 min), checking every 15s.
  printf '  waiting for Command Line Tools to finish installing'
  for _ in $(seq 1 80); do
    if xcode-select -p >/dev/null 2>&1 && command -v git >/dev/null 2>&1; then break; fi
    printf '.'; sleep 15
  done
  printf '\n'
  command -v git >/dev/null 2>&1 || fail "Command Line Tools not detected. Finish the popup install, then re-run."
  ok "Installed ($(git --version))"
fi

# ---------------------------------------------------------------------------
# 3. Homebrew (the app/package manager everything else uses)
# ---------------------------------------------------------------------------
step "Homebrew"
why  "The package manager that installs Node, bun, Cursor, and Obsidian."
if [ -x "$BREW_BIN" ] || command -v brew >/dev/null 2>&1; then
  ok "Already installed"
elif [ "$DRY" -eq 1 ]; then
  warn "MISSING — would install Homebrew from brew.sh"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Make brew available in THIS session, and persist it for future terminals.
  if [ -x "$BREW_BIN" ]; then
    eval "$("$BREW_BIN" shellenv)"
    if ! grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
      # shellcheck disable=SC2016
      printf '\neval "$(%s shellenv)"\n' "$BREW_BIN" >> "$HOME/.zprofile"
      ok "Added Homebrew to your PATH (~/.zprofile)"
    fi
  fi
  ok "Installed"
fi

# Ensure brew is usable for the rest of this script (no-op if already on PATH).
if ! command -v brew >/dev/null 2>&1 && [ -x "$BREW_BIN" ]; then
  eval "$("$BREW_BIN" shellenv)"
fi

# ---------------------------------------------------------------------------
# Reusable installers (each checks first — that's what makes re-runs safe)
# ---------------------------------------------------------------------------
ensure_formula() {  # $1 = command to look for, $2 = brew formula name, $3 = human label
  local cmd="$1" formula="$2" label="$3"
  step "$label"
  if command -v "$cmd" >/dev/null 2>&1; then
    ok "Already installed ($("$cmd" --version 2>/dev/null | head -n1))"
  elif [ "$DRY" -eq 1 ]; then
    warn "MISSING — would run: brew install $formula"
  else
    brew install "$formula" && ok "Installed"
  fi
}

ensure_cask() {  # $1 = cask name, $2 = human label, $3 = /Applications app name
  local cask="$1" label="$2" app="$3"
  step "$label"
  if [ -d "/Applications/$app" ] || brew list --cask "$cask" >/dev/null 2>&1; then
    ok "Already installed"
  elif [ "$DRY" -eq 1 ]; then
    warn "MISSING — would run: brew install --cask $cask"
  else
    brew install --cask "$cask" && ok "Installed"
  fi
}

# ---------------------------------------------------------------------------
# 4. Node (JavaScript runtime — Claude Code needs it, ships with npm)
# ---------------------------------------------------------------------------
ensure_formula node node "Node.js  ${DIM}(runtime Claude Code runs on; ships with npm)${RESET}"

# ---------------------------------------------------------------------------
# 5. bun (fast JS/TS runtime — our standard for scripts)
# ---------------------------------------------------------------------------
ensure_formula bun oven-sh/bun/bun "bun  ${DIM}(fast JS/TS runtime we standardize on)${RESET}"

# ---------------------------------------------------------------------------
# 6. Claude Code (the AI brain — installed globally via npm)
# ---------------------------------------------------------------------------
step "Claude Code  ${DIM}(the AI assistant / 'Jarvis' engine)${RESET}"
if command -v claude >/dev/null 2>&1; then
  ok "Already installed ($(claude --version 2>/dev/null | head -n1))"
elif [ "$DRY" -eq 1 ]; then
  warn "MISSING — would run: npm install -g @anthropic-ai/claude-code"
else
  npm install -g @anthropic-ai/claude-code && ok "Installed"
fi

# ---------------------------------------------------------------------------
# 7. Cursor (AI code editor)
# ---------------------------------------------------------------------------
ensure_cask cursor "Cursor  ${DIM}(AI code editor)${RESET}" "Cursor.app"

# ---------------------------------------------------------------------------
# 8. Obsidian (markdown app — the 0ne front-end)
# ---------------------------------------------------------------------------
ensure_cask obsidian "Obsidian  ${DIM}(markdown notes — the 0ne workspace)${RESET}" "Obsidian.app"

# ---------------------------------------------------------------------------
# Done — what to do next
# ---------------------------------------------------------------------------
if [ "$DRY" -eq 1 ]; then
  printf '\n%s%sCheck complete.%s Re-run without --check to install anything marked MISSING.\n' "$BOLD" "$YELLOW" "$RESET"
  exit 0
fi

printf '\n%s%sStack installed.%s Next steps:\n' "$BOLD" "$GREEN" "$RESET"
cat <<'NEXT'

  1. Open a NEW Terminal window (so the updated PATH loads), then verify:
       node --version && bun --version && claude --version

  2. Sign Claude Code in:
       claude
     Choose the Anthropic Console / API-key option (metered key), not the Pro login.

  3. Keep the Mac awake if it will run tasks unattended:
       System Settings → Battery → Options → "Prevent automatic sleeping…" = On

NEXT
