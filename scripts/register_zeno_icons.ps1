<#
.SYNOPSIS
  Registers Zeno brand .ico file associations for specified extensions
  in the current user's registry hive (HKCU) without requiring admin rights.

.DESCRIPTION
  This script registers .ico files from the VS Code resources\win32\ folder
  as default icons for associated file extensions. It operates on HKCU\Software\Classes
  so it does not require administrator privileges.

  It does NOT change default apps for system file types (.exe, .dll, .sys, .msi, .bat, .reg)
  unless explicitly requested via the -All flag with explicit inclusion.

.PARAMETER Extensions
  Comma-separated list of file extensions to register (without dots).
  If not specified, all .ico files from resources\win32\ (except code.ico and sessions.ico)
  will be registered.

.PARAMETER -All
  Register ALL .ico files found in the script's directory\..\resources\win32\,
  except code.ico and sessions.ico. Overrides the Extensions parameter.

.PARAMETER -Unregister
  Removes all previously registered Zeno icon associations from HKCU\Software\Classes.
  Uses the registry values added by this script for clean removal.

.EXAMPLE
  .\register_zeno_icons.ps1 -Extensions txt,lua,gd
  Registers icons only for .txt, .lua, and .gd extensions.

.EXAMPLE
  .\register_zeno_icons.ps1 -All
  Registers icons for all available .ico files (excluding code.ico and sessions.ico).

.EXAMPLE
  .\register_zeno_icons.ps1 -Unregister
  Cleanly removes all previously registered icon associations.
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$Extensions,
    
    [Parameter(Mandatory=$false)]
    [switch]$All,
    
    [Parameter(Mandatory=$false)]
    [switch]$Unregister
)

# Determine the script directory and resources path
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
if (-not $scriptDir) { $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition }
$resourcesDir = Join-Path $scriptDir "resources\win32"
if (-not (Test-Path $resourcesDir)) {
    # Try relative to VS Code installation
    $resourcesDir = Join-Path (Split-Path (Get-Command powershell).Path "..\resources\win32")
}

Write-Host "[$(Get-Date)] Zeno Icons Script" -ForegroundColor Cyan
Write-Host "Resources directory: $resourcesDir" -ForegroundColor Gray

# Registry base key for user-level associations
$regBase = "HKCU:\Software\Classes"

# Collect .ico files to process
$icoFiles = @()

