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

## Controller model

"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).

Changes made for this app: split into separate parts, textures resized, Xbox logos removed, a new middle button and lights.
The X-Pad logo is our own. We added it on top of Rusfort's model; it is not part of the original work.
The license requires this credit to stay with the model wherever it goes, so it is also in the app's About window and Info.plist,
in the metadata of `controller.usdc` and the `controller-*.png` textures, and in `Core/Sources/PaddleCore/Credits.swift`.
A test and `check_credit.sh` stop the build if it goes missing.

## Microsoft and Xbox

X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft. Xbox and Xbox Elite are trademarks of the Microsoft group of companies, and are used here only to describe compatibility.

No Microsoft logo is used. `Model/prepare_textures.py` paints over the one printed on the original model's back, and the middle button
is drawn in code (`App/GuideButton.swift`). Both now show the X-Pad mark (`Model/xpad_mark.py`). The model's shape still resembles the real controller.
