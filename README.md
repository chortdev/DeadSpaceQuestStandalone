# Dead Space VR for Meta Quest 3

Play **Dead Space (2008)** in first-person VR, running on the headset itself.
No PC is needed while playing.

Unofficial fan project, not affiliated with or endorsed by Electronic Arts.
Dead Space belongs to its owners. **You need your own copy of the PC game.**
The game data files are not included and will not be provided.

> **No download yet.** Builds will appear on the Releases page.
> This repository is only for releases and does not contain source code.

**Status:** early version. Only Chapter 1 has been played so far. The intro and
other video files are not used.

## What you need

- Meta Quest 3 with [developer mode](https://developers.meta.com/horizon/documentation/native/android/mobile-device-setup/)
  turned on. Other headsets have not been tested.
- A Windows PC with a USB cable. The installer downloads adb if it is missing.
- Your own Steam copy of Dead Space (2008). Other editions have not been tested.
  Only its DATA folders are copied; the game program is included in the app.
- About 9 GB of free space on the headset for the whole game.

## Install

Each release is one zip file with the app, the settings and an installer.

1. Download the release zip and extract it on your PC.

2. Connect the Quest 3 by USB, turn it on, and allow USB debugging inside the
   headset.

3. Double-click `install.bat`. It finds your Steam copy, installs the app and
   copies the game data (about 9 GB, this takes a while).

4. In the headset open **Library > Unknown Sources > Dead Space VR**. The first
   start is slower than later ones.

**Updating:** extract the new release and run `install.bat` again. Do not
uninstall the old app first, because that deletes the game data and your saves.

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
  `engine.env` is missing. Run `install.bat` again.
- **The game does not start:** check that the DATA folders from your Steam copy
  are directly inside `drive_c` on the headset, then run `install.bat` again.
  You do not need to copy `Dead Space.exe`; the game program is already in the
  app.
- **Reporting a problem:** open an issue and say what you were doing. Attach
  `engine.log` and `ds1xr.log` from the app's folder.
