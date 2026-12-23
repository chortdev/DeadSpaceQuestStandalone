# Installs Dead Space VR on a Quest 3 from the DATA folders of the player's own
# game (Steam is found automatically; other editions: run from the game folder). The APK already contains the game program.
# Safe to run again: it continues an interrupted copy and never deletes saves.
param([string]$Game, [string]$Adb)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

$Pkg   = 'com.ds1vr.xr'
$Files = "/sdcard/Android/data/$Pkg/files"
$Drive = "$Files/prefix/drive_c"
$User  = "$Drive/users/chort"          # fixed name inside the engine, not a real account
$AdbUrl = 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip'
$Folders = 'audiostreams frontend frontend_global_assets global_assets loading_screen text text_assets ch01_flt ch02_med ch03_eng ch04_brg ch05_med ch06_hyd ch07_min ch08_brg ch09_mil ch10_crw ch11_flt ch12_col' -split ' '
$Work = Join-Path $env:LOCALAPPDATA 'DeadSpaceVR-setup'

function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Quest { & $script:Adb -s $script:Serial @args; if ($LASTEXITCODE) { throw "adb $($args[0]) failed. Check the cable and run install.bat again, it will continue." } }
function QuestHas($test) { & $script:Adb -s $script:Serial shell $test | Out-Null; $LASTEXITCODE -eq 0 }

function Find-Game {
    # Zip contents, or the extracted zip folder, placed inside the game folder (any edition).
    foreach ($dir in "$PSScriptRoot\..", "$PSScriptRoot\..\..") {
        if (Test-Path -LiteralPath "$dir\global_assets") { return (Get-Item -LiteralPath $dir).FullName }
    }
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $libs = @($steam)
        $vdf = "$steam/steamapps/libraryfolders.vdf"
        if (Test-Path -LiteralPath $vdf) {
            $libs += [regex]::Matches((Get-Content -LiteralPath $vdf -Raw -Encoding UTF8), '"path"\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' }
        }
        foreach ($lib in $libs) {
            $dir = "$lib\steamapps\common\Dead Space"
            if (Test-Path -LiteralPath "$dir\global_assets") { return (Get-Item -LiteralPath $dir).FullName }
        }
    }
    (Read-Host 'Game not found. Put install.bat and files\ into the game folder, or paste the path of the "Dead Space" folder').Trim('" ')
}

function Find-Adb {
    $cmd = Get-Command adb.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $exe = Join-Path $Work 'platform-tools\adb.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        Write-Host 'Downloading adb from Google...'
        Invoke-WebRequest -UseBasicParsing $AdbUrl -OutFile "$Work\adb.zip"
        Expand-Archive -LiteralPath "$Work\adb.zip" $Work -Force
    }
    $exe
}

function Wait-Quest {
    $said = ''
    for ($i = 0; $i -lt 150; $i++) {
        $list = & $Adb devices -l
        foreach ($line in $list) { if ($line -match '^(\S+)\s+device\s.*model:Quest_3S?\s') { return $Matches[1] } }
        $say = if ($list -match 'unauthorized') { 'Put the headset on and accept "Allow USB debugging".' }
               else { 'Waiting for the Quest 3: connect it by USB, turn it on, and check that developer mode is enabled.' }
        if ($say -ne $said) { Write-Host $say -ForegroundColor Yellow; $said = $say }
        Start-Sleep 2
    }
    throw 'No Quest 3 found.'
}

