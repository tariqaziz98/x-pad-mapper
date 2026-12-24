# Third-party notices

The wire format, captured test bytes and sample profile data in `Core` come from
[xbelite2-configurator](https://github.com/jamesboehmer/xbelite2-configurator), used under this license:

```
MIT License

Copyright (c) 2026 James Boehmer

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

Facts about the active-profile report were cross-checked with the Linux `xpad` driver and the notes in lemonxah/xbelite2. No code was copied from either.
The format of the battery report was checked against the Linux driver xone and SDL. No code was copied from them either.

## Controller model

"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).

Changes made for this app: redrawn as a line drawing that turns, with new profile lights.
The app and the website do not contain the model or its textures. They contain the measurements of its surfaces and lines, in `Core/Sources/LineArt/OutlineData.swift` and `docs/controller.js`.
The license requires this credit to stay with the model wherever it goes, so it is also in the app's About window and Info.plist,
at the top of those files, on each page of the website, and in `Core/Sources/PaddleCore/Credits.swift`.
A test and `check_credit.sh` stop the build if it goes missing.

## Microsoft and Xbox

X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft. Xbox, Xbox Elite and the Xbox logo are trademarks of the Microsoft group of companies, and are used here only to describe compatibility.

The Xbox logo belongs to Microsoft. It is on the drawing of the controller and on the light color buttons, because it is on the real controller.
The app's own name and icon do not use it. They use the X-Pad mark (`Model/xpad_mark.py`).
