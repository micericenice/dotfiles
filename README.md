# Windows Dotfiles

Personal Windows configuration files and an interactive PowerShell CLI manager for **PowerShell**, **VSCode**, and **Neovim**. Built for [Hack Club Bashed](https://hackclub.com).

## Features

- **Interactive CLI Installer (`install.ps1`):** Menu-driven manager to link configs, check link health, and inspect backups.
- **Zero-Admin Windows Linking:** Automatically attempts `SymbolicLink` creation and falls back to `HardLink` if elevation is restricted on Windows 11.
- **Automatic Timestamped Backups:** Saves existing config files to `~/dotfiles_backups/<timestamp>` before replacing them so nothing is lost.
- **Custom PowerShell Profile:** Includes a startup banner, `PSReadLine` tab/history autocomplete, and custom navigation & Git shortcuts.

## Repository Structure

```text
dotfiles/
├── install.ps1                  # Interactive CLI installer & link manager
├── powershell/
│   └── Microsoft.PowerShell_profile.ps1  # PowerShell banner, autocomplete & aliases
├── vscode/
│   └── settings.json            # Visual Studio Code user settings
├── nvim/
│   └── init.lua                 # Neovim configuration
└── .gitignore                   # Excludes local backups, logs, and secrets
```

## Quick Start

### 1. Clone the Repository
Open PowerShell and clone this repo into your home directory:

```powershell
git clone https://github.com \$HOME\dotfiles
cd \$HOME\dotfiles
```

### 2. Run the Installer
Launch the interactive Dotfiles Manager:

```powershell
.\install.ps1
```

From the menu, choose:
- **`[1]`** Install & Link Dotfiles
- **`[2]`** Check Link Status
- **`[3]`** View Latest Backups
- **`[Q]`** Quit

### 3. Reload PowerShell
Apply your updated PowerShell profile immediately:

```powershell
. \$PROFILE
```

## CLI Flags

You can also run `install.ps1` non-interactively using command-line switches:

| Command | Description |
| :--- | :--- |
| `.\install.ps1 -Install` | Back up existing configs and link all repository files. |
| `.\install.ps1 -Status` | Display whether each config is `[LINKED]`, `[UNLINKED]`, or `[MISSING]`. |
| `.\install.ps1 -Restore` | Locate and list your most recent timestamped config backups. |

## Custom PowerShell Shortcuts

| Command | Action |
| :--- | :--- |
| `play` | Jump to `~/neovim-playground` and launch Neovim |
| `neocalc` | Jump to `~/neo-termcalc` and launch Neovim |
| `dots` | Jump to `~/dotfiles` and open the repo in VSCode |
| `reload` | Reload `$PROFILE` in the current session |
| `gs` | Run `git status` |
| `gp` | Run `git pull` |
| `mkcd <dir>` | Create a directory and `cd` into it |
| `ff <name>` | Recursively search for files matching `<name>` |

## License

This project is open source under the [MIT License](LICENSE).