try {
    foreach ($f in 'DeadSpaceVR.apk', 'engine.env', 'source_mode', 'quest-caps.json', 'settings.txt', 'ds1_vr_settings.ini', 'merge-settings.sh', 'shadercache') {
        if (-not (Test-Path -LiteralPath "$PSScriptRoot\$f")) { throw "files\$f is missing. Extract the whole zip again." }
    }
    New-Item -ItemType Directory -Force $Work | Out-Null

    Step '1/4 Finding your game'
    if (-not $Game) { $Game = Find-Game }
    $missing = $Folders | Where-Object { -not (Test-Path -LiteralPath "$Game\$_" -PathType Container) }
    if ($missing) { throw "Not a complete Dead Space data folder: '$Game'. Missing: $($missing -join ', ')" }
    Write-Host $Game

    Step '2/4 Connecting to the headset'
    if (-not $Adb) { $Adb = Find-Adb }
    $Serial = Wait-Quest
    Write-Host "Quest found: $Serial"
    # Another data folder in engine.env means a hand-made setup whose saves would seem to vanish.
    $old = & $Adb -s $Serial shell "grep ^DS1_WINE_PREFIX= $Files/engine.env 2>/dev/null"
    if ($old -and $old.Trim() -ne "DS1_WINE_PREFIX=$Files/prefix") { throw "This headset has a custom setup ($old). Nothing was changed." }

    $size = @{}; $count = @{}
    foreach ($d in $Folders) {
        $m = Get-ChildItem -LiteralPath "$Game\$d" -Recurse -File | Measure-Object Length -Sum
        $size[$d] = $m.Sum; $count[$d] = $m.Count
    }
    $needKb = ($size.Values | Measure-Object -Sum).Sum / 1KB + 500MB / 1KB
    $haveKb = [double](((& $Adb -s $Serial shell 'df -k /sdcard | tail -1') -split '\s+')[3])
    $doneKb = [double]('0' + ((& $Adb -s $Serial shell "du -sk $Drive 2>/dev/null") -split '\s+')[0])
    if ($haveKb + $doneKb -lt $needKb) { throw ('Not enough space on the headset: {0:n1} GB more is needed.' -f (($needKb - $haveKb - $doneKb) / 1MB)) }

    Step '3/4 Installing the app'
    & $Adb -s $Serial install -r "$PSScriptRoot\DeadSpaceVR.apk"
    if ($LASTEXITCODE) { throw 'The app was not installed. If the message above says UPDATE_INCOMPATIBLE, an older build with another signature is installed. Do NOT uninstall it before you back up your saves.' }
    if (-not (QuestHas "[ -d $Files ]")) {
        # Only the app itself can create this folder with the right owner.
        Write-Host 'Starting the app once. Put the headset on if nothing happens.' -ForegroundColor Yellow
        Quest shell "am start -n $Pkg/android.app.NativeActivity" | Out-Null
        for ($i = 0; $i -lt 60 -and -not (QuestHas "[ -d $Files ]"); $i++) { Start-Sleep 2 }
        if (-not (QuestHas "[ -d $Files ]")) { throw 'The app did not start. Put the headset on, open Dead Space VR from Library > Unknown Sources, then run install.bat again.' }
    }
    Quest shell "am force-stop $Pkg"

    Step ('4/4 Copying the game data: {0:n1} GB, this takes a while' -f ($needKb / 1MB - 0.5))
    # adb push cannot create directories under Android/data on a clean install
    # (remote secure_mkdirs fails), so create the whole tree first.
    $mkdirs = Join-Path $Work 'mkdirs.sh'
    $lines = @("mkdir -p '$Drive' '$User/Documents/Electronic Arts/Dead Space' '$User/AppData/Local/Electronic Arts/Dead Space' '$User/AppData/Roaming' '$Files/shadercache'")
    foreach ($d in $Folders) {
        $root = (Resolve-Path -LiteralPath "$Game\$d").Path
        $lines += "mkdir -p '$Drive/$d'"
        foreach ($dir in Get-ChildItem -LiteralPath $root -Directory -Recurse) {
            $rel = ($d + '/' + $dir.FullName.Substring($root.Length + 1)).Replace('\', '/').Replace("'", "'\''")
            $lines += "mkdir -p '$Drive/$rel'"
        }
    }
    [System.IO.File]::WriteAllText($mkdirs, ($lines -join "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
    Quest push $mkdirs '/data/local/tmp/ds1-mkdirs.sh'
    Quest shell 'sh /data/local/tmp/ds1-mkdirs.sh && rm -f /data/local/tmp/ds1-mkdirs.sh'
    foreach ($d in $Folders) { Quest push --sync "$Game\$d" "$Drive/" }
    Quest push --sync "$PSScriptRoot\shadercache" "$Files/"
    $settings = "$User/AppData/Local/Electronic Arts/Dead Space/settings.txt"
    if (-not (QuestHas "[ -f '$settings' ]")) { Quest push "$PSScriptRoot\settings.txt" $settings }

    # VR settings and calibration. What is already in the player's file stays; only missing lines are added.
    Quest push "$PSScriptRoot\ds1_vr_settings.ini" '/data/local/tmp/ds1-settings.ini'
    Quest push "$PSScriptRoot\merge-settings.sh" '/data/local/tmp/ds1-merge.sh'
    Quest shell "sh /data/local/tmp/ds1-merge.sh /data/local/tmp/ds1-settings.ini $Files/ds1_vr_settings.ini"

    Write-Host 'Checking the copy...'
    foreach ($d in $Folders) {
        $n = [int](Quest shell "find $Drive/$d -type f | wc -l")
        if ($n -lt $count[$d]) { throw "$d is incomplete ($n of $($count[$d]) files). Run install.bat again." }
    }
    # Last, so an unfinished install does not look ready.
    foreach ($f in 'quest-caps.json', 'engine.env', 'source_mode') { Quest push "$PSScriptRoot\$f" "$Files/$f" }

    Write-Host "`nDone. In the headset open Library > Unknown Sources > Dead Space VR. The first start is slow." -ForegroundColor Green
    exit 0
} catch {
    Write-Host "`nSTOPPED: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
