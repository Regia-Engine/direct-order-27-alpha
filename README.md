# Direct Order 27 alpha

![Direct Order 27 mark](.github/media/mark.svg)

**Hover-tank strategy and first-person combat on Europa, Mars and Ganymede.**
Command the base from your cockpit, or fly wing for someone who does.

Direct Order 27 is set in 2161, in a solar system the machines have already stripped and left behind as scrap. Nothing makes more of it, so every wreck matters and the factions fight over each one. The alpha has two of them, the Remainder and Area 52, on three battlegrounds: Bore Twelve on Europa, The Switchbacks on Mars and Washboard on Ganymede.

A match has two jobs. The commander holds the Reclaimer: deploy it on a geyser, build the base and the fleet, and give orders from your own cockpit. Everyone else on the team is a wingman: escort, raid, scout, or take the fight to the enemy's base. Lose your hull and you eject; on foot you fight as a Rifleman, Sniper, Gunner or Jetpack, and only a pilot can get inside a building. Scrap is the only resource, lives are clones, and Steve keeps the score and calls the big moments out loud.

| | |
|---|---|
| ![The Switchbacks on Mars](.github/media/shot-mars-road.jpg) | ![Bore Twelve on Europa](.github/media/shot-europa-pilot.jpg) |
| ![Bore Twelve on Europa](.github/media/shot-europa-borehole.jpg) | ![The Switchbacks on Mars](.github/media/shot-mars-pilot.jpg) |

Stills of the game's own ships, pilots and maps. More about the game: [directorder27.com](https://directorder27.com).

**In the alpha now:** two factions with their skirmisher, raider and warhull, plus the Reclaimer, Scavenger, Constructor, Turret and pilots on foot; three battlegrounds; a lobby where you pick your faction, ship, loadout and kit and ready up; Combat Exercises 0 (Controls) and 1 (Boots and Hulls) on the main menu; player-hosted matches; replays with observer cameras; photo mode; and every key binding in one plain-text file you can read and edit.

Everything that changed in the current build, and what is known to be broken, is in the notes of the latest release: [Releases](../../releases).

## Install on Linux (Arch, CachyOS, Ubuntu, Debian)

1. Open a terminal, paste this line, and press Enter:

   ```
   curl -fsSL https://raw.githubusercontent.com/Regia-Engine/direct-order-27-alpha/main/install.sh | bash
   ```

   On Ubuntu or Debian, paste this line instead (they come without `curl`):

   ```
   wget -qO- https://raw.githubusercontent.com/Regia-Engine/direct-order-27-alpha/main/install.sh | bash
   ```

2. Wait. It checks your system, picks the package that fits your graphics card (see **Packages** below), installs anything missing (it may ask for your password once), downloads the game in parts (an interrupted download carries on when you run the line again) and checks every part. The first start builds shader caches and shows its progress; that can take several minutes.

3. Play: open **Direct Order 27 (alpha)** from your app menu, or type `do27` in a terminal. The first time, the game asks you to choose your alpha username.

## Install on Windows

1. Open PowerShell: press the Windows key, type `powershell`, and press Enter. Paste this line (right-click pastes), and press Enter:

   ```
   irm https://raw.githubusercontent.com/Regia-Engine/direct-order-27-alpha/main/install.ps1 | iex
   ```

2. Wait. It checks your PC (Windows version, graphics card, free space), downloads the game in parts (if the download stops, run the same line again and it carries on) and checks the download. It doesn't need administrator rights.

3. Play: open **Direct Order 27 (alpha)** from the Start menu or the shortcut on your desktop, or type `do27` in a new PowerShell window. The first time, the game asks you to choose your alpha username.

### If Windows warns you about the game

The alpha isn't signed with a certificate yet, so Windows may not know it:

- **A blue box, "Windows protected your PC":** click **More info**, then **Run anyway**. You only see this once.
- **"Smart App Control blocked an app":** Smart App Control has no "run anyway". The installer tells you if it's on. To play, turn it off: Start > **Windows Security** > **App & browser control** > **Smart App Control settings** > **Off**.
- **Your antivirus removes or blocks `do27_launcher.exe`:** allow the folder `%LOCALAPPDATA%\DO27-alpha` in your antivirus, then run the install line again.

## Packages: LOW and HIGH

The installer reads your graphics card's video memory and picks one package. They differ only in texture detail:

| Package | Chosen when | Download | Installed |
| --- | --- | --- | --- |
| LOW | under 10 GB of video memory, graphics built into the CPU, or under 12 GB of RAM | about 13 GB | about 17 GB |
| HIGH | 10 GB of video memory or more (20 GB cards get HIGH too) | about 19 GB | about 24 GB |

