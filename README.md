# Dead Space VR for Meta Quest 3
# **BETA**

Play **Dead Space (2008)** in first-person VR, running on the headset itself.
No PC is needed while playing.

Unofficial fan project, not affiliated with or endorsed by Electronic Arts.
Dead Space belongs to its owners. **You need your own copy of the PC game.**
The game data files are not included and will not be provided.

Download the zip from the [Releases page](../../releases). This repository holds
releases, installer scripts and the install guide; it does not contain the
game's source code.

> **Notice:** tested only with the **Steam version** of Dead Space (2008). Other
> editions, including EA, may not work.

## Current state

- **Real stereo 3D:** each eye gets its own picture.
- The game runs at **72 fps** most of the time on Quest 3. Crowded or dark places
  can still drop to 50-60. Optimization is still in progress.
- Every gun has its own manual reload. If one does not finish, click the right
  stick to reload.

**Planned:**

- more testing of zero gravity, and of the whole game through to the end. So far
  only Chapter 1 has been played.

The intro and other video files are not used.

## What you need

- Meta Quest 3 with [developer mode](https://developers.meta.com/horizon/documentation/native/android/mobile-device-setup/)
  turned on. Other headsets have not been tested.
- A PC with a USB cable. There are installers for Windows (downloads adb if it
  is missing) Linux and macOS
  (both need `adb` installed: `sudo apt install adb`, or on a Mac
  `brew install android-platform-tools`).
- Your own Steam copy of Dead Space (2008). Only its DATA folders are copied;
  the game program is included in the app.
- About 9 GB of free space on the headset for the whole game.

## Install

Each release is one zip file with the app, the settings and the installer.
The installer scripts are also in [`installer/`](installer/) for reference;
use the copies inside the release zip.

1. Download the release zip and extract it on your PC.

2. Connect the Quest 3 by USB, turn it on, and allow USB debugging inside the
   headset.

3. Double-click `install.bat`. It finds your Steam copy, installs the app and
   copies the game data (about 9 GB, this takes a while).

   **Another edition (untested):** copy `install.bat` and the `files` folder into the
   game folder (the one with `global_assets`), then run `install.bat` there.

   **Linux:** run `./install.sh` in the extracted folder instead. If it does not
   find the game, run `./install.sh "/path/to/Dead Space"`.

   **macOS:** right-click `install.command` and choose Open (a double-click works
   after that). If it does not find the game, drag the game folder into the
   window. Or run `bash install.sh "/path/to/Dead Space"` in Terminal. Not yet
   tried on a real Mac.

4. In the headset open **Library > Unknown Sources > Dead Space VR**. The first
   start is slower than later ones.

**Updating:** extract the new release and run the installer again (or repeat
the manual steps below). Do not uninstall the old app first, because that
deletes the game data and your saves. The installer keeps your VR settings and
adds only the ones that are new.

**Voice language:** the voices are whatever is in your `audiostreams` folder.
To change them, copy that folder from a game installed in another language.

## Manual install with adb

The installer runs these steps for you. Use this route if you prefer your own
`adb` commands or are not on Windows. It needs `adb` in `PATH`, a USB cable and
the extracted release zip. The commands below are for bash (Linux, macOS, WSL
or Git Bash).

Set the paths once:

```bash
ZIP="$HOME/Downloads/DeadSpaceVR-1.0.0/DeadSpaceVR-1.0.0"   # extracted release folder
GAME="$HOME/.steam/steam/steamapps/common/Dead Space"    # your game folder
FILES=/sdcard/Android/data/com.ds1vr.xr/files
DRIVE=$FILES/prefix/drive_c
FOLDERS="audiostreams frontend frontend_global_assets global_assets loading_screen text text_assets ch01_flt ch02_med ch03_eng ch04_brg ch05_med ch06_hyd ch07_min ch08_brg ch09_mil ch10_crw ch11_flt ch12_col"
```

1. Install the app and let it create its folder on the headset:

   ```bash
   adb install -r "$ZIP/files/DeadSpaceVR.apk"
   adb shell am start -n com.ds1vr.xr/android.app.NativeActivity
   adb shell 'until [ -d /sdcard/Android/data/com.ds1vr.xr/files ]; do sleep 1; done'
   adb shell am force-stop com.ds1vr.xr
   ```

2. Create the folder tree on the headset. This is required on a clean install:
   `adb push` cannot create folders inside `Android/data` itself.

   ```bash
   {
     printf "mkdir -p '%s'\n" "$DRIVE" "$FILES/shadercache" \
       "$DRIVE/users/chort/Documents/Electronic Arts/Dead Space" \
       "$DRIVE/users/chort/AppData/Local/Electronic Arts/Dead Space" \
       "$DRIVE/users/chort/AppData/Roaming"
     (cd "$GAME" && find $FOLDERS -type d | while IFS= read -r d; do
       printf "mkdir -p '%s/%s'\n" "$DRIVE" "$d"
     done)
   } | adb shell sh
   ```

3. Copy the game DATA folders and the settings from the release zip:

   ```bash
   for d in $FOLDERS; do adb push --sync "$GAME/$d" "$DRIVE/"; done
   adb push --sync "$ZIP/files/shadercache" "$FILES/"
   SETTINGS="$DRIVE/users/chort/AppData/Local/Electronic Arts/Dead Space/settings.txt"
   adb shell "[ -f '$SETTINGS' ]" || adb push "$ZIP/files/settings.txt" "$SETTINGS"
   adb push "$ZIP/files/ds1_vr_settings.ini" /data/local/tmp/ds1-settings.ini
   adb push "$ZIP/files/merge-settings.sh" /data/local/tmp/ds1-merge.sh
   adb shell "sh /data/local/tmp/ds1-merge.sh /data/local/tmp/ds1-settings.ini $FILES/ds1_vr_settings.ini"
   for f in quest-caps.json engine.env source_mode; do adb push "$ZIP/files/$f" "$FILES/$f"; done
   ```

4. Start the app from **Library > Unknown Sources > Dead Space VR**.

The game program is inside the APK (`assets/guest-exe.bin`). On the first live
start the app extracts it to `files/Dead Space.steam-unwrapped.exe`
(SHA-256 `8825a2f081edf27673a5162b1833d43f4528d6faee2f6140b6b47daf54d18327`).
Do not copy `Dead Space.exe`, `scripts` or `movies` from the Steam folder.

## Controls

### Right controller: gun hand

| Input | Action |
|---|---|
| **Grip** (hold) | Aim |
| **Trigger** while aiming | Fire |
| **B** while aiming | Alternate fire |
| **Trigger** (hold) without aiming | Weapon cross: move your hand towards a weapon, then let go. Works while you hold an object with kinesis |
| **A** | Use: doors, items, stations |
| **Stick** left or right | Turn |
| **Stick click** | Reload without the hand movements |

### Left controller

| Input | Action |
|---|---|
| **Stick** | Walk |
| **Stick click** while walking | Run until you let the stick go |
| **Trigger** | Stasis: hold to aim it, let go to fire |
| **Grip** (hold) | Kinesis: pick up an object. Let go to drop it. You can shoot while you hold it |
| **Trigger** while holding an object | Throw it |
| **Grip** near the gun | Hold the gun with two hands |
| **X** (hold) | Show the way to the objective |
| **Y** | Stomp |
| **Menu button** (tap) | Pause |

Press **both sticks** together to pause.

### Things you do with your hands

- **Inventory:** put your left hand next to the left side of your head and
  squeeze the grip. Do it again to close. Point the beam at the tabs to open the
  map, the mission log and the database. You can walk, turn, aim and shoot while
  it is open.
- **Health, stasis and air packs** hang at your hips if you carry any. Touch
  one with the fingers of your left hand until it turns cyan, hold the grip to take it, and pull
  the left trigger to use it. Let go of the grip to put it back.
- **Manual reload** (all with the left grip, new magazines are at your left hip):
  - **Plasma Cutter, Line Gun, Flamethrower:** take the glowing magazine, pull it
    out and let go. Take a new one at the hip and push it in.
  - **Pulse Rifle:** flick the gun down hard, or pull the magazine out by hand.
    Then put a new one into the part that hangs down.
  - **Ripper:** pull the guard back, take a new blade at the hip, bring it to the
    gun, then close the guard.
  - **Contact Beam:** take the front frame, pull it back a little, push it far
    forward and bring it back.
  - **Force Gun:** pump it. Hold the gun with your left hand, pull back and push
    forward. It needs one pump after every shot.
- **Punch:** swing either hand. One punch can follow another straight away.
- **Stomp:** press Y, or look down and push both hands down fast together.
- **Grabbed by an enemy:** shake both controllers.
- **Dragged by a tentacle:** hold the right grip to aim, move the gun with the right
  stick, shoot with the right trigger. The left stick changes the weapon.
- **Doors and items:** touch them with your hand, or press A.
- **Save stations, shops and workbenches** open when you walk up with the gun
  lowered, and close when you walk away. The game does not pause.
- **Menus:** point the beam from your hand and pull the trigger. In flat menus,
  A selects and B or X goes back.
- **Health and stasis:** shown on your wrist and hand.
- **Zero gravity:** aim at a surface and pull the left trigger to jump to it.
- **Mounted cannon:** move your hand to aim and pull the trigger. No grip needed.

### VR settings

Open **Options > VR Settings** in the main menu or the pause menu: snap or smooth
turning, seated play, arm view, eye height, hip packs, manual reload, gestures,
stations and calibration of the hands, gauges, inventory and packs.

## If something goes wrong

- **You see a Dead Space menu that does not react:** `source_mode` or
  `engine.env` is missing. Run `install.bat` again, or repeat manual step 3.
- **The game does not start:** check that the DATA folders from your Steam copy
  are directly inside `drive_c` on the headset, then run `install.bat` again.
  You do not need to copy `Dead Space.exe`; the game program is already in the
  app.
- **Manual `adb push` fails with `remote secure_mkdirs failed`:** run manual
  step 2 before step 3 so all folders already exist on the headset.
- **Reporting a problem:** open an issue and say what you were doing. Attach
  `engine.log` and `ds1xr.log` from the app's folder.
