<# : Dead Space VR, copies the game to the headset. Put this file into the "Dead Space" folder and double-click it.
@echo off
set "DS1VR_BAT=%~f0"
rem A PowerShell 7 parent leaks its module path into Windows PowerShell and breaks Expand-Archive.
set "PSModulePath="
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression (Get-Content -LiteralPath $env:DS1VR_BAT -Raw)"
set RC=%ERRORLEVEL%
if not defined DS1VR_NOPAUSE pause
exit /b %RC%
#>
# Installs DeadSpaceVR.apk when it lies next to this file, then copies the DATA folders of the
# player's own game. Everything else is inside the APK.
# Safe to run again: it continues an interrupted copy and never deletes saves.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

$Here  = Split-Path -Parent $env:DS1VR_BAT
$Apk   = Join-Path $Here 'DeadSpaceVR.apk'
$Pkg   = 'com.ds1vr.xr'
$Files = "/sdcard/Android/data/$Pkg/files"
$Drive = "$Files/prefix/drive_c"
$Mark  = "$Files/setup_unfinished"    # the app asks for the game folder while it exists
$AdbUrl = 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip'
$Folders = 'audiostreams frontend frontend_global_assets global_assets loading_screen movies text text_assets ch01_flt ch02_med ch03_eng ch04_brg ch05_med ch06_hyd ch07_min ch08_brg ch09_mil ch10_crw ch11_flt ch12_col' -split ' '
$Work = Join-Path $env:LOCALAPPDATA 'DeadSpaceVR-setup'

function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Headset { & $script:Adb -s $script:Serial @args; if ($LASTEXITCODE) { throw "adb $($args[0]) failed. Check the cable and run this again, it will continue." } }
function HeadsetHas($test) { & $script:Adb -s $script:Serial shell $test | Out-Null; $LASTEXITCODE -eq 0 }

