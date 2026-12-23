"""Draws the app icon: four paddles that form an X, one of them lit. Usage: python3 make_icon.py <AppIcon.icon>"""
import json, os, sys
from xpad_mark import blade
out = sys.argv[1]; os.makedirs(f'{out}/Assets', exist_ok=True)

def outline(q): return 'M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in blade(q)) + ' Z'

def svg(name, quadrants, top, bottom):
    paths = ''.join(f'<path d="{outline(q)}" fill="url(#g)"/>' for q in quadrants)
    open(f'{out}/Assets/{name}.svg', 'w').write(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><defs><linearGradient id="g" gradientUnits="userSpaceOnUse" x1="0" y1="200" x2="0" y2="824">'
        f'<stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient></defs>{paths}</svg>')

svg('paddles', (135, 225, 315), '#F4F6F9', '#A9B0BB')
svg('lit', (45,), '#5AA2FF', '#1F6BFF')
def group(name, shadow): return {"layers": [{"image-name": f"{name}.svg", "name": name, "glass": True}], "shadow": {"kind": shadow, "opacity": 0.6}, "specular": True, "translucency": {"enabled": False, "value": 0.5}}
json.dump({
    "fill": {"linear-gradient": ["extended-srgb:0.23,0.24,0.27,1.0", "extended-srgb:0.07,0.075,0.09,1.0"]},
    "groups": [group('lit', 'layer-color'), group('paddles', 'neutral')],
    "supported-platforms": {"squares": ["macOS"]}}, open(f'{out}/icon.json', 'w'), indent=2)
