# im-linux

## One-command RDP

After opening this repository in GitHub Codespaces, run the bootstrap command once:

```bash
git pull --ff-only origin main && bash .devcontainer/register-rdp-command.sh && export PATH="$HOME/.local/bin:$PATH" && rdp
```

This updates the repository, registers the `rdp` command in your Codespace user PATH, and immediately runs the complete setup. In later terminals, simply run:

```bash
rdp
```

Every `rdp` run:
- Fetches and fast-forward-updates the repository from `origin/main` (it stops safely if local changes prevent a clean fast-forward).
- Installs the desktop, XRDP, Tailscale, and required tools if needed.
- Starts the Tailscale daemon without relying on systemd. If the `TS_AUTHKEY` Codespaces secret is configured, it signs in automatically; otherwise it prints the normal Tailscale sign-in link.
- Generates and displays a fresh password for the `codespace` account.
- Starts XFCE/XRDP and creates `im-linux.rdp`.
- Starts a temporary Codespaces download endpoint and prints its clickable URL.

Open the printed download URL, then open the downloaded `.rdp` file in Windows Remote Desktop. Sign in to the same Tailscale account on Windows.

## First-time Dev Container requirement

The Dev Container requests `/dev/net/tun` and registers `rdp` at startup. If this Codespace predates these settings, run **Codespaces: Rebuild Container** once. The bootstrap command above can then be run. For automatic Tailscale sign-in, create an Auth Key in the [Tailscale admin console](https://login.tailscale.com/admin/settings/keys), then add it as a Codespaces secret named `TS_AUTHKEY` under the repository's Settings → Secrets and variables → Codespaces. Do not commit the key or paste it into chat. Without that secret, the script falls back to the interactive sign-in link.

## Security and runtime notes

- RDP (TCP 3389) is not publicly forwarded; use it only over your private Tailscale network.
- The temporary download server exposes only the generated `.rdp` file on Codespaces port 8000. Keep that port private.
- The generated password is printed in the terminal only and is not saved in the RDP file or committed.
- The Codespace must remain running while connected.
- Repository updates use `git pull --ff-only`; uncommitted changes are not overwritten. If the update is blocked, commit or stash local changes and run `rdp` again.
