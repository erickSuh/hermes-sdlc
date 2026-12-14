#!/bin/bash
# Set up this project on macOS. Safe to run again.
# It never asks for, reads out or stores keys: you enter those in "hermes setup".
#
#   scripts/install.sh              install what is missing (asks before each change)
#   scripts/install.sh --check      only report, change nothing
#   scripts/install.sh --with-spike also install the M3 approval test plugin
#   scripts/install.sh --with-rules also add the working rules to ~/.hermes/SOUL.md
#                                   and install the dispatch-build-pipeline skill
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
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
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
# Prints approvals.mode from a Hermes config file, or nothing if it is not clearly set.
approvals_mode() {
  [ -f "$1" ] || return 0
  awk '
    /^[^ \t#]/ { inside = 0 }
    /^approvals:[ \t]*(#.*)?$/ { inside = 1; indent = 0; mode = ""; next }
    /^approvals:/ { mode = "" }
    inside && /^[ \t]+[^ \t#]/ {
      match($0, /^[ \t]+/)
      if (!indent) indent = RLENGTH
      if (RLENGTH == indent && $1 == "mode:") { mode = $2; gsub(/["\047]/, "", mode) }
    }
    END { print mode }' "$1"
}

[ -z "${HERMES_YOLO_MODE:-}" ] || todo "unset HERMES_YOLO_MODE: it skips approvals"
if ! command -v hermes >/dev/null 2>&1; then
  todo "after installing Hermes, run this again to check approvals"
else
  if [ "$(approvals_mode "$HERMES_DIR/config.yaml")" != "manual" ] &&
      confirm "Set approvals.mode to manual? (Hermes defaults to smart, which approves some commands itself)"; then
    hermes config set approvals.mode manual
  fi
  if [ "$(approvals_mode "$HERMES_DIR/config.yaml")" = "manual" ]; then
    ok "approvals.mode is manual"
  else
    todo "run: hermes config set approvals.mode manual"
  fi
  for config in "$HERMES_DIR"/profiles/*/config.yaml; do
    [ -f "$config" ] || continue
    name="$(basename "$(dirname "$config")")"
    [ "$(approvals_mode "$config")" = "manual" ] || todo "run: hermes -p $name config set approvals.mode manual"
  done
fi
if [ -f "$HERMES_DIR/.env" ]; then
  # shellcheck disable=SC2012
  if [ "$(ls -lL "$HERMES_DIR/.env" | cut -c5-10)" = "------" ]; then
    ok ".env is readable only by you"
  elif confirm "Make ~/.hermes/.env readable only by you?"; then
    chmod 600 "$HERMES_DIR/.env"
    ok ".env is readable only by you"
  else
    todo "chmod 600 ~/.hermes/.env"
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
  echo "6. Working rules (plan, judges, approval, evidence)"
  soul="$HERMES_DIR/SOUL.md"
  if [ ! -f "$soul" ]; then
    # A file holding only the rules would replace Hermes' default identity.
    todo "$soul does not exist yet: run 'hermes chat' once, then run this again"
  elif grep -q "sdlc-rules:start" "$soul" && ! grep -q "sdlc-rules:end" "$soul"; then
    todo "$soul has a broken rules block; fix it by hand"
  elif confirm "Add or update the rules in $soul?"; then
    backup="$soul.bak.$(date +%Y%m%d-%H%M%S)"
    cp "$soul" "$backup"
    # keep everything outside the old block, then append the current one
    awk '/sdlc-rules:start/ {skip=1} !skip {print} /sdlc-rules:end/ {skip=0}' "$backup" > "$soul"
    cat "$REPO/hermes/soul-rules.md" >> "$soul"
    ok "rules added (previous file saved as $(basename "$backup")); restart the gateway"
  else
    todo "rules not added"
  fi

  echo "7. Build skill (dispatch-build-pipeline)"
  skill_src="$REPO/hermes/skills/dispatch-build-pipeline"
  skill_dst="$HERMES_DIR/skills/software-development/dispatch-build-pipeline"
  if [ -f "$skill_dst/SKILL.md" ] && diff -rq "$skill_src" "$skill_dst" >/dev/null 2>&1; then
    ok "skill is up to date"
  elif confirm "Install or update the skill in $skill_dst?"; then
    if [ -d "$skill_dst" ]; then
      # back up outside the skills folder, so Hermes does not load the old copy as a second skill
      skill_backup="$HERMES_DIR/backups/dispatch-build-pipeline.$(date +%Y%m%d-%H%M%S)"
      mkdir -p "$HERMES_DIR/backups"
      cp -R "$skill_dst" "$skill_backup"
      rm -rf "$skill_dst"
      ok "previous skill saved as $skill_backup"
    fi
    mkdir -p "$(dirname "$skill_dst")"
    cp -R "$skill_src" "$skill_dst"
    ok "skill installed; restart the gateway"
  else
    todo "skill not installed"
  fi
fi

echo
if [ "$TODO" -eq 0 ]; then
  echo "Ready. Next: docs/GETTING_STARTED.md, step 3."
else
  echo "Some items are still marked [todo]."
fi