if ($Unregister) {
    Write-Host "[$(Get-Date)] Unregistering all Zeno icon associations..." -ForegroundColor Yellow
    # Remove all registry values added by this script
    $valuesToRemove = Get-ChildItem -Path $regBase -Filter "zenoIcon*" -ErrorAction SilentlyContinue
    foreach ($val in $valuesToRemove) {
        try {
            Remove-Item $val.PSPath -ErrorAction Stop | Out-Null
            Write-Host "  Removed: $($val.Name)" -ForegroundColor Green
        } catch {
            Write-Warning "  Could not remove: $($val.Name)"
        }
    }
    
    # Also remove the parent keys for specific extensions if they're empty
    Get-ChildItem -Path $regBase -Recurse | Where-Object { 
        $_.Name -match "^\\.([a-z0-9]+)$" -and $_.GetValue("$(ZenIcon)") -eq $null 
    } | ForEach-Object { 
        try { Remove-Item $_.PSPath -ErrorAction Stop | Out-Null }
        catch {
            Write-Warning "  ! Could not remove: $($_.Exception.Message)"
        }
    
    Write-Host "[$(Get-Date)] Unregister complete." -ForegroundColor Green
    Exit 0
}

if ($All) {
    # Get all .ico files, exclude code.ico and sessions.ico
    if (Test-Path $resourcesDir) {
        $allIco = Get-ChildItem -Path $resourcesDir -Filter "*.ico" | Where-Object { 
            $_.Name -notmatch "^code\.ico$" -and $_.Name -notmatch "^sessions\.ico$" 
        }
        $icoFiles = $allIco | ForEach-Object { $_.Name }
    }
    Write-Host "[$(Get-Date)] Mode: -All - registering $($icoFiles.Count) icon extensions" -ForegroundColor Yellow
} else {
    if ($Extensions) {
        # Parse comma-separated extensions (without dots)
        $extList = $Extensions -split ',' | ForEach-Object { $_.Trim() }
        foreach ($ext in $extList) {
            # Add dot if not present
            if (-not $ext.StartsWith(".")) { $ext = "." + $ext }
            # Look for matching .ico file
            $icoPath = Join-Path $resourcesDir "$($ext.ico)"
            if (Test-Path $icoPath) {
                $icoFiles += $ext
                Write-Host "  Found: $ext.ico" -ForegroundColor Gray
            } else {
                Write-Warning "  Not found: $ext.ico (skipped)"
            }
        }
    } else {
        Write-Error "No extensions specified and -All not used. Use -Extensions txt,lua,gd or -All"
        Exit 1
    }
}

# Register each icon
foreach ($ext in $icoFiles) {
    $regExt = ".$ext"
    $icoPath = Join-Path $resourcesDir "$($ext.ico)"
    $defaultIconKey = "$regBase$regExt\DefaultIcon"
    $shellOpenKey = "$regBase$regExt\shell\open"
    $shellCommandKey = "$regBase$regExt\shell\open\command"
    $openWithProgidsKey = "$regBase$regExt\OpenWithProgids"
    
    Write-Host "[$(Get-Date)] Registering icon for $ext extension..." -ForegroundColor Cyan
    
    try {
        # 1. Set the default icon
        New-Item -Path "$regBase$regExt" -ItemType Registry -ErrorAction Stop | Out-Null
        New-ItemProperty -Path "$regBase$regExt" -Name "(Default)" -Value "$icoPath" -PropertyType String -ErrorAction Stop | Out-Null
        New-ItemProperty -Path "$regBase$regExt\DefaultIcon" -Name "(Default)" -Value "$icoPath" -PropertyType String -ErrorAction Stop | Out-Null
        
        # 2. Set the shell open command to launch VS Code
        New-ItemProperty -Path "$shellOpenKey" -Name "Icon" -Value '"%COMSPEC%" /c code' -PropertyType String -ErrorAction Stop | Out-Null
        
        # 3. Set the command to open with VS Code
        New-ItemProperty -Path "$shellCommandKey" -Name "(Default)" -Value '"%LOCALAPPDATA%\Programs\Microsoft VS Code\Code.exe" "%1"' -PropertyType String -ErrorAction Stop | Out-Null
        
        # 4. Add to OpenWithProgids (so "Open with VS Code" appears in context menu)
        New-ItemProperty -Path "$openWithProgidsKey" -Name "zenoIcon" -Value "" -PropertyType String -ErrorAction Stop | Out-Null
        
        # 5. Associate the file extension with the progid
        New-ItemProperty -Path "$regBase$regExt" -Name "ZenIcon" -Value "zenoIcon" -PropertyType String -ErrorAction Stop | Out-Null
        
        Write-Host "  ✓ Registered $ext" -ForegroundColor Green
    } catch {
        Write-Warning "  ! Failed to register ${ext}: $_"
    }
}

# Notify the shell about changes
Write-Host "[$(Get-Date)] Sending SHChangeNotify..." -ForegroundColor Cyan
try {
    # SHChangeNotify events:
    # 0x08000000 = SHCNE_ASSOCCHANGED - Association changed
    # 0x00000000 = SHCNE_UPDATEDIR - Directory updated (not used here)
    # The second parameter 0 means recurse into children (not used for global events)
    $retval = Add-Type -Name "Shell32" -MemberDefinition "int SHChangeNotify(int wEvent, int uFlags, int dwItem1, int dwItem2)" -PassThru
    $shell32 = [Shell32]::new()
    $result = $shell32.SHChangeNotify(0x08000000, 0, 0, 0)
    Write-Host "  ✓ Shell notification sent (result: $result)" -ForegroundColor Gray
} catch {
    Write-Warning "  ! Could not send SHChangeNotify: $_"
}

Write-Host "[$(Get-Date)] Complete. Icon associations are user-level only (HKCU)." -ForegroundColor Cyan
Write-Host "  To apply changes globally, run this script as Administrator." -ForegroundColor Yellow
Write-Host "  To undo:  ./register_zeno_icons.ps1 -Unregister" -ForegroundColor Yellow