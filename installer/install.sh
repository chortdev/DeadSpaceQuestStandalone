#!/usr/bin/env bash
# Installs Dead Space VR on a Quest 3 from the DATA folders of your own game.
# Linux and macOS (bash 3.2 or newer).
# Usage: ./install.sh ["/path/to/Dead Space"]
# Safe to run again: it continues an interrupted copy and never deletes saves.
set -euo pipefail

pkg=com.ds1vr.xr
files=/sdcard/Android/data/$pkg/files
drive=$files/prefix/drive_c
user=$drive/users/chort          # fixed name inside the engine, not a real account
folders=(audiostreams frontend frontend_global_assets global_assets loading_screen text text_assets
         ch01_flt ch02_med ch03_eng ch04_brg ch05_med ch06_hyd ch07_min ch08_brg ch09_mil ch10_crw ch11_flt ch12_col)
here=$(cd "$(dirname "$0")" && pwd)

die() { printf '\nSTOPPED: %s\n' "$*" >&2; exit 1; }
step() { printf '\n== %s\n' "$*"; }
q() { adb -s "$serial" "$@" </dev/null; }

find_game() {
    local root lib
    # Zip contents, or the extracted zip folder, placed inside the game folder.
    for lib in "$here/.." "$here/../.."; do
        [ -d "$lib/global_assets" ] && { (cd "$lib" && pwd); return; }
    done
    for root in "$HOME/Library/Application Support/Steam" "$HOME/.steam/steam" "$HOME/.local/share/Steam" \
                "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"; do
        [ -d "$root" ] || continue
        while IFS= read -r lib; do
            [ -d "$lib/steamapps/common/Dead Space/global_assets" ] &&
                { echo "$lib/steamapps/common/Dead Space"; return; }
        done < <(echo "$root"; sed -n 's/.*"path"[[:space:]]*"\(.*\)".*/\1/p' "$root/steamapps/libraryfolders.vdf" 2>/dev/null)
    done
    return 1
}

# Files of the release zip sit in files/ next to this script.
data=$here/files
for f in DeadSpaceVR.apk engine.env source_mode quest-caps.json settings.txt ds1_vr_settings.ini merge-settings.sh shadercache; do
    [ -e "$data/$f" ] || die "files/$f is missing. Extract the whole zip again."
done
command -v adb >/dev/null || die 'adb not found. Install it (macOS: brew install android-platform-tools; Debian/Ubuntu: sudo apt install adb).'

step '1/4 Finding your game'
game=${1:-$(find_game || true)}
# Without -r, a folder dragged into the terminal loses its backslashes.
[ -n "$game" ] || [ ! -t 0 ] || read -p 'Game not found. Drag the "Dead Space" folder here and press Enter: ' game
[ -n "$game" ] || die 'Game not found. Run: ./install.sh "/path/to/Dead Space"'
for d in "${folders[@]}"; do
    [ -d "$game/$d" ] || die "Not a complete Dead Space data folder: '$game'. Missing: $d"
done
echo "$game"

step '2/4 Connecting to the headset'
said=
for ((i = 0; ; i++)); do
    list=$(adb devices -l)
    serial=$(awk '$2 == "device" && /model:Quest_3S?( |$)/ {print $1; exit}' <<<"$list")
    [ -n "$serial" ] && break
    [ "$i" -lt 150 ] || die 'No Quest 3 found.'
    if grep -q unauthorized <<<"$list"; then say='Put the headset on and accept "Allow USB debugging".'
    else say='Waiting for the Quest 3: connect it by USB, turn it on, and check that developer mode is enabled.'; fi
    [ "$say" = "$said" ] || { echo "$say"; said=$say; }
    sleep 2
done
echo "Quest found: $serial"
# Another data folder in engine.env means a hand-made setup whose saves would seem to vanish.
old=$(q shell "grep ^DS1_WINE_PREFIX= $files/engine.env 2>/dev/null" | tr -d '\r' || true)
[ -z "$old" ] || [ "$old" = "DS1_WINE_PREFIX=$files/prefix" ] || die "This headset has a custom setup ($old). Nothing was changed."

need_kb=$(($(cd "$game" && du -skc "${folders[@]}" | tail -1 | cut -f1) + 512000))
have_kb=$(q shell 'df -k /sdcard | tail -1' | awk '{print $4}')
done_kb=$(q shell "du -sk $drive 2>/dev/null" | awk '{print $1}' || true)
[ $((have_kb + ${done_kb:-0})) -ge "$need_kb" ] ||
    die "Not enough space on the headset: $(((need_kb - have_kb - ${done_kb:-0}) / 1048576 + 1)) GB more is needed."

step '3/4 Installing the app'
q install -r "$data/DeadSpaceVR.apk" ||
    die 'The app was not installed. If the message above says UPDATE_INCOMPATIBLE, do NOT uninstall the old app before you back up your saves.'
if ! q shell "[ -d $files ]"; then
    # Only the app itself can create this folder with the right owner.
    echo 'Starting the app once. Put the headset on if nothing happens.'
    q shell "am start -n $pkg/android.app.NativeActivity" >/dev/null
    for ((i = 0; i < 60; i++)); do q shell "[ -d $files ]" && break; sleep 2; done
    q shell "[ -d $files ]" || die 'The app did not start. Open Dead Space VR from Library > Unknown Sources, then run this again.'
fi
q shell "am force-stop $pkg"

step "4/4 Copying the game data: $((need_kb / 1048576)) GB, this takes a while"
# adb push cannot create directories under Android/data on a clean install, so create the whole tree first.
quote() { local s=${1//\'/\'\\\'\'}; printf "mkdir -p '%s'\n" "$s"; }
{
    for d in "$files/shadercache" "$user/Documents/Electronic Arts/Dead Space" \
             "$user/AppData/Local/Electronic Arts/Dead Space" "$user/AppData/Roaming"; do quote "$d"; done
    (cd "$game" && find "${folders[@]}" -type d) | while IFS= read -r d; do quote "$drive/$d"; done
} | adb -s "$serial" shell sh
for d in "${folders[@]}"; do q push --sync "$game/$d" "$drive/"; done
q push --sync "$data/shadercache" "$files/"
settings="$user/AppData/Local/Electronic Arts/Dead Space/settings.txt"
q shell "[ -f '$settings' ]" || q push "$data/settings.txt" "$settings"

# VR settings and calibration. What is already in the player's file stays; only missing lines are added.
q push "$data/ds1_vr_settings.ini" /data/local/tmp/ds1-settings.ini
q push "$data/merge-settings.sh" /data/local/tmp/ds1-merge.sh
q shell "sh /data/local/tmp/ds1-merge.sh /data/local/tmp/ds1-settings.ini $files/ds1_vr_settings.ini"

echo 'Checking the copy...'
for d in "${folders[@]}"; do
    want=$(find "$game/$d" -type f | wc -l)
    got=$(q shell "find $drive/$d -type f | wc -l" | tr -d '\r')
    [ "$got" -ge "$want" ] || die "$d is incomplete ($got of $want files). Run this again."
done
# Last, so an unfinished install does not look ready.
for f in quest-caps.json engine.env source_mode; do q push "$data/$f" "$files/$f"; done

printf '\nDone. In the headset open Library > Unknown Sources > Dead Space VR. The first start is slow.\n'
