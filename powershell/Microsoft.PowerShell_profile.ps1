# startup
Write-Host "`n Welcome back, $env:USERNAME!" -ForegroundColor Cyan
Write-Host "  PowerShell $($PSVersionTable.PSVersion) | $(Get-Date -Format 'ddd, MMM dd')`n" -ForegroundColor DarkGray

# inline autocomplete
if (Get-Module -ListAvailable -Name PSReadLine) {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle ListView
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
}

# custom project properties
function play { Set-Location "$HOME\neovim-playground"; nvim }
function neocalc { Set-Location "$HOME\neo-termcalc"; nvim }

# dotfiles
function dots { Set-Location "$HOME\dotfiles"; code .}
function reload { . $PROFILE; Write-Host "Profile reloaded!" -ForegroundColor Green }
function gs { git status }
function gp { git pull}
function mkcd ($dir) { mdkir $dir -Force | Out-Null; Set-Location $dir}
function ff ($name) { Get-ChildItem -Recurse -Filter "*$name*" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName }