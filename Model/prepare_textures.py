"""Takes the controller's textures out of the downloaded zip and sizes them for the app. Needs Pillow.
python3 -I prepare_textures.py <xbox-elite-controller.zip> <output folder>
The zip holds five files with the same name, so they are told apart by their order."""
import io, os, sys, zipfile
from PIL import Image, ImageDraw, PngImagePlugin
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from xpad_mark import blade
Image.MAX_IMAGE_PIXELS = 4096 * 4096
src, out = sys.argv[1:]
# The model's license (CC BY 4.0) requires this credit, so it travels inside each file.
CREDIT = '"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).'
info = PngImagePlugin.PngInfo()
for key, value in (('Author', 'Rusfort'), ('Copyright', CREDIT), ('Source', 'https://skfb.ly/6UKzY')): info.add_text(key, value)
info.add_text('Comment', "Changed for X-Pad Mapper. The X-Pad logo is our own, added on top of Rusfort's model; it is not part of the original work.")

def rebrand(im):
    """Paints over the Xbox logo printed on the back and prints the X-Pad mark in its place."""
    plain, ink, box = (26, 26, 26), (113, 113, 113), (2130, 3825, 2640, 3985)
    assert im.size == (4096, 4096) and all(im.getpixel(p) == plain for p in ((box[0], box[1]), (box[2], box[3]))), 'not the texture this was written for'
    im.paste(plain, box)
    # The texture is stretched sideways on the model, so the mark is widened to look square there.
    height, stretch, center, k = 176, 1.135, (2384, 3903), 4
    w, h = round(height * stretch) + 4, height + 4
    mask = Image.new('L', (w * k, h * k)); draw = ImageDraw.Draw(mask); reach = 395   # half the mark's size on its canvas
    for q in (45, 135, 225, 315):
        draw.polygon([(w * k / 2 + (x - 512) / reach * height / 2 * stretch * k, h * k / 2 + (y - 512) / reach * height / 2 * k) for x, y in blade(q)], fill=255)
    mask = mask.resize((w, h), Image.LANCZOS)
    im.paste(ink, (center[0] - w // 2, center[1] - h // 2), mask)

z = zipfile.ZipFile(src)
files = [i for i in z.infolist() if i.filename.startswith('textures/') and i.filename.endswith('.png')]
assert len(files) == 5, 'not the zip this was written for'
# Order in the zip: normal, light, roughness, metal, color. The light one only marks the logo and dashes, which the app draws.
for index, name, size, mode in ((0, 'normal', 2048, 'RGB'), (2, 'roughness', 2048, 'L'), (3, 'metal', 2048, 'L'), (4, 'color', 4096, 'RGB')):
    im = Image.open(io.BytesIO(z.read(files[index]))).convert(mode)
    if im.width != size: im = im.resize((size, size), Image.LANCZOS)
    if name == 'color': rebrand(im)
    im.save(os.path.join(out, f'controller-{name}.png'), optimize=True, pnginfo=info)
