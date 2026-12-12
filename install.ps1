param(
    [switch]$Install,
    [switch]$Status,
    [switch]$Restore
)

$DotfilesDir = "$HOME\dotfiles"
$BackupRoot = "$HOME\dotfiles_backup"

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
}

function Show-Status {
    Write-Host "`n=== Dotfiles Symlink Status ===" -ForegroundColor Cyan
    foreach ($Name in $Configs.Keys) {
        $Target = $Configs[$Name].Target
        $Source = $Configs[$Name].Source

        if (-not (Test-Path $Source)) {
            Write-Host ("  {0,-12} : [NO SOURCE IN REPO]" -f $Name) -ForegroundColor DarkGray
        }
        elseif (Test-Path $Target) {
            $Item = Get-Item $Target -Force
            if ($Item.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
                Write-Host ("  {0,-12} : [LINKED] -> $Source" -f $Name) -ForegroundColor Green
            } else {
                Write-Host ("  {0,-12} : [UNLINKED FILE EXISTS]" -f $Name) -ForegroundColor Yellow
            }
        }
        else {
            Write-Host ("  {0,-12} : [MISSING]" -f $Name) -ForegroundColor Red
        }
    }
    Write-Host ""
}

function Install-Dotfiles {
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupDir = "$BackupRoot\$Timestamp"

    Write-Host "`nInstalling dotfiles..." -ForegroundColor Cyan
    foreach ($Name in $Configs.Keys) {
        $Target = $Configs[$Name].Target
        $Source = $Configs[$Name].Source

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
            if (-not $Item.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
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
    Write-Host "`nLatest backup found: $($Latest.FullName)" -ForegroundColor Cyan
    Get-ChildItem $Latest.FullName | ForEach-Object { Write-Host "  - $($_.Name)" -ForegroundColor Gray }
    Write-Host "Copy files back manually or extend this function to auto-restore!`n" -ForegroundColor DarkGray
}

# main stuff
if ($Status) { Show-Status; exit}
if ($Install) { Install-Dotfiles; exit}
if ($Restore) { Restores-Backups; exit}

# menu
while ($true) {
     Write-Host "=== Dotfiles Manager ===" -ForegroundColor Cyan
    Write-Host "  [1] Install & Link Dotfiles"
    Write-Host "  [2] Check Symlink Status"
    Write-Host "  [3] View Latest Backups"
    Write-Host "  [Q] Quit"
    $Choice = Read-Host "`nChoose an option"

    switch ($Choice.ToUpper()) {
        "1" { Install-Dotfiles }
        "2" { Show-Status }
        "3" { Restore-Backups }
        "Q" { exit }
        default { Write-Host "Invalid choice.`n" -ForegroundColor Red }
    }
}