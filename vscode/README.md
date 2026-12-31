# VS Code, VSCodium & Antigravity IDE Defaults

Mirrors my Neovim (`init.lua`, `telescope.lua`, `nvim-surround`) and Zed preferences in **VS Code**, **VSCodium**, and **Antigravity IDE** via `vscodevim.vim`.

## Files

- `settings.json` — Vim keybindings, leader (`<Space>`), clipboard/void registers, Telescope-style navigation, LSP shortcuts, and editor QoL defaults.
- `extensions.txt` — Global baseline extensions (keep language/project extensions in workspace `.vscode/extensions.json`).
- `install.ps1` — Windows installer that hardlinks `settings.json` into every installed editor (`%APPDATA%\Code\User`, `%APPDATA%\VSCodium\User`, and `%APPDATA%\Antigravity IDE\User`) and installs `extensions.txt`.

## Setup

### Windows (PowerShell)

```powershell
.\vscode\install.ps1
```

Because `settings.json` is hardlinked, edits made inside VS Code, VSCodium, or Antigravity IDE automatically reflect in `git diff` here (no admin rights required).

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

# Antigravity IDE
# macOS
ln -sf "$PWD/vscode/settings.json" "$HOME/Library/Application Support/Antigravity IDE/User/settings.json"
# Linux
ln -sf "$PWD/vscode/settings.json" "$HOME/.config/Antigravity IDE/User/settings.json"
xargs -n1 antigravity-ide --install-extension < vscode/extensions.txt
```