This alpha (v0.1.5) ships LOW and HIGH only. ULTRA returns in a later update; if you had ULTRA, the install line gives you HIGH for now.

The exact sizes of the current build are in its release notes. An update keeps the package you have. To choose one yourself, set `DO27_TIER` to `low` or `high` before the install line, for example on Linux: `DO27_TIER=low curl -fsSL https://raw.githubusercontent.com/Regia-Engine/direct-order-27-alpha/main/install.sh | bash`. On Windows: `$env:DO27_TIER='low'` in the same PowerShell window first.

## What you need

On Linux:

- Arch Linux or CachyOS (64-bit), updated in the last year (`sudo pacman -Syu`), or Ubuntu 22.04 or 24.04 (64-bit), or Debian 12 or 13 (64-bit)
- On Ubuntu with an NVIDIA card: the NVIDIA driver, installed before the game. Open **Software & Updates > Additional Drivers**, pick the recommended NVIDIA driver, restart, then run the install line. The installer never installs an NVIDIA driver itself. AMD and Intel cards need nothing extra.
- On Debian with an NVIDIA card: enable the `contrib` and `non-free` sources, run `sudo apt install nvidia-driver firmware-misc-nonfree` ([Debian guide](https://wiki.debian.org/NvidiaGraphicsDrivers)), restart, then run the install line.
- On Debian, your account needs `sudo` (if you set a root password during setup, it doesn't have it). The installer tells you the one `su -c` line to run instead if it can't use `sudo`.
- A graphics card with Vulkan: an NVIDIA RTX 2080 or newer, or an AMD RX 6000 or newer
- An NVMe SSD with 20 to 30 GB free, depending on the package (see **Packages**; the installer checks it)
- 16 GB of RAM

On Windows:

- Windows 10 (version 21H2 or newer) or Windows 11, 64-bit
- A graphics card with DirectX 12 and an up-to-date driver: an NVIDIA RTX 2080 or newer, or an AMD RX 6000 or newer
- An SSD with 20 to 30 GB free on the drive Windows is on, depending on the package (see **Packages**; the installer checks it)
- 16 GB of RAM

**Weaker PCs.** The floor the alpha is being tuned for is the **ULTRA LOW** graphics setting: a 64-bit quad-core CPU, 6 GB of RAM, and integrated graphics of the AMD Radeon 610M or Intel Iris Xe class, with Vulkan (Linux) or DirectX 12 (Windows). That is a target the team is still working toward, not a promise yet. On such a PC, install the LOW package and use the **ULTRA LOW** graphics setting in the game (**Settings > VIDEO**). A weak PC that was on Low is moved to ULTRA LOW once, the first time the game starts; after that, your choice stays.

## Update

The game updates itself: each time you start it, it checks for a new alpha build and installs it first (on Windows a window shows the download). An update downloads only the parts that changed, so a small patch is a few MB. Running the install line again also updates it.

**Coming from an earlier alpha build (v0.1.4 or older)?** Its updater can no longer reach its download location, so it will not update by itself. Run the install line for your system once. It installs the current build over the old one, keeps your settings, keys and alpha username, and from then on the game updates itself again. This one time it downloads the whole package, not just a patch, so allow for the full download size.

## Uninstall

On Linux:

```
do27-uninstall
```

On Windows: **Settings > Apps > Installed apps > Direct Order 27 (alpha) > Uninstall**, or **Uninstall Direct Order 27 (alpha)** in the Start menu, or type `do27-uninstall` in PowerShell.

This removes the game, the commands, the app-menu or Start menu entries, your settings, logs and caches. Your alpha username stays reserved until the alpha ends. On Linux the system packages stay: they're standard Arch, Ubuntu or Debian packages that other programs use too.

## Where things are

On Linux:

- The game: `~/.local/share/do27-alpha/`
- The `do27` and `do27-uninstall` commands: `~/.local/bin/`
- The app-menu entry: `~/.local/share/applications/do27-alpha.desktop`
- Your settings and keys: `~/.config/DO27/` (every binding is in `key.map`, a plain-text file you can edit; the same bindings are in the game under **Settings > Input**)
- Your alpha username: `~/.local/share/do27/profile/`
- Logs, crash and freeze reports: `~/.local/share/do27/logs/` (a session log per launch, and a folder after a crash or a freeze; the newest 10 sessions are kept)
- Graphics caches: `~/.cache/do27/`
- System packages, only if they're missing. Arch and CachyOS: `vulkan-icd-loader`, `vulkan-tools`, your graphics driver (`nvidia-utils`, `vulkan-radeon` or `vulkan-intel`), `curl`, `tar`, `zstd`. Ubuntu and Debian: `libvulkan1`, `mesa-vulkan-drivers`, `vulkan-tools`, `curl`, `tar`, `zstd` and a few standard libraries a desktop already has (sound, X11/Wayland, EGL)

On Windows:

- The game: `%LOCALAPPDATA%\DO27-alpha\` (the `do27` and `do27-uninstall` commands are in its `bin` folder, which the installer adds to your user PATH)
- The Start menu and desktop shortcuts, and an entry in **Settings > Apps > Installed apps**
- Your settings and keys: `%APPDATA%\DO27\`
- Your alpha username, logs, crash and freeze reports: `%LOCALAPPDATA%\DO27\`
- Graphics caches: `%LOCALAPPDATA%\DO27\cache\`
- Nothing else: no system files, no drivers, no administrator changes

## Your alpha username

On the first start you choose a username: 3 to 24 letters, digits, `-` or `_`. It is locked for the whole alpha and can't be changed, so pick the name you want to be known by. Names that pose as the dev team (admin, dev and the like) are refused.

## Playing together

There is no relay in the alpha: players connect straight to the host. In the game, the host opens **HOST** and **LISTEN**; the lobby shows `LAN IP:7790` for players on the same network. For friends over the internet, the host forwards **UDP 7790** on their router and gives them their public IP with `:7790`. A joiner picks **JOIN HOST BY ADDRESS**, types `IP:7790`, **NEXT**, then **JOIN MATCH**. Everyone in a match must run the same version.

The host's PC must let the game receive UDP port 7790; joiners need nothing. On Linux, allow it in your firewall (`sudo ufw allow 7790/udp`, or `sudo firewall-cmd --add-port=7790/udp --permanent && sudo firewall-cmd --reload`). On Windows, allow the game on **Private networks** when Windows Defender Firewall asks; if you missed that prompt, add an inbound rule for **UDP port 7790**. If the game says the router could not be mapped, also forward **UDP 7790** to your PC on your router.

## Controls

The default bindings come in a Colemak version and a QWERTY version with the keys in the same places; pick yours on the first start. Every key lives in one file you can edit, `~/.config/DO27/key.map` on Linux or `%APPDATA%\DO27\key.map` on Windows. The same bindings are in the game under **Settings > Input**. New to the game? Open **Combat Exercises** on the main menu: Exercise 0, Controls, shows every key, and Exercise 1, Boots and Hulls, walks you through moving on foot, boarding a hull, driving and hopping out.

## Reporting problems

Crash and session logs are sent to the dev team automatically, so a crash gets reported even if you do nothing. To flag something the moment it happens, press the bug-report key in game (**Shift+F9** unless you changed it): it sends a note with the last frame and the log. To tell us more, open an issue here: [Issues > New issue](../../issues/new/choose), one problem per issue, with the steps to reproduce, your build (the release name or the in-game version) and your system. Include your alpha username and the time it happened. If we ask for your logs, they are in `~/.local/share/do27/logs/` on Linux and under `%LOCALAPPDATA%\DO27\` on Windows.

Questions: [contact@regiaengine.com](mailto:contact@regiaengine.com).

## What the alpha logs

By playing the alpha you agree that these are sent to the dev team with every session and crash, on Linux and on Windows. It can't be turned off.

- your alpha username
- your IP address
- your system: Linux distribution and kernel, or Windows version and build; processor, graphics card and driver, memory
- the game's and the engine's session logs, crash and freeze reports (on Windows these include a small memory dump of the game's threads when it freezes) and performance numbers

Privacy: [regiaengine.com/privacy](https://regiaengine.com/privacy/).

## Known issues

Everything that changed in the current build, and what is known to be broken, is in the notes of the latest release: **Releases > Latest**.

## License and checking your download

This is a test build under the alpha license in [`LICENSE-ALPHA.txt`](LICENSE-ALPHA.txt). It is a personal, revocable license to test; please don't share the build or anything from it. The installer also copies the license into your install folder.

Each release carries `SHA256SUMS-<version>.txt`, the SHA-256 of every file in it, and an OpenTimestamps proof of that list (`.ots`) that dates the release. The installer already checks every part it downloads; you don't need to do anything.

---

© 2026 Sphenisca Regia LLC. A Sphenisca Regia game, built on Regia Engine.
