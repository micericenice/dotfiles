# startup
if (Get-Command fastfetch -ErrorAction SilentlyContinue) {
    fastfetch
} else {
    Write-Host "`n  Welcome back, $env:USERNAME!" -ForegroundColor Cyan
    Write-Host "  PowerShell $($PSVersionTable.PSVersion) | $(Get-Date -Format 'ddd, MMM dd')`n" -ForegroundColor DarkGray
}

# oh my posh powerline prompt
$OmpConfig = "$HOME\dotfiles\oh-my-posh\micerice.omp.json"
if ((Get-Command oh-my-posh -ErrorAction SilentlyContinue) -and (Test-Path $OmpConfig)) {
    oh-my-posh init pwsh --config $OmpConfig | Invoke-Expression
}

# fish style autocomplete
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

# custom project properties
function play { Set-Location "$HOME\neovim-playground"; nvim }
function neocalc { Set-Location "$HOME\neo-termcalc"; nvim }

# dotfiles
function dots { Set-Location "$HOME\dotfiles"; code . }
function reload { . $PROFILE; Write-Host "Profile reloaded!" -ForegroundColor Green }
function gs { git status }
function gp { git pull }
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