function Find-Game {
    if (Test-Path -LiteralPath "$Here\global_assets") { return $Here }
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
    throw 'Game not found. Put this file into the "Dead Space" game folder and run it there.'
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

function Wait-Headset {
    $said = ''
    for ($i = 0; $i -lt 150; $i++) {
        $list = & $Adb devices -l
        foreach ($line in $list) { if ($line -match '^(\S+)\s+device\s.*model:(Quest_|Pico|PICO|A8\w10|A9\w10)') { return $Matches[1] } }
        $say = if ($list -match 'unauthorized') { 'Put the headset on and accept "Allow USB debugging".' }
               else { 'Waiting for the headset: connect it by USB, turn it on, and check that developer mode is enabled.' }
        if ($say -ne $said) { Write-Host $say -ForegroundColor Yellow; $said = $say }
        Start-Sleep 2
    }
    throw 'No headset found.'
}

try {
    New-Item -ItemType Directory -Force $Work | Out-Null

    Step '1/4 Finding your game'
    $Game = Find-Game
    # Some players delete the movies to skip them; the game runs without.
    $movies = if (-not (Test-Path -LiteralPath "$Game\movies" -PathType Container)) { 'n' }
              elseif ($env:DS1VR_MOVIES) { $env:DS1VR_MOVIES }
              elseif ($env:DS1VR_NOPAUSE) { 'y' }
              else { Read-Host 'Copy the movies too: video logs and intro, 0.8 GB (optional)? [Y/n]' }
    if ($movies -like 'n*') { $Folders = $Folders -ne 'movies' }
    $missing = $Folders | Where-Object { -not (Test-Path -LiteralPath "$Game\$_" -PathType Container) }
    if ($missing) { throw "Not a complete Dead Space folder: '$Game'. Missing: $($missing -join ', ')" }
    Write-Host $Game

    Step '2/4 Connecting to the headset'
    $Adb = if ($env:DS1VR_ADB) { $env:DS1VR_ADB } else { Find-Adb }
    $Serial = if ($env:DS1VR_SERIAL) { $env:DS1VR_SERIAL } else { Wait-Headset }
    Write-Host "Headset found: $Serial"
    # Another data folder in engine.env means a hand-made setup whose saves would seem to vanish.
    $old = & $Adb -s $Serial shell "grep ^DS1_WINE_PREFIX= $Files/engine.env 2>/dev/null"
    if ($old -and $old.Trim() -ne "DS1_WINE_PREFIX=$Files/prefix") { throw "This headset has a custom setup ($old). Nothing was changed." }

    $size = @{}; $count = @{}
    foreach ($d in $Folders) {
        $m = Get-ChildItem -LiteralPath "$Game\$d" -Recurse -File | Measure-Object Length -Sum
        $size[$d] = $m.Sum; $count[$d] = $m.Count
    }
    $needKb = ($size.Values | Measure-Object -Sum).Sum / 1KB + 500MB / 1KB
    $haveKb = [double](((Headset shell 'df -k /sdcard | tail -1') -split '\s+')[3])
    $doneKb = [double]('0' + ((& $Adb -s $Serial shell "du -sk $Drive 2>/dev/null") -split '\s+')[0])
    if ($haveKb + $doneKb -lt $needKb) { throw ('Not enough space on the headset: {0:n1} GB more is needed.' -f (($needKb - $haveKb - $doneKb) / 1MB)) }

    Step '3/4 Installing the app'
    if (Test-Path -LiteralPath $Apk) {
        & $Adb -s $Serial install -r $Apk
        if ($LASTEXITCODE) { throw 'The app was not installed. If the message above says UPDATE_INCOMPATIBLE, an older build with another signature is installed. Do NOT uninstall it before you back up your saves.' }
    } elseif (HeadsetHas "pm path $Pkg") {
        Write-Host 'Already installed.'
    } else { throw 'Put DeadSpaceVR.apk next to this file, or install it on the headset first.' }
    if (-not (HeadsetHas "[ -d $Files ]")) {
        # Only the app itself can create this folder with the right owner.
        Write-Host 'Starting the app once. Put the headset on if nothing happens.' -ForegroundColor Yellow
        Headset shell "am start -n $Pkg/android.app.NativeActivity" | Out-Null
        for ($i = 0; $i -lt 60 -and -not (HeadsetHas "[ -d $Files ]"); $i++) { Start-Sleep 2 }
        if (-not (HeadsetHas "[ -d $Files ]")) { throw 'The app did not start. Put the headset on, open Dead Space VR from Unknown Sources, then run this again.' }
    }
    Headset shell "am force-stop $Pkg"

    Step ('4/4 Copying the game: {0:n1} GB, this takes a while' -f ($needKb / 1MB - 0.5))
    # adb push cannot create directories under Android/data on a clean install
    # (remote secure_mkdirs fails), so create the whole tree first.
    $mkdirs = Join-Path $Work 'mkdirs.sh'
    $lines = @("touch $Mark", "mkdir -p '$Drive'")
    if ($movies -like 'n*') { $lines += "touch $Files/setup_movies_asked" }  # the app does not ask again
    foreach ($d in $Folders) {
        $root = (Resolve-Path -LiteralPath "$Game\$d").ProviderPath
        $lines += "mkdir -p '$Drive/$d'"
        foreach ($dir in Get-ChildItem -LiteralPath $root -Directory -Recurse) {
            $rel = ($d + '/' + $dir.FullName.Substring($root.Length + 1)).Replace('\', '/').Replace("'", "'\''")
            $lines += "mkdir -p '$Drive/$rel'"
        }
    }
    [System.IO.File]::WriteAllText($mkdirs, ($lines -join "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
    Headset push $mkdirs '/data/local/tmp/ds1-mkdirs.sh'
    Headset shell 'sh /data/local/tmp/ds1-mkdirs.sh && rm -f /data/local/tmp/ds1-mkdirs.sh'
    foreach ($d in $Folders) { Headset push --sync "$Game\$d" "$Drive/" }

    Write-Host 'Checking the copy...'
    foreach ($d in $Folders) {
        $n = [int](Headset shell "find $Drive/$d -type f | wc -l")
        if ($n -lt $count[$d]) { throw "$d is incomplete ($n of $($count[$d]) files). Run this again." }
    }
    Headset shell "rm -f $Mark"  # last, so an unfinished copy does not look ready

    Write-Host "`nDone. In the headset open Dead Space VR (Library > Unknown Sources). The first start is slow." -ForegroundColor Green
    exit 0
} catch {
    Write-Host "`nSTOPPED: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
