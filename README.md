# im-linux

## Browser-based Linux desktop

This repository starts an XFCE desktop that you can use directly in a browser through noVNC. It does not use Windows RDP or Tailscale.

### Start

In the Codespace terminal, from the repository root:

```bash
chmod +x rdp
./rdp
```

The first run installs the required packages, starts XFCE and the browser gateway, and prints the URL and login credentials.

- Open the printed URL in your browser.
- Username: `desktop`
- Password: printed by the script (also saved privately in `~/.browser-desktop/password` for later runs).
- In the Codespaces **Ports** tab, keep port **8080 Private**.

Keep the Codespace running while using the desktop. Anyone who can access the forwarded port and its credentials can control this desktop, so do not share the URL or password.

### Notes

- The desktop is served through the Codespaces forwarded HTTPS URL.
- The VNC service listens only on localhost; the browser gateway is protected by HTTP Basic Authentication.
- Run `./rdp` again to restart the desktop services.
