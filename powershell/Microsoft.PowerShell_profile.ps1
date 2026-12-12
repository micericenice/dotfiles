# Startup
$FfConfig = "$HOME\dotfiles\fastfetch\config.jsonc"
if (Get-Command fastfetch -ErrorAction SilentlyContinue) {
    if (Test-Path $FfConfig) { fastfetch --config $FfConfig } else { fastfetch }
}

# Oh My Posh Powerline Prompt
$OmpConfig = "$HOME\dotfiles\oh-my-posh\micerice.omp.json"
if ((Get-Command oh-my-posh -ErrorAction SilentlyContinue) -and (Test-Path $OmpConfig)) {
    oh-my-posh init pwsh --config $OmpConfig | Invoke-Expression
}

# Fish-Style Autocomplete
try {
    if (Get-Module -ListAvailable -Name PSReadLine) {
        Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
        if ((Get-Command Set-PSReadLineOption).Parameters.ContainsKey('PredictionSource')) {
            Set-PSReadLineOption -PredictionSource History
            Set-PSReadLineOption -PredictionViewStyle ListView
        }
    }
} catch {}

# Modern CLI Replacements (eza icons & tree)
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza --icons --group-directories-first @args }
    function ll { eza -la --icons --git --group-directories-first @args }
    function lt { eza --tree --level=2 --icons --group-directories-first @args }
}

# Interactive Project Launcher
function proj {
    $Projects = @("$HOME\dotfiles", "$HOME\neovim-playground", "$HOME\neo-termcalc") | Where-Object { Test-Path $_ }
    Write-Host "`n=== Jump to Project ===" -ForegroundColor Cyan
    for ($i = 0; $i -lt $Projects.Count; $i++) {
        Write-Host "  [$($i + 1)] $(Split-Path $Projects[$i] -Leaf)"
    }
    $Pick = Read-Host "`nSelect number"
    $Idx = ($Pick -as [int]) - 1
    if ($Idx -ge 0 -and $Idx -lt $Projects.Count) {
        Set-Location $Projects[$Idx]
        nvim
    }
}

# Custom Project & Git Shortcuts
function play { Set-Location "$HOME\neovim-playground"; nvim }
function neocalc { Set-Location "$HOME\neo-termcalc"; nvim }
function dots { Set-Location "$HOME\dotfiles"; code . }
function reload { . $PROFILE; Write-Host "Profile reloaded!" -ForegroundColor Green }

Remove-Item Alias:gp, Alias:gs -Force -ErrorAction SilentlyContinue
function gs { git status -sb }
function gp { git pull --rebase }
function gl { git log --oneline --graph --decorate -n 10 }

function sync-dots {
    Push-Location "$HOME\dotfiles"
    .\install.ps1 -Install
    git add .
    git commit -m "Update dotfiles ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
    git push
    Pop-Location
}
function mkcd ($dir) { mkdir $dir -Force | Out-Null; Set-Location $dir }
function ff ($name) { Get-ChildItem -Recurse -Filter "*$name*" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName }
