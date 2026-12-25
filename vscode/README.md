# VS Code Defaults

Mirrors my Neovim (`init.lua`, `telescope.lua`, `nvim-surround`) and Zed preferences in VS Code via `vscodevim.vim`.

## Files

- `settings.json` — Vim keybindings, leader (`<Space>`), clipboard/void registers, Telescope-style navigation, LSP shortcuts, and editor QoL defaults.
- `extensions.txt` — Global baseline extensions (keep language/project extensions in workspace `.vscode/extensions.json`).
- `install.ps1` — Hardlinks `settings.json` into `%APPDATA%\Code\User\settings.json` and installs extensions on Windows.

## Setup

### Windows (PowerShell)

```powershell
.\vscode\install.ps1
```

Because `settings.json` is hardlinked, edits made inside VS Code automatically reflect in `git diff` here (no admin rights required).

### macOS / Linux

```bash
# macOS
ln -sf "$PWD/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
# Linux
ln -sf "$PWD/vscode/settings.json" "$HOME/.config/Code/User/settings.json"

xargs -n1 code --install-extension < vscode/extensions.txt
```
