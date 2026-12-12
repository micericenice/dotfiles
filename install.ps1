param(
    [switch]$Install,
    [switch]$Status,
    [switch]$Restore,
    [switch]$Apps
)

$DotfilesDir = "$HOME\dotfiles"
$BackupRoot  = "$HOME\dotfiles_backups"

# Copy current Windows Terminal settings into repo if not yet tracked
$WtTarget = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$WtSource = "$DotfilesDir\terminal\settings.json"
if ((Test-Path $WtTarget) -and (-not (Test-Path $WtSource))) {
    New-Item -ItemType Directory -Path "$DotfilesDir\terminal" -Force | Out-Null
    Copy-Item $WtTarget $WtSource -Force
}

$Configs = [ordered]@{
    "PowerShell" = @{
        Source = "$DotfilesDir\powershell\Microsoft.PowerShell_profile.ps1"
        Target = $PROFILE
    }
    "VSCode" = @{
        Source = "$DotfilesDir\vscode\settings.json"
        Target = "$env:APPDATA\Code\User\settings.json"
    }
    "Neovim" = @{
        Source = "$DotfilesDir\nvim\init.lua"
        Target = "$env:LOCALAPPDATA\nvim\init.lua"
    }
    "WinTerminal" = @{
        Source = $WtSource
        Target = $WtTarget
    }
}

function Show-Status {
    Write-Host "`n=== Dotfiles Link Status ===" -ForegroundColor Cyan
    foreach ($Name in $Configs.Keys) {
        $Target = $Configs[$Name].Target
        $Source = $Configs[$Name].Source

        if (-not (Test-Path $Source)) {
            Write-Host ("  {0,-13} : [NO SOURCE IN REPO]" -f $Name) -ForegroundColor DarkGray
        }
        elseif (Test-Path $Target) {
            $Item = Get-Item $Target -Force
            if ($Item.LinkType) {
                Write-Host ("  {0,-13} : [LINKED ($($Item.LinkType))] -> $Source" -f $Name) -ForegroundColor Green
            } else {
                Write-Host ("  {0,-13} : [UNLINKED FILE EXISTS]" -f $Name) -ForegroundColor Yellow
            }
        }
        else {
            Write-Host ("  {0,-13} : [MISSING]" -f $Name) -ForegroundColor Red
        }
    }
    Write-Host ""
}

function Install-Dotfiles {
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupDir = "$BackupRoot\$Timestamp"

    Write-Host "`nInstalling dotfiles..." -ForegroundColor Cyan
    foreach ($Name in $Configs.Keys) {
        $Source = $Configs[$Name].Source
        $Target = $Configs[$Name].Target

        if (-not (Test-Path $Source)) {
            Write-Host "  Skipping $Name (not found in repo)" -ForegroundColor DarkGray
            continue
        }

        $TargetDir = Split-Path $Target -Parent
        if (-not (Test-Path $TargetDir)) {
            New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
        }

        if (Test-Path $Target) {
            $Item = Get-Item $Target -Force
            if (-not $Item.LinkType) {
                New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
                Copy-Item -Path $Target -Destination "$BackupDir\$Name-$(Split-Path $Target -Leaf)" -Force
                Write-Host "  Backed up original $Name config" -ForegroundColor Yellow
            }
            Remove-Item -Path $Target -Force
        }

        try {
            New-Item -ItemType SymbolicLink -Path $Target -Target $Source -Force -ErrorAction Stop | Out-Null
            Write-Host "  Linked $Name (SymbolicLink)!" -ForegroundColor Green
        } catch {
            New-Item -ItemType HardLink -Path $Target -Target $Source -Force | Out-Null
            Write-Host "  Linked $Name (HardLink)!" -ForegroundColor Green
        }
    }
    Write-Host "`nDone! Run '. `$PROFILE' to reload PowerShell.`n" -ForegroundColor Cyan
}

function Install-Apps {
    Write-Host "`nInstalling CLI Rice Tools via winget..." -ForegroundColor Cyan
    $Packages = @(
        "JanDeDobbeleer.OhMyPosh",
        "Fastfetch-cli.Fastfetch",
        "eza-community.eza"
    )
    foreach ($Pkg in $Packages) {
        Write-Host "  Installing $Pkg..." -ForegroundColor Yellow
        winget install $Pkg --accept-package-agreements --accept-source-agreements
    }
    Write-Host "`nDone! Restart your terminal so new PATH entries load.`n" -ForegroundColor Green
}

function Restore-Backups {
    if (-not (Test-Path $BackupRoot)) {
        Write-Host "`nNo backups found at $BackupRoot.`n" -ForegroundColor Yellow
        return
    }
    $Latest = Get-ChildItem $BackupRoot | Sort-Object Name -Descending | Select-Object -First 1
    if (-not $Latest) {
        Write-Host "`nNo backup folders found.`n" -ForegroundColor Yellow
        return
    }
    Write-Host "`nRestoring from $($Latest.FullName)..." -ForegroundColor Cyan
    foreach ($Name in $Configs.Keys) {
        $Target = $Configs[$Name].Target
        $BackupFile = "$($Latest.FullName)\$Name-$(Split-Path $Target -Leaf)"
        if (Test-Path $BackupFile) {
            Copy-Item -Path $BackupFile -Destination $Target -Force
            Write-Host "  Restored $Name!" -ForegroundColor Green
        }
    }
    Write-Host ""
}

# --- Main Entry ---
if ($Status)  { Show-Status; exit }
if ($Install) { Install-Dotfiles; exit }
if ($Restore) { Restore-Backups; exit }
if ($Apps)    { Install-Apps; exit }

while ($true) {
    Write-Host "=== Dotfiles Manager ===" -ForegroundColor Cyan
    Write-Host "  [1] Install & Link Dotfiles"
    Write-Host "  [2] Check Link Status"
    Write-Host "  [3] Restore Latest Backup"
    Write-Host "  [4] Install CLI Rice Tools (OhMyPosh, Fastfetch, eza)"
    Write-Host "  [Q] Quit"
    $Choice = Read-Host "`nChoose an option"

    switch ($Choice.ToUpper()) {
        "1" { Install-Dotfiles }
        "2" { Show-Status }
        "3" { Restore-Backups }
        "4" { Install-Apps }
        "Q" { exit }
        default { Write-Host "Invalid choice.`n" -ForegroundColor Red }
    }
}
