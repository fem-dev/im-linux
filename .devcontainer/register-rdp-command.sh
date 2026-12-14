#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "Could not locate the Codespace repository." >&2
  exit 1
}
mkdir -p "$HOME/.local/bin"
ln -sfn "$ROOT/.devcontainer/rdp" "$HOME/.local/bin/rdp"
chmod +x "$ROOT/.devcontainer/rdp" "$ROOT/.devcontainer/setup-rdp.sh"

for rc in "$HOME/.bashrc" "$HOME/.profile"; do
  touch "$rc"
  grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' "$rc" ||     printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
done

echo "The rdp command is installed. Open a new terminal or run: source ~/.bashrc"
