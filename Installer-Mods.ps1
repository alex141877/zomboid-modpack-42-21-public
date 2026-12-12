[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $env:USERPROFILE 'Zomboid\mods'),
    [string]$WorkshopCache
)

$ErrorActionPreference = 'Stop'
$destinationPath = [IO.Path]::GetFullPath($Destination)
$parent = [IO.Path]::GetDirectoryName($destinationPath)
if (-not $parent) { throw 'Choisis un dossier de mods, pas la racine du disque.' }
$runId = [Guid]::NewGuid().ToString('N')
$temp = Join-Path $parent ".zomboid-modpack-$runId"
$stage = Join-Path $temp 'mods'
$backup = Join-Path $parent "mods-backup-$runId"
$manifest = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'mods.json') | ConvertFrom-Json
$statsNames = @{
    Hunger = 'HUNGER'; Thirst = 'THIRST'; Fatigue = 'FATIGUE'; Endurance = 'ENDURANCE'
    Stress = 'STRESS'; Boredom = 'BOREDOM'; Pain = 'PAIN'; Panic = 'PANIC'
    Sickness = 'SICKNESS'; Sanity = 'SANITY'; Drunkenness = 'INTOXICATION'; Fitness = 'FITNESS'
}

function Test-ModFiles($Mod, $Path) {
    foreach ($file in $Mod.files) {
        $installed = Join-Path $Path $file.path
        if (-not (Test-Path -LiteralPath $installed -PathType Leaf)) { return $false }
        if ((Get-FileHash -LiteralPath $installed -Algorithm SHA256).Hash -ne $file.sha256) { return $false }
    }
    return $true
}

function Update-StatsHud($Path, $VisibilityFix) {
    $hud = Join-Path $Path 'common\media\lua\client\statsClient.lua'
    $source = [IO.File]::ReadAllText($hud)
    foreach ($stat in $statsNames.Keys) {
        $old = "getStats():get$stat()"
        $new = "getStats():get(CharacterStat.$($statsNames[$stat]))"
        if ($source.Contains($old)) { $source = $source.Replace($old, $new) }
    }
    $source = $source.Replace(('require "statLifeStyle"' + [string][char]13 + [char]10), '')
    $source = $source.Replace(('require "statLifeStyle"' + [string][char]10), '')
    foreach ($edit in $VisibilityFix) {
        $before = [string]$edit.before
        if ($source.IndexOf($before, [StringComparison]::Ordinal) -lt 0) {
            throw 'La version Workshop du HUD ne correspond plus au correctif de visibilite.'
        }
        $source = $source.Replace($before, [string]$edit.after)
    }
    [IO.File]::WriteAllText($hud, $source, [Text.UTF8Encoding]::new($false))
}

[void](New-Item -ItemType Directory -Force -Path $stage)
try {
    $needed = @($manifest.mods | Where-Object {
        -not (Test-ModFiles $_ (Join-Path $destinationPath $_.folder))
    })
    $workshopItems = @($needed | Where-Object { $_.workshop } | ForEach-Object workshop | Sort-Object -Unique)

    if ($workshopItems.Count -and -not $WorkshopCache) {
        $steam = Join-Path $temp 'steamcmd'
        $steamZip = Join-Path $temp 'steamcmd.zip'
        Invoke-WebRequest -UseBasicParsing -Uri 'https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip' -OutFile $steamZip
        Expand-Archive -LiteralPath $steamZip -DestinationPath $steam
        $WorkshopCache = Join-Path $steam 'steamapps\workshop\content\108600'
        $arguments = @('+force_install_dir', $steam, '+login', 'anonymous', '+app_info_update', '1')
        foreach ($item in $workshopItems) { $arguments += @('+workshop_download_item', '108600', $item, 'validate') }
        $arguments += '+quit'
        foreach ($attempt in 1, 2) {
            Push-Location $steam
            try { & (Join-Path $steam 'steamcmd.exe') @arguments }
            finally { Pop-Location }
            $missing = @($workshopItems | Where-Object { -not (Test-Path -LiteralPath (Join-Path $WorkshopCache "$_\mods")) })
            if (-not $missing.Count) { break }
        }
        if ($missing.Count) { throw "Steam Workshop n'a pas livre les elements $($missing -join ', ')." }
    }

    foreach ($mod in $needed) {
        if ($mod.workshop) { $source = Join-Path $WorkshopCache "$($mod.workshop)\mods\$($mod.source)" }
        else { $source = Join-Path $PSScriptRoot "mods\$($mod.folder)" }

        $target = Join-Path $stage $mod.folder
        foreach ($file in $mod.files) {
            $sourcePath = if ($file.sourcePath) { $file.sourcePath } else { $file.path }
            $inputFile = Join-Path $source $sourcePath
            $outputFile = Join-Path $target $file.path
            if (-not (Test-Path -LiteralPath $inputFile -PathType Leaf)) {
                throw "Fichier absent de la version Workshop : $($mod.folder)/$($file.path)"
            }
            [void](New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($outputFile)))
            Copy-Item -LiteralPath $inputFile -Destination $outputFile
        }

        if ($mod.id -eq 'simpleStatsUIB42') { Update-StatsHud $target $mod.visibilityFix }
        if (-not (Test-ModFiles $mod $target)) {
            throw "Le mod $($mod.folder) ne correspond plus a la version du serveur 42.21."
        }
    }

    [void](New-Item -ItemType Directory -Force -Path $destinationPath)
    $saved = [Collections.Generic.List[string]]::new()
    $installed = [Collections.Generic.List[string]]::new()
    try {
        foreach ($mod in $needed) {
            $folder = $mod.folder
            $target = Join-Path $destinationPath $folder
            if (Test-Path -LiteralPath $target) {
                [void](New-Item -ItemType Directory -Force -Path $backup)
                [IO.Directory]::Move($target, (Join-Path $backup $folder))
                $saved.Add($folder)
            }
            [IO.Directory]::Move((Join-Path $stage $folder), $target)
            $installed.Add($folder)
        }
    }
    catch {
        foreach ($folder in $installed) {
            [IO.Directory]::Move((Join-Path $destinationPath $folder), (Join-Path $stage $folder))
        }
        foreach ($folder in $saved) {
            [IO.Directory]::Move((Join-Path $backup $folder), (Join-Path $destinationPath $folder))
        }
        throw
    }
    Write-Host "$($manifest.mods.Count) mods verifies dans $destinationPath"
    if ($saved.Count) { Write-Host "Anciennes versions sauvegardees dans $backup" }
}
finally {
    if ((Test-Path -LiteralPath $temp) -and
        [IO.Path]::GetFullPath($temp) -eq (Join-Path ([IO.Path]::GetFullPath($parent)) ".zomboid-modpack-$runId")) {
        Remove-Item -LiteralPath $temp -Recurse -Force
    }
}
