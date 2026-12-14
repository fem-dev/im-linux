# im-linux

## Browser-based Linux desktop

This repository starts an XFCE desktop that you can use directly in a browser through noVNC. It does not use Windows RDP or Tailscale.

### Start

In the Codespace terminal, from the repository root:

> This command runs in the remote Ubuntu/Linux Codespace using **bash**. It does not launch Windows PowerShell on your own PC. The desktop itself is Linux XFCE; Windows PowerShell is a separate local application and is not part of this browser desktop.

```bash
chmod +x rdp
./rdp
```

The first run checks GitHub for updates automatically, safely stashes local edits if an update is needed, installs the required packages, starts XFCE and the browser gateway, launches a temporary Cloudflare Quick Tunnel, and prints the public URL and login credentials.

- Open the printed URL in your browser.
- Username: `desktop`
- Password: printed by the script (also saved privately in `~/.browser-desktop/password` for later runs).
- The public URL uses a temporary `trycloudflare.com` hostname; no Cloudflare account or custom domain is needed. The URL changes when the tunnel is recreated.

Keep the Codespace running while using the desktop. Anyone who has the public URL can reach the login prompt; only share the URL with people you trust, and do not share the password.

### Notes

- The desktop is served through a temporary Cloudflare Quick Tunnel.
- The VNC service listens only on localhost; the browser gateway is protected by HTTP Basic Authentication.
- Run `./rdp` again to restart the desktop services.
