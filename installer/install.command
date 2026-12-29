#!/usr/bin/env bash
# Dead Space VR, copies the game to the headset (Linux and macOS, bash 3.2 or newer).
# Put this file into the "Dead Space" folder and run it: bash install.sh
# Installs DeadSpaceVR.apk when it lies next to this file, then copies the DATA folders of the
# player's own game. Everything else is inside the APK.
# Safe to run again: it continues an interrupted copy and never deletes saves.
set -euo pipefail

pkg=com.ds1vr.xr
files=/sdcard/Android/data/$pkg/files
drive=$files/prefix/drive_c
mark=$files/setup_unfinished    # the app asks for the game folder while it exists
folders=(audiostreams frontend frontend_global_assets global_assets loading_screen movies text text_assets
         ch01_flt ch02_med ch03_eng ch04_brg ch05_med ch06_hyd ch07_min ch08_brg ch09_mil ch10_crw ch11_flt ch12_col)
here=$(cd "$(dirname "$0")" && pwd)

die() { printf '\nSTOPPED: %s\n' "$*" >&2; exit 1; }
step() { printf '\n== %s\n' "$*"; }
q() { adb -s "$serial" "$@" </dev/null; }

find_game() {
    local root lib
    [ -d "$here/global_assets" ] && { echo "$here"; return; }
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

# No package manager needed: Google's own build, kept for the next run.
find_adb() {
    local work=${XDG_CACHE_HOME:-$HOME/.cache}/DeadSpaceVR-setup os=linux
    command -v adb >/dev/null && return
    [ "$(uname -s)" = Darwin ] && os=darwin
    if [ ! -x "$work/platform-tools/adb" ]; then
        # The Linux build is for x86 only.
        [ "$os" = darwin ] || [ "$(uname -m)" = x86_64 ] || die 'adb not found. Install it with your package manager.'
        echo 'Downloading adb from Google...'
        mkdir -p "$work"
        curl -fL --progress-bar -o "$work/adb.zip" \
            "https://dl.google.com/android/repository/platform-tools-latest-$os.zip" ||
            die 'adb could not be downloaded. Check the internet connection and run this again.'
        unzip -qo "$work/adb.zip" -d "$work" || die "adb could not be unpacked into $work."
        rm -f "$work/adb.zip"
    fi
    PATH=$work/platform-tools:$PATH
}
find_adb

step '1/4 Finding your game'
game=$(find_game) || die 'Game not found. Put this file into the "Dead Space" game folder and run it there.'
# Some players delete the movies to skip them; the game runs without.
movies=y
if [ ! -d "$game/movies" ]; then movies=n
elif [ -n "${DS1VR_MOVIES:-}" ]; then movies=$DS1VR_MOVIES
elif [ -t 0 ]; then read -rp 'Copy the movies too: video logs and intro, 0.8 GB (optional)? [Y/n] ' movies; fi
case $movies in [Nn]*) movies=n; folders=($(printf '%s\n' "${folders[@]}" | grep -vx movies)) ;; esac
for d in "${folders[@]}"; do
    [ -d "$game/$d" ] || die "Not a complete Dead Space folder: '$game'. Missing: $d"
done
echo "$game"

step '2/4 Connecting to the headset'
serial=${DS1VR_SERIAL:-} said=
for ((i = 0; ; i++)); do
    [ -z "$serial" ] || break
    list=$(adb devices -l)
    serial=$(awk '$2 == "device" && /model:(Quest_|Pico|PICO|A8.10|A9.10)/ {print $1; exit}' <<<"$list")
    [ -n "$serial" ] && break
    [ "$i" -lt 150 ] || die 'No headset found.'
    if grep -q unauthorized <<<"$list"; then say='Put the headset on and accept "Allow USB debugging".'
    else say='Waiting for the headset: connect it by USB, turn it on, and check that developer mode is enabled.'; fi
    [ "$say" = "$said" ] || { echo "$say"; said=$say; }
    sleep 2
done
echo "Headset found: $serial"
# Another data folder in engine.env means a hand-made setup whose saves would seem to vanish.
old=$(q shell "grep ^DS1_WINE_PREFIX= $files/engine.env 2>/dev/null" | tr -d '\r' || true)
[ -z "$old" ] || [ "$old" = "DS1_WINE_PREFIX=$files/prefix" ] || die "This headset has a custom setup ($old). Nothing was changed."

need_kb=$(($(cd "$game" && du -skc "${folders[@]}" | tail -1 | cut -f1) + 512000))
have_kb=$(q shell 'df -k /sdcard | tail -1' | awk '{print $4}')
done_kb=$(q shell "du -sk $drive 2>/dev/null" | awk '{print $1}' || true)
[ $((have_kb + ${done_kb:-0})) -ge "$need_kb" ] ||
    die "Not enough space on the headset: $(((need_kb - have_kb - ${done_kb:-0}) / 1048576 + 1)) GB more is needed."

step '3/4 Installing the app'
if [ -f "$here/DeadSpaceVR.apk" ]; then
    q install -r "$here/DeadSpaceVR.apk" ||
        die 'The app was not installed. If the message above says UPDATE_INCOMPATIBLE, do NOT uninstall the old app before you back up your saves.'
elif q shell "pm path $pkg" >/dev/null; then echo 'Already installed.'
else die 'Put DeadSpaceVR.apk next to this file, or install it on the headset first.'; fi
if ! q shell "[ -d $files ]"; then
    # Only the app itself can create this folder with the right owner.
    echo 'Starting the app once. Put the headset on if nothing happens.'
    q shell "am start -n $pkg/android.app.NativeActivity" >/dev/null
    for ((i = 0; i < 60; i++)); do q shell "[ -d $files ]" && break; sleep 2; done
    q shell "[ -d $files ]" || die 'The app did not start. Open Dead Space VR from Unknown Sources, then run this again.'
fi
q shell "am force-stop $pkg"

step "4/4 Copying the game: $((need_kb / 1048576)) GB, this takes a while"
# adb push cannot create directories under Android/data on a clean install, so create the whole tree first.
quote() { local s=${1//\'/\'\\\'\'}; printf "mkdir -p '%s'\n" "$s"; }
{
    echo "touch $mark"
    [ "$movies" != n ] || echo "touch $files/setup_movies_asked"  # the app does not ask again
    (cd "$game" && find "${folders[@]}" -type d) | while IFS= read -r d; do quote "$drive/$d"; done
} | adb -s "$serial" shell sh
for d in "${folders[@]}"; do q push --sync "$game/$d" "$drive/"; done

echo 'Checking the copy...'
for d in "${folders[@]}"; do
    want=$(find "$game/$d" -type f | wc -l)
    got=$(q shell "find $drive/$d -type f | wc -l" | tr -d '\r')
    [ "$got" -ge "$want" ] || die "$d is incomplete ($got of $want files). Run this again."
done
q shell "rm -f $mark"  # last, so an unfinished copy does not look ready

printf '\nDone. In the headset open Dead Space VR (Library > Unknown Sources). The first start is slow.\n'
