#!/usr/bin/env bash
set -Eeuo pipefail

GREEN='\033[1;32m'; CYAN='\033[1;36m'; YELLOW='\033[1;33m'; RED='\033[1;31m'; RESET='\033[0m'
say() { printf "\n${CYAN}▶ %s${RESET}\n" "$1"; }
fail() { printf "\n${RED}✖ %s${RESET}\n" "$1" >&2; exit 1; }
need_sudo() { command -v sudo >/dev/null 2>&1 || fail "sudo is required in this Codespace."; }

clear 2>/dev/null || true
printf "${CYAN}"
cat <<'BANNER'
╔════════════════════════════════════════════════════════════╗
║                 IM-LINUX  •  ONE-CLICK RDP                ║
║                XFCE  +  Tailscale  +  XRDP                ║
╚════════════════════════════════════════════════════════════╝
BANNER
printf "${RESET}\n"

need_sudo
command -v apt-get >/dev/null 2>&1 || fail "This installer expects an Ubuntu/Debian Codespace."
[[ -c /dev/net/tun ]] || fail "/dev/net/tun is unavailable. Tailscale needs TUN access; this Codespace must be created/rebuilt with the repository's .devcontainer/devcontainer.json settings."

say "Installing desktop, XRDP, and required tools"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  ca-certificates curl openssl xfce4 xfce4-goodies xrdp xorgxrdp dbus-x11 x11-xserver-utils python3
sudo adduser xrdp ssl-cert >/dev/null 2>&1 || true
sudo install -d -m 0755 /etc/xrdp
printf '#!/bin/sh\nexec startxfce4\n' | sudo tee /etc/xrdp/startwm.sh >/dev/null
sudo chmod 0755 /etc/xrdp/startwm.sh

say "Installing Tailscale automatically (if needed)"
if ! command -v tailscale >/dev/null 2>&1; then
  curl -fsSL https://tailscale.com/install.sh | sh
fi
command -v tailscale >/dev/null 2>&1 || fail "Tailscale installation did not complete."

say "Starting Tailscale"
if ! tailscale status >/dev/null 2>&1; then
  sudo service tailscaled start >/dev/null 2>&1 || true
fi
for _ in $(seq 1 15); do
  tailscale status >/dev/null 2>&1 && break
  sleep 1
done
if ! tailscale ip -4 2>/dev/null | grep -Eq '^[0-9]+\.'; then
  printf "${YELLOW}Authorize this Codespace in your Tailscale account using the sign-in link below.${RESET}\n"
  sudo tailscale up --accept-routes
fi
TS_IP="$(tailscale ip -4 2>/dev/null | head -n1 | tr -d '[:space:]')"
[[ "$TS_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "No Tailscale IPv4 address was assigned. Check 'sudo tailscale status'."

say "Creating a new RDP password"
RDP_PASSWORD="$(openssl rand -hex 18)"
printf 'codespace:%s\n' "$RDP_PASSWORD" | sudo chpasswd

say "Starting XFCE and XRDP"
printf '%s\n' 'startxfce4' > "$HOME/.xsession"
chmod 0644 "$HOME/.xsession"
sudo service xrdp restart
sleep 2
sudo service xrdp status >/dev/null 2>&1 || fail "XRDP did not start. Try: sudo service xrdp status"

RDP_FILE="$PWD/im-linux.rdp"
cat > "$RDP_FILE" <<RDP
full address:s:${TS_IP}:3389
username:s:codespace
prompt for credentials:i:1
screen mode id:i:2
use multimon:i:0
session bpp:i:32
compression:i:1
RDP

# Serve only the RDP file on a private Codespaces-forwarded port.
DOWNLOAD_DIR="$(mktemp -d)"
cp "$RDP_FILE" "$DOWNLOAD_DIR/im-linux.rdp"
if command -v fuser >/dev/null 2>&1; then fuser -k 8000/tcp >/dev/null 2>&1 || true; fi
nohup python3 -m http.server 8000 --bind 0.0.0.0 --directory "$DOWNLOAD_DIR" > /tmp/im-linux-rdp-download.log 2>&1 &
echo $! > /tmp/im-linux-rdp-download.pid
sleep 1

printf "\n${GREEN}╔══════════════════════ READY ════════════════════════════╗${RESET}\n"
printf "${GREEN}║${RESET}  Tailscale IP : ${CYAN}%-40s${RESET}${GREEN}║${RESET}\n" "$TS_IP"
printf "${GREEN}║${RESET}  RDP port     : ${CYAN}%-40s${RESET}${GREEN}║${RESET}\n" "3389 (Tailscale only)"
printf "${GREEN}║${RESET}  Username     : ${CYAN}%-40s${RESET}${GREEN}║${RESET}\n" "codespace"
printf "${GREEN}║${RESET}  Password     : ${YELLOW}%-40s${RESET}${GREEN}║${RESET}\n" "$RDP_PASSWORD"
printf "${GREEN}╚══════════════════════════════════════════════════════════╝${RESET}\n"

if [[ -n "${CODESPACE_NAME:-}" ]]; then
  DOWNLOAD_URL="https://${CODESPACE_NAME}-8000.app.github.dev/im-linux.rdp"
  printf "\n${GREEN}CLICK TO DOWNLOAD THE RDP FILE:${RESET}\n${CYAN}%s${RESET}\n" "$DOWNLOAD_URL"
  printf "If the link asks for port access, keep port 8000 private and open it while signed in to GitHub.\n"
else
  printf "\nRDP file created at: %s\n" "$RDP_FILE"
  printf "Download it from the Codespace Explorer.\n"
fi
printf "\nOpen the downloaded .rdp file on Windows; enter the password shown above.\n"
printf "${YELLOW}Keep this Codespace running and connect Windows to the same Tailscale network. Never make port 3389 public.${RESET}\n\n"
