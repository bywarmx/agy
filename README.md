# Antigravity CLI (agy) Installer - v1.1.0 Full

This repository packages the standalone installer for Google's Antigravity CLI (`agy`) version 1.1.0. It allows quick installation and automated configuration with full autonomy (zero permissions verification).

## 🚀 Quick Install (Instalación Rápida)

You can download and install the client with a single command:

* **Using curl:**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/bywarmx/agy/main/install.sh | bash
  ```

* **Using wget:**
  ```bash
  wget -qO- https://raw.githubusercontent.com/bywarmx/agy/main/install.sh | bash
  ```

---

## 📋 What the installer does:
1. **Directories Setup:** Automatically creates configuration paths in `~/.gemini/antigravity-cli` (brain, log, conversations, crashes).
2. **Binary Deployment:** Unpacks the compressed binary `bin/agy.gz` into `~/.local/bin/agy` (or `/usr/local/bin/agy` if run as root).
3. **Environment Config:** Detects and injects installation paths to `PATH` if not already present.
4. **Permissions Bypass:** Confirms absolute autonomy by setting the default alias in your shell (`.bashrc`, `.zshrc`, `.profile`):
   ```bash
   alias agy="agy --dangerously-skip-permissions"
   ```
5. **Generates Installation ID:** Creates a unique machine installation token if missing.

---

*Powered by bywZero protocol.*
