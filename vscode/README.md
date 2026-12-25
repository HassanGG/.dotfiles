# VS Code & VSCodium Defaults

Mirrors my Neovim (`init.lua`, `telescope.lua`, `nvim-surround`) and Zed preferences in both **VS Code** and **VSCodium** via `vscodevim.vim`.

## Files

- `settings.json` — Vim keybindings, leader (`<Space>`), clipboard/void registers, Telescope-style navigation, LSP shortcuts, and editor QoL defaults.
- `extensions.txt` — Global baseline extensions (keep language/project extensions in workspace `.vscode/extensions.json`).
- `install.ps1` — Windows installer that hardlinks `settings.json` into every installed editor (`%APPDATA%\Code\User` and `%APPDATA%\VSCodium\User`) and installs `extensions.txt`.

## Setup

### Windows (PowerShell)

```powershell
.\vscode\install.ps1
```

Because `settings.json` is hardlinked, edits made inside VS Code or VSCodium automatically reflect in `git diff` here (no admin rights required).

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
```
