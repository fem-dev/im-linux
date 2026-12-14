#!/usr/bin/env bash
set -Eeuo pipefail

GREEN='\033[1;32m'; CYAN='\033[1;36m'; YELLOW='\033[1;33m'; RED='\033[1;31m'; RESET='\033[0m'
say() { printf "\n${CYAN}▶ %s${RESET}\n" "$1"; }
fail() { printf "\n${RED}✖ %s${RESET}\n" "$1" >&2; exit 1; }

clear 2>/dev/null || true
printf "${CYAN}"
cat <<'BANNER'
╔══════════════════════════════════════════════════════╗
║              IM-LINUX  •  RDP SETUP                 ║
║             XFCE  +  Tailscale  +  XRDP             ║
╚══════════════════════════════════════════════════════╝
BANNER
printf "${RESET}\n"

[[ -x /usr/bin/openssl ]] || fail "OpenSSL is missing. Rebuild the Codespace using the repository devcontainer first."
command -v tailscale >/dev/null 2>&1 || fail "Tailscale is not installed. Run 'Codespaces: Rebuild Container' first so the Tailscale devcontainer feature is installed."
[[ -c /dev/net/tun ]] || fail "/dev/net/tun is unavailable in this Codespace. Tailscale's Codespaces feature requires TUN support."

say "Checking Tailscale connection"
if ! tailscale ip -4 2>/dev/null | grep -Eq '^[0-9]+\.'; then
  printf "${YELLOW}This Codespace needs Tailscale authorization. A sign-in link will appear below.${RESET}\n"
  sudo tailscale up --accept-routes
fi

TS_IP="$(tailscale ip -4 2>/dev/null | head -n1 | tr -d '[:space:]')"
[[ "$TS_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Could not obtain a Tailscale IPv4 address. Check 'tailscale status' and try again."

say "Creating a fresh login password"
RDP_PASSWORD="$(openssl rand -hex 18)"
printf 'codespace:%s\n' "$RDP_PASSWORD" | sudo chpasswd

say "Starting the XFCE remote desktop"
printf '%s\n' 'startxfce4' > "$HOME/.xsession"
chmod 0644 "$HOME/.xsession"
sudo service xrdp restart
sleep 1
sudo service xrdp status >/dev/null 2>&1 || fail "XRDP did not start. Check: sudo journalctl -u xrdp --no-pager -n 60"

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

printf "\n${GREEN}╔════════════════════ CONNECTION READY ════════════════════╗${RESET}\n"
printf "${GREEN}║${RESET}  Tailscale IP : ${CYAN}%-39s${RESET}${GREEN}║${RESET}\n" "$TS_IP"
printf "${GREEN}║${RESET}  RDP port     : ${CYAN}%-39s${RESET}${GREEN}║${RESET}\n" "3389"
printf "${GREEN}║${RESET}  Username     : ${CYAN}%-39s${RESET}${GREEN}║${RESET}\n" "codespace"
printf "${GREEN}║${RESET}  Password     : ${YELLOW}%-39s${RESET}${GREEN}║${RESET}\n" "$RDP_PASSWORD"
printf "${GREEN}╚══════════════════════════════════════════════════════════╝${RESET}\n"
printf "\n${GREEN}Windows connection file created:${RESET} %s\n" "$RDP_FILE"
printf "Download ${CYAN}im-linux.rdp${RESET} from the Codespace Explorer to Windows, then double-click it.\n"
printf "Enter the password shown above when Windows Remote Desktop asks.\n"
printf "${YELLOW}Security: this password is shown only in this terminal and is not saved in the .rdp file or committed to GitHub.${RESET}\n"
printf "${YELLOW}Keep this Codespace running; stopping it disconnects RDP.${RESET}\n\n"
