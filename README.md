# im-linux

## One-command XFCE + Tailscale + RDP setup

Open this repository in GitHub Codespaces, then run this single command in the terminal:

```bash
bash .devcontainer/setup-rdp.sh
```

The script automatically:
- Installs XFCE, XRDP, Tailscale (if missing), and the required tools.
- Starts Tailscale and asks you to authorize the Codespace on the first run.
- Creates a fresh password for the `codespace` Linux account.
- Starts the XFCE remote desktop on XRDP.
- Creates `im-linux.rdp` and prints a clickable download URL for it.

Click the printed download URL, download the `.rdp` file, then open it in Windows Remote Desktop. Enter the password printed in the terminal. Your Windows computer must be signed in to the same Tailscale network.

## Important first-time requirement

Tailscale needs the Linux TUN device. This repository's Dev Container configuration requests `/dev/net/tun`. If the current Codespace was created before that setting was added, run **Codespaces: Rebuild Container** once. After that, the setup command above handles installation and startup without manual package installation.

## Security

- RDP (TCP 3389) is not publicly forwarded; it is reachable through your private Tailscale network only.
- The temporary download server serves only the generated `.rdp` file on Codespaces port 8000. Keep that port private.
- The generated password is printed in the terminal only. It is not stored in the `.rdp` file or committed to GitHub.
- The Codespace must remain running while you use the desktop.
