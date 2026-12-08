#!/bin/bash
# Set up this project on macOS. Safe to run again.
# It never asks for, reads out or stores keys: you enter those in "hermes setup".
#
#   scripts/install.sh              install what is missing (asks before each change)
#   scripts/install.sh --check      only report, change nothing
#   scripts/install.sh --with-spike also install the M3 approval test plugin
#   scripts/install.sh --with-rules also add the working rules to ~/.hermes/SOUL.md
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
HERMES_URL="https://hermes-agent.nousresearch.com/install.sh"
HERMES_DIR="$HOME/.hermes"
CHECK=0
SPIKE=0
RULES=0
TODO=0

for arg in "$@"; do
  case "$arg" in
    --check) CHECK=1 ;;
    --with-spike) SPIKE=1 ;;
    --with-rules) RULES=1 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

ok()   { echo "  [ok]   $*"; }
todo() { echo "  [todo] $*"; TODO=1; }
die()  { echo "  [stop] $*" >&2; exit 1; }
confirm() {
  [ "$CHECK" -eq 0 ] || return 1
  local answer=""
  read -r -p "  $1 [y/N] " answer || true
  [ "$answer" = "y" ] || [ "$answer" = "Y" ]
}

[ "$(uname -s)" = "Darwin" ] || die "This script is for macOS."
[ "$(id -u)" -ne 0 ] || die "Do not run this with sudo."
export PATH="$PATH:$HOME/.local/bin"

echo "1. Tools"
command -v git >/dev/null 2>&1 || die "git is missing. Run: xcode-select --install"
ok "git"
if command -v gitleaks >/dev/null 2>&1; then
  ok "gitleaks"
elif command -v brew >/dev/null 2>&1 && confirm "Install gitleaks with Homebrew?"; then
  brew install gitleaks
  ok "gitleaks installed"
else
  todo "install gitleaks (brew install gitleaks); commits are blocked without it"
fi

echo "2. Git hooks"
if [ "$(git -C "$REPO" config core.hooksPath || true)" = ".githooks" ]; then
  ok "secret scan runs on commit and push"
elif confirm "Turn on the secret-scanning git hooks for this clone?"; then
  git -C "$REPO" config core.hooksPath .githooks
  ok "hooks on"
else
  todo "git config core.hooksPath .githooks"
fi

echo "3. Hermes Agent"
if command -v hermes >/dev/null 2>&1; then
  ok "hermes found"
elif confirm "Download the official Hermes installer so you can review it?"; then
  installer="$(mktemp -t hermes-install)"
  curl -fsSL --proto '=https' "$HERMES_URL" -o "$installer"
  echo "  Saved to: $installer"
  echo "  Read it now. Press q to leave the viewer."
  read -r -p "  Press Enter to open it " _ || true
  less "$installer"
  if confirm "Run this installer?"; then
    bash "$installer"
    hash -r
    if command -v hermes >/dev/null 2>&1; then
      ok "hermes installed"
    else
      todo "open a new Terminal window, then run this script again"
    fi
  else
    todo "Hermes not installed"
  fi
else
  todo "install Hermes (see docs/GETTING_STARTED.md)"
fi

echo "4. Safety settings"
[ -z "${HERMES_YOLO_MODE:-}" ] || todo "unset HERMES_YOLO_MODE: it skips approvals"
if [ -f "$HERMES_DIR/config.yaml" ] && awk '
    /^[^ #]/ { inside = ($1 == "approvals:") }
    inside && $1 == "mode:" && $2 ~ /off/ { found = 1 }
    END { exit !found }' "$HERMES_DIR/config.yaml"; then
  todo "approvals.mode is off in $HERMES_DIR/config.yaml: set it to manual"
else
  ok "approvals are not switched off in the config file"
fi
if [ -f "$HERMES_DIR/.env" ]; then
  if [ "$CHECK" -eq 0 ]; then
    chmod 600 "$HERMES_DIR/.env"
    ok ".env is readable only by you"
  else
    ok ".env exists"
  fi
else
  todo "run: hermes setup (enter your keys there, never in this project)"
fi

if [ "$SPIKE" -eq 1 ]; then
  echo "5. Approval test plugin (M3)"
  if ! command -v hermes >/dev/null 2>&1; then
    todo "install Hermes first"
  elif confirm "Copy sdlc-spike into $HERMES_DIR/plugins and enable it?"; then
    mkdir -p "$HERMES_DIR/plugins/sdlc-spike"
    cp "$REPO/spike/sdlc-spike/plugin.yaml" "$REPO/spike/sdlc-spike/__init__.py" "$HERMES_DIR/plugins/sdlc-spike/"
    hermes plugins enable sdlc-spike
    ok "plugin enabled; restart the gateway, then follow spike/README.md"
  else
    todo "plugin not installed"
  fi
fi

if [ "$RULES" -eq 1 ]; then
  echo "6. Working rules (plan approval and testing evidence)"
  soul="$HERMES_DIR/SOUL.md"
  if confirm "Add or update the rules in $soul?"; then
    mkdir -p "$HERMES_DIR"
    touch "$soul"
    if grep -q "sdlc-rules:start" "$soul" && ! grep -q "sdlc-rules:end" "$soul"; then
      todo "$soul has a broken rules block; fix it by hand"
    else
      cp "$soul" "$soul.bak"
      # keep everything outside the old block, then append the current one
      awk '/sdlc-rules:start/ {skip=1} !skip {print} /sdlc-rules:end/ {skip=0}' "$soul.bak" > "$soul"
      cat "$REPO/hermes/soul-rules.md" >> "$soul"
      ok "rules added (previous file saved as SOUL.md.bak); restart the gateway"
    fi
  else
    todo "rules not added"
  fi
fi

echo
if [ "$TODO" -eq 0 ]; then
  echo "Ready. Next: docs/GETTING_STARTED.md, step 3."
else
  echo "Some items are still marked [todo]."
fi
