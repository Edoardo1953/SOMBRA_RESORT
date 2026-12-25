$WshShell = New-Object -ComObject WScript.Shell

$desktopPaths = @(
    [System.Environment]::GetFolderPath('Desktop'),
    (Join-Path ([System.Environment]::GetFolderPath('UserProfile')) 'OneDrive\Desktop'),
    (Join-Path ([System.Environment]::GetFolderPath('UserProfile')) 'Desktop')
) | Select-Object -Unique

$targetBat = 'C:\Users\Edoardo\.gemini\antigravity\scratch\SOMBRA_RESORT\Avvia SOMBRA_RESORT.bat'
$workingDir = 'C:\Users\Edoardo\.gemini\antigravity\scratch\SOMBRA_RESORT'
$iconPath = 'C:\Users\Edoardo\.gemini\antigravity\scratch\SOMBRA_RESORT\brand_assets\favicon.ico'
$webUrl = 'https://edoardo1953.github.io/SOMBRA_RESORT/'

$urlContent = @"
[InternetShortcut]
URL=$webUrl
IconFile=$iconPath
IconIndex=0
"@

$created = @()
foreach ($dp in $desktopPaths) {
    if (Test-Path $dp) {
        # 1. Scorciatoia PC (App locale con server portatile)
        $lnkPath = Join-Path $dp 'PC SOMBRA RESORT.lnk'
        $shortcut = $WshShell.CreateShortcut($lnkPath)
        $shortcut.TargetPath = $targetBat
        $shortcut.WorkingDirectory = $workingDir
        if (Test-Path $iconPath) {
            $shortcut.IconLocation = "$iconPath,0"
        }
        $shortcut.Description = 'Avvia SOMBRA RESORT S.a r.l. (Versione PC Locale)'
        $shortcut.WindowStyle = 1
        $shortcut.Save()
        $created += $lnkPath
        Write-Output "Scorciatoia PC creata in: $lnkPath"

        # 2. Scorciatoia WEB (GitHub Pages) - ASCII senza BOM per compatibilita Windows url.dll
        $urlPath = Join-Path $dp 'WEB SOMBRA RESORT.url'
        [System.IO.File]::WriteAllText($urlPath, $urlContent, [System.Text.Encoding]::ASCII)
        $created += $urlPath
        Write-Output "Scorciatoia WEB creata in: $urlPath"
    }
}
