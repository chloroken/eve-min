# EVE-min

A lightweight, portable client switcher for [EVE Online](https://www.eveonline.com/) on [KDE Plasma](https://kde.org/plasma-desktop/).

It is built for multiboxers who juggle many characters across fewer accounts, but it also works as a simple cycle switcher for gigaboxers. It does not show thumbnail previews. It was developed on [CachyOS](https://cachyos.org/) and works on other Arch-based distros. Other distros need the equivalent packages.

EVE-min is two small files and a character list. There is no daemon, no tray icon and no background process: nothing runs between keypresses. Each hotkey starts a short bash script, which hands a few lines of KWin script to Plasma's window manager and exits. Many other switchers keep a program running the whole time, often drawing live thumbnails, which costs memory and GPU while you play.

It is portable too: the folder can live anywhere, and deleting it uninstalls it. The only thing installed outside the folder is the small `kdotool` helper.

It is in line with EVE's [Terms of Service](https://support.eveonline.com/hc/en-us/articles/8414770561948-EVE-Online-Terms-of-Service): it only moves and minimizes windows, and never reads from or sends input to the game.

## Dynamic hotkeys

Number hotkeys switch between logged-in clients, in the order of your character list, not between fixed characters. If characters 1, 4 and 7 are logged in, the hotkeys are 1, 2 and 3. Log out of 7 and into 9, and they are still 1, 2 and 3.

## Minimizing for performance

Every switch minimizes the other clients, which lets EVE fully throttle them (see [why minimizing matters](#why-minimizing-matters)). This is a large performance gain, at the cost of thumbnail previews.

## Fast switching

Windows are moved by [KWin scripts](https://develop.kde.org/docs/plasma/kwin/) sent over D-Bus, so KWin itself does the work directly.

# How it works

`switch.sh` does nothing on its own: you run it with a flag, usually from a hotkey.

| Flag | What it does |
| --- | --- |
| `r` | Refresh: saves which characters from `characters.txt` are logged in, in that order. Other flags use this list. |
| `1`, `2`, `3`… | Switch to the Nth client in the saved list. Numbers past the end of the list do nothing. |
| `f` / `b` | Cycle forward / backward through the saved list, wrapping at the ends. |
| `c` | Cycle through every open EVE window, ignoring `characters.txt` and the saved list. This includes logged-out clients and, for now, the EVE Launcher. |
| `m` | Minimize all EVE windows (including the Launcher). |
| `k` | Close all EVE clients (ends every `exefile.exe` process). |

Switching brings the chosen client to the front and minimizes every other EVE window except the Launcher.

Press `r` again whenever you log characters in or out. Until you do, the hotkeys keep the old list.

`r` can be put in front of `f`, `b` or a number (`rf`, `rb`, `r1`) to refresh and switch in one press. Refreshing slows the switch down, so use these sparingly.

`f`/`b` and `c` each remember their own position. Number hotkeys don't move the `f`/`b` position. A flag the script doesn't recognise does nothing.

# Dependencies

- [KDE Plasma](https://kde.org/plasma-desktop/), for KWin scripting (strictly, only the [KWin compositor](https://github.com/KDE/kwin) is needed).
- `qdbus`, from the [qt5-tools](https://archlinux.org/packages/extra/x86_64/qt5-tools/) package. It may already be installed; check with `which qdbus`.

  ```
  sudo pacman -S qt5-tools
  ```
- [kdotool](https://github.com/jinliu/kdotool), for finding windows. This one-line install puts only the `kdotool` program in `/usr/local/bin`:

  ```
  curl -s -L https://github.com/jinliu/kdotool/releases/download/v0.2.3/kdotool-0.2.3-x86_64-unknown-linux-gnu.tar.gz | sudo tar xzf - -C /usr/local/bin/ kdotool
  ```

# Installation

1. Install the dependencies above.
2. Download EVE-min. Any folder works. The examples in this README use `~/Documents/eve-min`.

   ```
   git clone https://github.com/chloroken/eve-min ~/Documents/eve-min
   ```
3. Make the script executable:

   ```
   chmod +x ~/Documents/eve-min/switch.sh
   ```
4. Create your character list from the example, then edit it:

   ```
   cd ~/Documents/eve-min
   cp characters.example.txt characters.txt
   ```

   Put one character per line, written exactly as the window title (`EVE - Character Name`). The order of the lines is the order of your number hotkeys. Git ignores this file, so updates never overwrite it.
5. If you use Lutris instead of Steam, change the `windowclass` line near the top of `switch.sh` to `steam_app_default`.
6. Set up hotkeys (next section).

# Hotkeys

In `System Settings` → `Keyboard` → `Shortcuts`, choose `Add New` → `Command or Script`, give it a key, and use this command with the flag you want:

```
bash -c '~/Documents/eve-min/switch.sh 1'
```

Screenshots: [adding a new shortcut](https://i.imgur.com/OQn4WRL.png) · [defining the command and key](https://i.imgur.com/PJ1Zw2M.png)

An example setup (mine):

| Key | Flag | Does |
| --- | --- | --- |
| F1–F5 | `1`–`5` | Switch to client 1–5 |
| F6 | `r` | Refresh the client list |
| F7 | `m` | Minimize all clients |
| F8 | `c` | Cycle all clients |
| Ctrl + F8 | `k` | Close all clients |
| Mouse forward / back | `f` / `b` | Cycle forward / backward |

Day to day: log in your characters, press `r` once, then switch. Press `r` again after logging characters in or out.

# Plasma settings worth knowing

EVE-min only switches and minimizes. Plasma itself decides how windows animate, where they open and how they stack, and a few settings make a big difference. None of it is required, but it's worth a look.

## Turn off the minimize animation

Every switch minimizes a client, so a minimize animation adds delay to every keypress. In `System Settings` → `Appearance & Style` → `Animations`, set `Window minimize` to `None`, or drag `Global animation speed` to `Instant` to turn off all animations.

## Window rules

Window rules (`System Settings` → `Apps & Windows` → `Window Management` → `Window Rules`) set size, position, fullscreen, stacking and more for matching windows. They apply automatically, so the script doesn't have to.

EVE windows all share the window class `steam_app_8500` (`steam_app_default` under Lutris), but their titles tell them apart:

| Window | Title | Title match in a rule |
| --- | --- | --- |
| Launcher | `EVE Launcher` | Exact match `EVE Launcher` |
| Logged-out client (login or character select) | `EVE` | Exact match `EVE` |
| Logged-in client | `EVE - Character Name` | Substring match `EVE -` |

My rules, as an example of what's possible. Don't copy them blindly; experiment with your own:

| Rule | Matches | Settings |
| --- | --- | --- |
| EVE Launcher | Exact title `EVE Launcher`, normal windows | Size forced to 400 × 775 |
| EVE Clients (logged out) | Exact title `EVE` | Minimized: apply initially, so new clients open out of the way |
| EVE Clients (logged in) | Title containing `EVE -` | Position forced to the same spot on screen, fullscreen forced, kept below other windows |

Tips:

- Use `Detect Window Properties` in the rule editor and click an EVE window to fill in its class and title.
- A `Force` setting can't be changed by anything else, including this script. If you force a property the script also sets (minimized, keep above, keep below), test that switching still behaves the way you want.

# Why minimizing matters

A client that is out of focus, or on another virtual desktop, is only partly throttled if it isn't minimized. Minimizing triggers both of EVE's throttling layers, "not focused" and "window hidden", and a fully throttled client uses almost no GPU.

Test with 5 clients at maximum graphics settings:

| Setup | GPU use | Screenshots |
| --- | --- | --- |
| 1 active, 4 unfocused, 0 minimized | Close to the whole GPU | [1](https://i.imgur.com/WLiRVz2.png) · [2](https://i.imgur.com/DNjdWlJ.png) |
| 1 active, 0 unfocused, 4 minimized | Less than half the GPU | [1](https://i.imgur.com/Xo6U6Tr.png) · [2](https://i.imgur.com/RL25rqR.png) |

# Updating

From inside the EVE-min folder:

```
cd ~/Documents/eve-min
git pull
```

Your `characters.txt` and the `data` folder are ignored by git, so updating never touches them.

## Upgrading from v1.0 (before December 2026)

The repository's history was cleaned up in December 2026, so older copies can't `git pull`. Reinstall once:

1. Copy your `characters.txt` somewhere safe.
2. Delete the `eve-min` folder.
3. Follow [Installation](#installation) from step 2, then put your `characters.txt` back.

If you keep the same folder, your hotkeys keep working. The old version is still available as the [v1.0 release](https://github.com/chloroken/eve-min/releases/tag/v1.0).

# Uninstall

1. Delete the `eve-min` folder.
2. Remove `kdotool`:

   ```
   sudo rm /usr/local/bin/kdotool
   ```
3. Leave `qt5-tools` unless you know you don't need it.
4. Remove your EVE-min hotkeys and any EVE window rules you made.

# To do


- Have number hotkeys update the `f`/`b` position
- Remove `kdotool` as a dependency
- Make the D-Bus calls work across distros
- Keep the EVE Launcher out of the `c` cycle
