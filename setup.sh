#!/bin/sh
# One-shot Rex setup for a Linux workspace (no sudo). Safe to rerun; it also upgrades Rex.
set -eu
DIR=$(cd "$(dirname "$0")" && pwd)
export PATH="$HOME/.local/bin:$PATH"

# 1. Install or upgrade Rex with the official script (user mode: ~/.local/bin, no sudo)
curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh -s -- --user

# 2. Make sure ~/.local/bin is on PATH for new shells
grep -q 'local/bin' "$HOME/.bashrc" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"

# 3. Start a persistent server. Use systemd when it's available, otherwise start one directly.
if rex server install >/dev/null 2>&1; then echo "rex server installed as a user service"; else
	rex server status >/dev/null 2>&1 || rex server start
fi

# 4. QR code helper used by pair-iphone.sh
[ -x "$DIR/.venv/bin/python" ] || { python3 -m venv "$DIR/.venv" && "$DIR/.venv/bin/pip" -q install "qrcode[pil]"; }

rex version | head -1
echo "Done. Now run: $DIR/pair-iphone.sh open"
