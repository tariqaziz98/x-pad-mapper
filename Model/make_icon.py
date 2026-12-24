"""Draws the app icon and the website's copy: four paddles that form an X, three as thin lines and one filled.
Usage: python3 make_icon.py <AppIcon.icon> <icon.svg>"""
import json, os, sys
from xpad_mark import paddle
out, web = sys.argv[1:3]; os.makedirs(f'{out}/Assets', exist_ok=True)
def outlines(line): return ''.join(paddle(q) + paddle(q, line) for q in (135, 225, 315))
lines, filled = outlines(15), paddle(45)

for name, path in (('lines', lines), ('filled', filled)):
    open(f'{out}/Assets/{name}.svg', 'w').write(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><path d="{path}" fill="#111111" fill-rule="evenodd"/></svg>')
def solid(c): return {"solid": f"extended-srgb:{c},{c},{c},1.0"}
def both(light, dark, tinted): return [{"value": solid(light)}, {"appearance": "dark", "value": solid(dark)}, {"appearance": "tinted", "value": solid(tinted)}]
layer = lambda n: {"image-name": f"{n}.svg", "name": n, "glass": False, "fill-specializations": both(0.067, 0.949, 1.0)}
json.dump({
    "fill-specializations": both(1.0, 0.055, 0.0),
    "groups": [{"layers": [layer('filled'), layer('lines')], "shadow": {"kind": "none", "opacity": 0}, "specular": False, "translucency": {"enabled": False, "value": 0.5}}],
    "supported-platforms": {"squares": ["macOS"]}}, open(f'{out}/icon.json', 'w'), indent=2)
# In a browser tab the icon is tiny, so the mark is larger and its lines are thicker.
open(web, 'w').write(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><style>rect{fill:#fff;stroke:#111}path{fill:#111}@media(prefers-color-scheme:dark){rect{fill:#0e0e0f;stroke:#8a8a8c}path{fill:#f2f2f2}}</style>'
    f'<rect x="12" y="12" width="1000" height="1000" rx="224" stroke-width="24"/><path transform="translate(512 512) scale(1.22) translate(-512 -512)" fill-rule="evenodd" d="{outlines(26)}{filled}"/></svg>\n')
