# VS Code, VSCodium & Antigravity IDE Defaults

Mirrors my Neovim (`init.lua`, `telescope.lua`, `nvim-surround`) and Zed preferences in **VS Code**, **VSCodium**, and **Antigravity IDE** via `vscodevim.vim`.

## Files

- `settings.json` — Vim keybindings, leader (`<Space>`), clipboard/void registers, Telescope-style navigation, LSP shortcuts, and editor QoL defaults.
- `extensions.txt` — Global baseline extensions (keep language/project extensions in workspace `.vscode/extensions.json`).
- `install.ps1` — Windows installer that hardlinks `settings.json` into VS Code (`%APPDATA%\Code\User`) and VSCodium (`%APPDATA%\VSCodium\User`), installs `extensions.txt`, and invokes `sync-antigravity.ps1` if Antigravity IDE is installed.
- `sync-antigravity.ps1` / `sync-antigravity.sh` — One-way copy/merge script that syncs `settings.json` (and `extensions.txt`) into Antigravity IDE without hardlinking/symlinking, preserving any Antigravity-specific keys while keeping `vscode/settings.json` cross-compatible.

## Setup

### Windows (PowerShell)

```powershell
# Full setup (hardlinks VS Code & VSCodium + one-way syncs Antigravity IDE)
.\vscode\install.ps1

# Re-sync VS Code settings to Antigravity IDE anytime (preserves Antigravity-only keys)
.\vscode\sync-antigravity.ps1

# Optional flags: -SkipExtensions (settings only), -Replace (overwrite without merging)
.\vscode\sync-antigravity.ps1 -SkipExtensions
```

VS Code and VSCodium are hardlinked so edits automatically reflect in `git diff` here (no admin rights required). Antigravity IDE uses a standalone copy via `sync-antigravity.ps1` so Antigravity-specific settings never leak back into `vscode/settings.json`.

### macOS / Linux

```bash
# VS Code
# macOS
ln -sf "$PWD/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
# Linux
ln -sf "$PWD/vscode/settings.json" "$HOME/.config/Code/User/settings.json"
xargs -n1 code --install-extension < vscode/extensions.txt

# VSCodium
# macOS
ln -sf "$PWD/vscode/settings.json" "$HOME/Library/Application Support/VSCodium/User/settings.json"
# Linux
ln -sf "$PWD/vscode/settings.json" "$HOME/.config/VSCodium/User/settings.json"
xargs -n1 codium --install-extension < vscode/extensions.txt

# Antigravity IDE (one-way copy/merge — preserves Antigravity-only keys without symlinking)
./vscode/sync-antigravity.sh
# Optional flags: --skip-extensions, --replace
```
