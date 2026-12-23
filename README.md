# X-Pad Mapper: Xbox Elite controller mapping for macOS

<picture><source srcset="docs/img/back-p1-dark.webp" media="(prefers-color-scheme: dark)"><img src="docs/img/back-p1-light.webp" width="480" alt="The back of the controller in X-Pad Mapper, with paddle P1 selected"></picture>

X-Pad Mapper is a free Mac app for button mapping on the Xbox Elite Series 2 controller. The controller has four paddles on its back. You choose what each paddle does. You can also change the color of the light. The controller keeps your settings.

X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft. Xbox and Xbox Elite are trademarks of the Microsoft group of companies, and are used here only to describe compatibility.

The app changes settings stored on your controller. Use it at your own risk.

- [Download for Mac](https://github.com/tariqaziz98/x-pad-mapper/releases/latest): the newest version. macOS blocks it the first time. [The manual shows how to allow it](https://tariqaziz98.github.io/x-pad-mapper/manual.html#install).
- [Website](https://tariqaziz98.github.io/x-pad-mapper/): see the app and try a demo.
- [Manual](https://tariqaziz98.github.io/x-pad-mapper/manual.html): install and use the app.

## Questions

**Can I change the buttons of an Xbox controller on a Mac?**
This app changes the four back paddles on an Xbox Elite Series 2. It does not change the other buttons. For those, connect the controller and look for Game Controllers in System Settings on your Mac.

**Does it work with other Xbox controllers?**
No. It works only with the Xbox Elite Series 2.

**Do I need the Xbox Accessories app?**
No. Microsoft makes that app for Windows and Xbox. X-Pad Mapper works without it.

**Does the Mac need to stay connected?**
No. The controller keeps your settings. After you save, you can quit the app and remove the cable.

**Is it free?**
Yes. You can also read all of the code on GitHub.

## Build the app

You need:

- A Mac with an Apple chip (M1 or later) and macOS 26 or later.
- Xcode 26 or later, with an Apple Development certificate.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen).

Run this command:

    ./build.sh

Then move `build/X-Pad Mapper.app` to your Applications folder. Do this before you turn on the helper. macOS allows the helper only in the place where you turned it on.

To make the download, run `./release.sh`. It makes a `.dmg` file, signed with a certificate made only for this project.

To test the app without a controller, run `./check.sh <folder>`. It opens a test copy, checks it, and saves pictures in the folder.

## What is in each folder

| Folder | What it has |
|---|---|
| `App` | The windows and the 3D controller |
| `Core` | The code that talks to the controller, the safety checks, the backups and the tests |
| `Helper` | A small program with admin rights. The app uses it only when macOS does not let the app open the controller |
| `Model` | Scripts that make the 3D model, the textures and the icon |
| `docs` | The website and the manual |

## How the app protects your controller

- **It sends only messages from a fixed list.** The list is in `FramePolicy`. It has no messages that change the firmware, reset the controller, rename it or calibrate it. The app and the helper both check the list.
- **The helper works only with this app.** The same developer must sign both.
- **It keeps a backup.** The app keeps the first settings it reads and never changes that copy. It makes another copy before each save. The files are in `~/Library/Application Support/Paddle Mapper/Backups`. Paddle Mapper is the app's old name.
- **It does not save when it is not sure.** It stops if the firmware is not 5.11 to 5.24, if the data looks wrong, or if the profile changed after the app read it.
- **It checks each save.** The app reads the settings again. If they are wrong, it tries to write the old settings back.

## Test with a real controller

1. Close the app. Connect the controller with a USB cable that can send data.
2. Run `cd Core && swift run paddleprobe`. This command only reads. If it prints OPENED, you do not need admin rights.
3. If it says macOS is holding the controller, run `sudo .build/debug/paddleprobe`. It shows the three profiles. Then it shows each paddle and Profile button you press.
4. Open the app and connect. Check that the profiles are the same. Click File > Show backups in Finder. Check that there is a backup.
5. Change one paddle and save. Remove the cable. Try the paddle on another device.
6. Connect the controller again. Use Restore backup to go back to your first settings.

To remove the helper, click File > Remove helper.

## Credits

"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).

Changed for this app. The X-Pad logo is our own. We added it on top of Rusfort's model; it is not part of the original work. Keep this credit as long as the model is used. More in [THIRD_PARTY.md](THIRD_PARTY.md).
