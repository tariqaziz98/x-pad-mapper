"""Turns the downloaded controller FBX into the app's model: named parts that keep their texture coordinates.
The textures come from prepare_textures.py.
Blender -b --factory-startup -P prepare_model.py -- <input.fbx> <output.usdc>"""
import bpy, sys
from mathutils import Matrix, Vector

src, out = sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=src)

def center(o):
    pts = [o.matrix_world @ v.co for v in o.data.vertices]
    return sum(pts, Vector()) / len(pts)

def box(o):
    pts = [o.matrix_world @ v.co for v in o.data.vertices]
    return Vector(map(min, zip(*pts))), Vector(map(max, zip(*pts)))

def split(name):
    bpy.ops.object.select_all(action='DESELECT')
    o = bpy.data.objects[name]
    o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.separate(type='LOOSE'); bpy.ops.object.mode_set(mode='OBJECT')
    return list(bpy.context.selected_objects)

groups = {}
def put(name, *objs): groups.setdefault(name, []).extend(objs)
obj = bpy.data.objects

for part in split('Plane.001'):
    lo, hi = box(part); c = (lo + hi) / 2
    # Front view: x > 0 is the right hand. Upper paddles stay above z = -0.030.
    put({(True, True): 'P1', (True, False): 'P2', (False, True): 'P3', (False, False): 'P4'}[(c.x > 0, lo.z > -0.030)], part)
for part in split('Circle.003'):
    x = center(part).x
    put('profileButton' if abs(x) < 0.004 else 'viewButton' if x < 0 else 'menuButton', part)

put('shell', obj['Circle.011']); put('rings', obj['Circle.010'])
for part in split('Cube.003'):
    lo, hi = box(part); c = (lo + hi) / 2
    side = 'L' if c.x < 0 else 'R'
    if abs(c.x) < 0.02: put('top', part)                      # middle bar, pairing button, USB port
    else: put(side + ('T' if hi.y > 0.03 else 'B'), part)     # triggers reach further back
for part in split('Circle.009'):
    c = center(part)
    put('face' + ('A' if c.z < 0.004 else 'Y' if c.z > 0.019 else 'X' if c.x < 0.037 else 'B'), part)
put('stickL', obj['Cube.002']); put('stickR', obj['Cube.005'])
put('dpad', obj['Cylinder']); put('guide', obj['Circle.004'])
put('locks', obj['Circle.008']); put('ports', obj['Circle.006'], obj['Circle.007'])
for name, letter in (('Text', 'X'), ('Text.001', 'Y'), ('Text.002', 'B'), ('Text.003', 'A')): put('letter' + letter, obj[name])
bpy.data.objects.remove(obj['Circle.002'])   # glass caps

lo, hi = box(obj['Circle.011']); mid = (lo + hi) / 2
# Center the shell on the origin; 1 unit = 1 cm.
fit = Matrix.Scale(100, 4) @ Matrix.Translation(-mid)
for name, objs in groups.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.parent = None if o.parent is None else o.parent
        mw = o.matrix_world.copy(); o.parent = None; o.matrix_world = fit @ mw
        o.select_set(True)
        while len(o.data.uv_layers) > 1: o.data.uv_layers.remove(o.data.uv_layers[-1])
        o.data.uv_layers[0].name = 'st'           # same name everywhere, so joining keeps them
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.name = o.data.name = name
    o.data.materials.clear()
    lo, hi = box(o); print('PART', name, len(objs), [round(v, 2) for v in (*lo, *hi)])
for o in list(bpy.data.objects):
    if o.name not in groups: bpy.data.objects.remove(o)
bpy.ops.wm.usd_export(filepath=out, export_materials=False, export_animation=False, convert_orientation=True,
                      export_global_forward_selection='NEGATIVE_Z', export_global_up_selection='Y')

# The model's license (CC BY 4.0) requires this credit, so it travels inside the file.
from pxr import Sdf
CREDIT = '"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).'
layer = Sdf.Layer.FindOrOpen(out)
layer.documentation = CREDIT
layer.customLayerData = {**layer.customLayerData, 'credit': CREDIT, 'author': 'Rusfort', 'source': 'https://skfb.ly/6UKzY', 'license': 'CC BY 4.0'}
layer.Save()
