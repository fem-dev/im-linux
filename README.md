# im-linux

## XFCE desktop over Tailscale (GitHub Codespaces)

This repository configures a lightweight XFCE desktop with XRDP inside GitHub Codespaces. RDP is intended to be reached over your private Tailscale network, not through a public forwarded port.

### First launch

1. Open this repository in GitHub Codespaces and create/rebuild the Codespace so the dev-container configuration and Dockerfile are applied.
2. In the Codespace terminal, join your Tailscale network:

   ```bash
   sudo tailscale up
   ```

   Open the sign-in URL printed by the command and authorize the Codespace in your Tailscale account. The official Codespaces feature starts the Tailscale daemon; the first login is interactive unless you separately configure a Codespaces secret for an auth key.

3. Set a Linux password for the `codespace` user. Do this inside the Codespace terminal; do not share the password:

   ```bash
   sudo passwd codespace
   ```

4. Find the Codespace's Tailscale IPv4 address:

   ```bash
   tailscale ip -4
   ```

5. On your Windows computer, open Remote Desktop Connection (`mstsc`) and connect to that Tailscale IP on port `3389`. Sign in as `codespace` using the Linux password you set in step 3.

### Useful checks

```bash
tailscale status
sudo service xrdp status
```

The Codespace must be running for the desktop to be reachable. When it stops, the RDP session disconnects. Port 3389 is configured not to be auto-forwarded by Codespaces; use the Tailscale address instead.

### Security notes

- Never publish or forward RDP (TCP 3389) to the public internet.
- Keep your Tailscale account protected and authorize only devices you control.
- Do not put a Tailscale auth key or your Linux password in the repository.
