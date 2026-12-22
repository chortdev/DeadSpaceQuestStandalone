# Dead Space VR for Meta Quest 3

Play **Dead Space (2008)** in first-person VR, running on the headset itself.
No PC is needed while playing.

Unofficial fan project, not affiliated with or endorsed by Electronic Arts.
Dead Space belongs to its owners. **You need your own copy of the PC game.**
The game data is not included and will not be provided.

> **No download yet.** Builds will appear on the Releases page.
> This repository is only for releases and does not contain source code.

**Status:** early version. Only Chapter 1 has been played so far. The intro and
other video files are not used.

## What you need

- Meta Quest 3 with [developer mode](https://developers.meta.com/horizon/documentation/native/android/mobile-device-setup/)
  turned on. Other headsets have not been tested.
- A PC with [adb](https://developer.android.com/tools/releases/platform-tools)
  and a USB cable.
- Your own Steam copy of Dead Space (2008). Other editions have not been tested.
- About 9 GB of free space on the headset for the whole game.

## Install

Each release has two files: the **APK** and **setup.zip** (three small settings
files the app needs).

1. Connect the headset, allow USB debugging inside it, and install the APK:

   ```
   adb install -r DeadSpaceVR.apk
   ```

2. Start the app once from **Library > Unknown Sources**, then close it. This
   creates its folder on the headset:
   `/sdcard/Android/data/com.ds1vr.xr/files`

3. Unpack `setup.zip` and copy the three files there:

   ```
   adb push engine.env source_mode quest-caps.json /sdcard/Android/data/com.ds1vr.xr/files/
   ```

4. Copy the game program. The app needs the unpacked Steam version of
   `Dead Space.exe`, named `Dead Space.steam-unwrapped.exe`. The original file
   from the Steam folder does not work. The right file has this SHA-256:
   `8825a2f081edf27673a5162b1833d43f4528d6faee2f6140b6b47daf54d18327`

   ```
   adb push "Dead Space.steam-unwrapped.exe" /sdcard/Android/data/com.ds1vr.xr/files/
   ```

5. Copy the game data. Open a terminal in the game folder
   (`steamapps/common/Dead Space`) and run these one at a time:

   ```
   adb shell mkdir -p /sdcard/Android/data/com.ds1vr.xr/files/prefix/drive_c
   adb push audiostreams frontend frontend_global_assets global_assets loading_screen scripts text text_assets /sdcard/Android/data/com.ds1vr.xr/files/prefix/drive_c/
   adb push ch01_flt ch02_med ch03_eng ch04_brg ch05_med ch06_hyd /sdcard/Android/data/com.ds1vr.xr/files/prefix/drive_c/
   adb push ch07_min ch08_brg ch09_mil ch10_crw ch11_flt ch12_col /sdcard/Android/data/com.ds1vr.xr/files/prefix/drive_c/
   ```

   The `movies` folder is not needed.

6. Start the app. The first start is slower than later ones.

**Updating:** install the new APK with `adb install -r`. Do not uninstall the
old one first, because that deletes the game data and your saves.

**Voice language:** the voices are whatever is in your `audiostreams` folder.
To change them, copy that folder from a game installed in another language.

## Controls

### Right controller: gun hand

| Input | Action |
|---|---|
| **Grip** (hold) | Aim |
| **Trigger** while aiming | Fire |
| **B** while aiming | Alternate fire |
| **Trigger** (hold) without aiming | Weapon picker: point at a weapon, then let go |
| **A** | Use: doors, items, stations |
| **Stick** left or right | Turn |
| **Stick click** | Reload |

### Left controller

| Input | Action |
|---|---|
| **Stick** | Walk |
| **Stick click** while walking | Run until you let the stick go |
| **Trigger** | Stasis: hold to aim it, let go to fire |
| **Grip** (hold) | Kinesis: pick up an object. Let go to drop it |
| **Trigger** while holding an object | Throw it |
| **Grip** near the gun | Hold the gun with two hands |
| **X** (hold) | Show the way to the objective |
| **Y** | Map |
| **Menu button** (hold 1 second) | VR Options |

Press **both sticks** together to pause.

### Things you do with your hands

- **Inventory:** put your left hand next to the left side of your head and
  squeeze the grip. Do it again to close. It does not open while you aim.
- **Melee:** swing either hand.
- **Stomp:** look down and push both hands down fast together.
- **Grabbed by an enemy:** shake both controllers.
- **Doors, saves, shops and benches:** touch them with your hand, or press A.
- **Menus:** point the beam from your hand and pull the trigger. In flat menus,
  A selects and B or X goes back.
- **Health and stasis:** shown on your wrist and hand.
- **Zero gravity:** aim at a surface and pull the left trigger to jump to it.
- **Mounted cannon:** move your hand to aim and pull the trigger. No grip needed.

## VR Options

Hold the left Menu button for one second. The most useful settings:

- **Calibrate hands:** if the hands do not match your real ones.
- **Menu distance** and **Menu width:** size and place of flat menus.
- **Melee gesture** and **Stomp gesture:** turn them off if they trigger by
  accident.
- **Manual reload:** reload with your hands instead of the button.

## If something goes wrong

- **You see a Dead Space menu that does not react:** `source_mode` or
  `engine.env` is missing. Repeat step 3.
- **The game does not start:** check the file name and SHA-256 in step 4, then
  check that the folders from step 5 are directly inside `drive_c`.
- **Reporting a problem:** open an issue and say what you were doing. Attach
  `engine.log` and `ds1xr.log` from the app's folder.
