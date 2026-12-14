#!/usr/bin/env bash
set -euo pipefail

# Ensure XRDP launches XFCE for the Codespaces user.
printf '%s\n' 'startxfce4' > "$HOME/.xsession"
chmod 0644 "$HOME/.xsession"

# Codespaces containers do not necessarily run systemd; use the SysV service
# wrapper supplied by the Ubuntu xrdp package.
if command -v service >/dev/null 2>&1; then
  sudo service xrdp restart
else
  echo "The service command is unavailable; XRDP was not started." >&2
  exit 1
fi

echo "XRDP is running on TCP port 3389."
echo "Keep port 3389 private; connect to this machine through Tailscale."
