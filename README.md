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
- The game usually runs at **60-72 fps** on Quest 3. Crowded or dark places can
  still drop to about 50. Optimization is still in progress.
- Every gun has its own manual reload. If one does not finish, click the right
  stick to reload.

**Planned:**

- more testing of zero gravity, and of the whole game through to the end. So far
  only the first chapters have been played.

The video logs and the intro movie are optional: the setup asks whether to copy them
(0.8 GB). The game runs without them.

## What you need

- A headset with [developer mode](https://developers.meta.com/horizon/documentation/native/android/mobile-device-setup/)
  turned on:

  | Headset | State |
  |---|---|
  | **Quest 3** | Tested |
  | **Quest 2** | Version 1.0.0 crashed at launch. Since 1.1.0 there is a fix, but nobody has confirmed it on a real Quest 2 yet |
  | **Pico 4** | Support is included, but it was never tried on a real one |

  It is the same APK for all of them.
- Your own Steam copy of Dead Space (2008), installed on a PC. Only its data
  folders are copied; the game program is included in the app.
- A USB cable.
- Free space on the headset: about 7 GB if you use the PC script, about 15 GB if
  you choose the game folder in the headset (you can delete your copy afterwards).

## Install

Everything except your game files is inside one file, `DeadSpaceVR.apk`. There
are two ways to install it. Both end with the same game.

### Way 1: choose the game in the headset (no script, no adb)

1. Download **`DeadSpaceVR.apk`** from the [Releases page](../../releases) and
   install it with [SideQuest](https://sidequestvr.com/) or any other tool that
   installs APK files.
2. Connect the headset to the PC and copy your whole **`Dead Space`** game folder
   (the one with `global_assets` in it) to the headset, for example into
   `Download`. An `.iso` file with that folder inside works too.

   To find the folder in Steam: right-click the game, then
   **Manage > Browse local files**.
3. In the headset open **Library > Unknown Sources > Dead Space VR**. A window
   opens. Press **Choose the game folder** or **Choose an .iso file** and pick
   what you copied.
4. Keep the headset on while it copies. When it says that everything is ready,
   press **Start the game**. You can delete the folder or the `.iso` from
   `Download` now.

If the copy is interrupted, open the app and choose the folder again. It
continues where it stopped.

An image of the original **install disc** does not work: the game on it is still
packed. Install the game on a PC first and copy the installed folder.

### Way 2: a PC script copies the game

1. Download **`DeadSpaceVR-1.2.0.zip`** from the [Releases page](../../releases)
   and extract it.
2. Connect the headset by USB, turn it on, and allow USB debugging inside the
   headset.
3. Run the script. It finds your Steam copy, installs the app and copies the game
   (about 7 GB, this takes a while).

   - **Windows:** double-click `install.bat`. It downloads adb from Google if you
     do not have it.
   - **Linux:** `bash install.command`. It downloads adb from Google if you do not
     have it.
   - **macOS:** right-click `install.command` and choose Open. It downloads adb from
     Google if you do not have it. If macOS blocks the script, allow it in
     **System Settings > Privacy & Security**, then open it again.

   **The game is not found?** Put the script and `DeadSpaceVR.apk` into the
   `Dead Space` game folder and run the script there.
4. In the headset open **Library > Unknown Sources > Dead Space VR**.

You can run the script again at any time. It continues an interrupted copy and
never deletes saves. The scripts are also in [`installer/`](installer/) for
reference.

The first start is slower than later ones.

### Updating

Install the new `DeadSpaceVR.apk` over the old one. That is all: the game files,
your saves and your VR settings stay. **Do not uninstall the old app first**,
because that deletes the game files and your saves.

Versions before 1.2.0 did not copy the movies. After the update the app offers them
once; choose **Start the game** to play without them.

### Languages

**Options > VR Settings** has **Text language** and **Voice language**. They offer the
languages that your copy of the game has, and change at the next start. To get another
voice language, run the PC script with a game installed in that language. Subtitles are
switched on in the game's own **Options > Audio**.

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
- **Grabbed by an enemy, or covered by the small ones:** shake both controllers, or
  press **A** again and again.
- **Dragged by a tentacle:** the gun stays in your hand. Hold the right grip to aim, and
  shoot with the right trigger. The Plasma Cutter fires once for each pull. To change the
  gun, let go of the grip and use the weapon cross as always.
- **Lifts with several floors:** at the open panel push the right stick up or down to
  choose the floor, then press **A**.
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

- **Cheats:** infinite health, ammo, stasis, oxygen, credits and power nodes, maximum gun
  damage, 25 inventory slots, enemies ignore you. All are off until you turn them on.
  Credits and power nodes you got this way stay in your save.
- **Send logs:** sends a report about a problem, see below.

## If something goes wrong

- **After a crash** the next start asks whether to send the log. Press **A** to
  send it or **B** to skip. You can also send it at any time from
  **Options > VR Settings > Send logs**. You get a report number: write it in the
  [issue](../../issues) together with what you were doing.

  Nothing is sent unless you press A. What is sent: the game logs, crash details,
  VR settings, headset model, and the system and game version. Reports are
  deleted after 30 days.
- **The app asks for the game folder again:** the copy did not finish. Choose the
  folder again, or run the PC script again. It continues where it stopped.
- **"This is not the Dead Space folder" or "not a complete Dead Space folder":**
  choose the folder that has `global_assets` and `ch01_flt` directly inside it.
  In Steam, check the files with **Properties > Installed Files > Verify**.
- **The title picture stays and nothing happens:** close the app and open it
  again.
- **The headset has no file picker, or it does not open:** use the PC script.
