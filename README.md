# Windows Dotfiles

My personal Windows configuration files and interactive PowerShell CLI manager for **PowerShell**, **Windows Terminal**, **VSCode**, **Neovim**, and **Git**. Built for [Hack Club Bashed](https://hackclub.com).

## Preview

<!-- PASTE YOUR SCREENSHOT RIGHT BELOW THIS LINE (Ctrl + V) -->

## Features

- **Arrow-Key TUI Installer (`install.ps1`):** Keyboard-navigable menu (`Up/Down + Enter`) and CLI flags to link configs, check link health, install rice tools via `winget`, sync VSCode extensions, and auto-restore backups.
- **Zero-Admin Windows Linking:** Automatically tries `SymbolicLink` and falls back to `HardLink` on Windows 11.
- **Custom Powerline Prompt (`oh-my-posh`):** Powerline theme (`micerice.omp.json`) with Git status indicators, clock, and live RAM usage.
- **Custom System Fetch (`fastfetch`):** Compact Windows ASCII logo and aligned hardware/OS modules (`fastfetch/config.jsonc`).
- **Modern CLI Tools & Launcher:** `eza` icon & tree replacements (`ls`, `ll`, `lt`), interactive project switcher (`proj`), and one-command GitHub sync (`sync-dots`).

## Repository Structure

```text
dotfiles/
├── install.ps1                           # Interactive arrow-key CLI installer & manager
├── powershell/
│   └── Microsoft.PowerShell_profile.ps1  # PowerShell profile, aliases & project launcher
├── oh-my-posh/
│   └── micerice.omp.json                 # Custom Powerline prompt theme
├── fastfetch/
│   └── config.jsonc                      # Custom Fastfetch layout
├── terminal/
│   └── settings.json                     # Windows Terminal font & appearance settings
├── vscode/
│   ├── settings.json                     # Visual Studio Code user settings
│   └── extensions.txt                    # Exported VSCode extension list
├── nvim/
│   └── init.lua                          # Neovim configuration
└── git/
    └── .gitconfig                        # Git aliases & default settings
```

## Quick Start

1. **Clone the repository:**
   ```powershell
   git clone https://github.com \$HOME\dotfiles
   cd \$HOME\dotfiles
   ```

2. **Launch the interactive TUI manager:**
   ```powershell
   .\install.ps1
   ```
   Use the **Up/Down arrow keys** and **Enter** to install CLI tools (`Oh My Posh`, `Fastfetch`, `eza`), link all config files, or sync VSCode extensions. *(Make sure `JetBrainsMono Nerd Font` is selected in your terminal font settings.)*

3. **Reload PowerShell:**
   ```powershell
   . \$PROFILE
   ```

## CLI Flags

| Command | Description |
| :--- | :--- |
| `.\install.ps1 -Install` | Back up existing configs and link all repository files. |
| `.\install.ps1 -Status` | Check whether each config is `[LINKED]`, `[UNLINKED]`, or `[MISSING]`. |
| `.\install.ps1 -Apps` | Install `OhMyPosh`, `Fastfetch`, and `eza` via `winget`. |
| `.\install.ps1 -Extensions` | Install all VSCode extensions listed in `vscode/extensions.txt`. |
| `.\install.ps1 -Restore` | Automatically restore configs from the latest timestamped backup. |

## Custom Shortcuts

| Command | Action |
| :--- | :--- |
| `proj` | Interactive menu to jump to a project folder and launch Neovim |
| `sync-dots` | Re-link configs, commit all changes, and push to GitHub |
| `play` / `neocalc` | Jump to `~/neovim-playground` or `~/neo-termcalc` in Neovim |
| `dots` | Open `~/dotfiles` in VSCode |
| `ls` / `ll` / `lt` | List files with Nerd Font icons, Git status, and 2-level tree view (`eza`) |
| `gs` / `gp` / `gl` | Git status, pull with rebase, and visual commit graph |

## License

Open source under the [MIT License](LICENSE).
