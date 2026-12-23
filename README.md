# X-Pad Mapper

<picture><source srcset="docs/img/back-p1-dark.webp" media="(prefers-color-scheme: dark)"><img src="docs/img/back-p1-light.webp" width="480" alt="The back of the controller in X-Pad Mapper, with paddle P1 selected"></picture>

Set the back paddles and Xbox button color of an Xbox Elite Series 2 from a Mac. Settings are stored on the controller.

X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft. Xbox and Xbox Elite are trademarks of the Microsoft group of companies, and are used here only to describe compatibility.

The app changes settings stored on your controller. Use it at your own risk.

The [website](https://tariqaziz98.github.io/x-pad-mapper/) has a small demo, and the [manual](https://tariqaziz98.github.io/x-pad-mapper/manual.html) covers installing and using the app.

## Build and run

You need a Mac with Apple silicon and macOS 26 or later, Xcode 26 or later with an Apple Development certificate, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

    ./build.sh

Move `build/X-Pad Mapper.app` to Applications before turning on the helper: macOS ties the approval to the app's location.

`./check.sh <folder>` drives a debug copy on the sample controller, checks it and saves pictures.

## Layout

| Folder | What it does |
|---|---|
| `Core` | Protocol, safety checks, backups, USB, simulated controller, tests |
| `App` | The SwiftUI screen |
| `Model` | Scripts that turn the controller FBX and its textures into the app's model |
| `docs` | The website and manual |
| `Helper` | Small root helper that borrows the controller from macOS. Used only if a normal open is refused |

## Safety

- `FramePolicy` lists the only messages that can reach the controller. Firmware, reset, rename and calibration are not on it. The helper enforces it too, and accepts connections only from this app, signed by the same team.
- The first settings read from a controller are kept in `~/Library/Application Support/Paddle Mapper/Backups` (the app's first name, kept so older backups stay in use) and never overwritten. Each save also stores a copy from just before it.
- Saving is refused if the firmware is outside 5.11 to 5.24, a page looks unfamiliar, or the profile changed since it was read.
- Each save is read back. If it doesn't match, the previous pages are written back.

## First test on the real controller

1. Close the app. Plug the controller in with a data cable.
2. Run `cd Core && swift run paddleprobe`. This only reads. If it says OPENED, no admin rights are needed.
3. If it says macOS is holding the controller, run `sudo .build/debug/paddleprobe`. It should list all three profiles, then report paddle and Profile button presses.
4. Open the app and connect. Check that the profiles match and a backup exists (File > Show backups in Finder).
5. Change one paddle, save, unplug, and try it on another device. Then use Restore backup.

To remove the helper: File > Remove helper.

## Credits

"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).

Changed for this app. The X-Pad logo is our own. We added it on top of Rusfort's model; it is not part of the original work. Keep this credit as long as the model is used. More in [THIRD_PARTY.md](THIRD_PARTY.md).
