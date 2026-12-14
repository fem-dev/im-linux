# im-linux

## One-command XFCE desktop setup for GitHub Codespaces

This repository configures XFCE + XRDP and Tailscale so the Windows Remote Desktop app can reach the Codespace over your private tailnet.

### First-time setup

1. Open this repository in GitHub Codespaces.
2. Run **Codespaces: Rebuild Container** once so Docker installs XFCE/XRDP and the Tailscale devcontainer feature is activated.
3. In the Codespace terminal, run this single command:

   ```bash
   bash .devcontainer/setup-rdp.sh
   ```

4. If this is the first Tailscale login, the script prints a sign-in URL. Open it and authorize this Codespace in your tailnet.
5. The script generates a fresh Linux password, applies it to the `codespace` account, starts XRDP, and creates `im-linux.rdp` in the repository root. It prints the Tailscale IP, username, and generated password in a formatted terminal panel.
6. In the Codespace Explorer, right-click `im-linux.rdp` and choose **Download**. On Windows, double-click the downloaded file and enter the password printed in the Codespace terminal.

### Each later run

Run the same command again:

```bash
bash .devcontainer/setup-rdp.sh
```

It generates a new password each time, so use the newest password shown in the terminal.

### Security and notes

- The generated password is not written into the `.rdp` file or committed to GitHub. Windows Remote Desktop prompts for it when connecting.
- The `.rdp` file contains the private Tailscale IP and username only.
- Do not expose or publicly forward TCP port 3389. The Codespaces configuration disables automatic forwarding for that port.
- The Codespace must be running, and the Windows device must be connected to the same Tailscale network.
- If the Codespace is not authorized yet, the setup script runs `sudo tailscale up --accept-routes` and asks you to complete sign-in.
