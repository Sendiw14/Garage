"""Builds the original, unbranded sedan blockout and exports it (M00 Blender/USD spike).

Run: Blender --background --factory-startup --python Scripts/blender_archetype.py -- <output dir>
Writes sedan_blockout.blend, sedan_blockout.usdz and sedan_blockout.png.
Units are metres; X is length, Y is width, Z is up. The export converts to Y-up for RealityKit.
"""
import math
import sys
from pathlib import Path

import bpy

OUT = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
OUT.mkdir(parents=True, exist_ok=True)

WHEEL_RADIUS = 0.34
AXLES = (1.42, -1.38)
ARCH_RADIUS = 0.41

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def material(name, rgb, roughness, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    return mat


paint = material("Paint", (0.55, 0.57, 0.60), 0.28, 0.6)
glass = material("GlassMaterial", (0.03, 0.04, 0.05), 0.08, 0.2)
rubber = material("Rubber", (0.02, 0.02, 0.022), 0.7)
trim = material("TrimMaterial", (0.08, 0.085, 0.09), 0.5, 0.3)


def link(name, verts, faces, mat, bevel=0.0):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    if bevel:
        modifier = obj.modifiers.new("Bevel", "BEVEL")
        modifier.width = bevel
        modifier.segments = 3
        modifier.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    obj.select_set(False)
    return obj


def prism(name, profile, half_width, mat, bevel=0.0, top_taper=0.0):
    """Extrudes a side profile [(x, z)] across the width; higher points can be pulled inwards."""
    low = min(z for _, z in profile)
    high = max(z for _, z in profile)
    count = len(profile)
    verts = []
    for side in (-1, 1):
        for x, z in profile:
            width = half_width - top_taper * (z - low) / (high - low)
            verts.append((x, side * width, z))
    faces = [tuple(range(count)), tuple(range(2 * count - 1, count - 1, -1))]
    for i in range(count):
        j = (i + 1) % count
        faces.append((i, i + count, j + count, j))
    return link(name, verts, faces, mat, bevel)


def arch(axle, steps=10):
    """Points over a wheel, from its front edge to its rear edge."""
    return [
        (axle + ARCH_RADIUS * math.cos(a), WHEEL_RADIUS + ARCH_RADIUS * math.sin(a))
        for a in (math.pi * i / steps for i in range(steps + 1))
    ]


body = (
    [(-2.30, 0.40), (-2.31, 0.78), (-2.18, 0.98), (-1.55, 1.03), (0.95, 0.99), (1.80, 0.86), (2.27, 0.70), (2.31, 0.38), (2.18, 0.28)]
    + arch(AXLES[0])
    + arch(AXLES[1])
    + [(-2.18, 0.30)]
)
prism("Body_Paint", body, 0.91, paint, bevel=0.05, top_taper=0.05)
roof = [(-1.18, 1.36), (-0.75, 1.46), (-0.10, 1.47), (0.30, 1.40), (0.16, 1.36), (-0.12, 1.41), (-0.72, 1.40), (-1.10, 1.31)]
roof_obj = prism("Roof_Paint", roof, 0.70, paint, bevel=0.02)

# The roof is body colour, so it belongs to Body_Paint.
roof_obj.select_set(True)
bpy.data.objects["Body_Paint"].select_set(True)
bpy.context.view_layer.objects.active = bpy.data.objects["Body_Paint"]
bpy.ops.object.join()
bpy.ops.object.select_all(action="DESELECT")

greenhouse = [(-1.62, 1.01), (-1.12, 1.34), (-0.73, 1.42), (-0.11, 1.43), (0.24, 1.37), (1.00, 0.97)]
prism("Glass", greenhouse, 0.80, glass, bevel=0.02, top_taper=0.12)


def wheel(name, x, y):
    segments = 48
    half = 0.115
    rings = [(WHEEL_RADIUS, -half), (WHEEL_RADIUS, half), (WHEEL_RADIUS * 0.62, half), (WHEEL_RADIUS * 0.62, -half)]
    verts = [
        (x + r * math.cos(2 * math.pi * i / segments), y + dy, WHEEL_RADIUS + r * math.sin(2 * math.pi * i / segments))
        for r, dy in rings
        for i in range(segments)
    ]
    faces = []
    for ring in range(4):
        nxt = (ring + 1) % 4
        for i in range(segments):
            j = (i + 1) % segments
            faces.append((ring * segments + i, ring * segments + j, nxt * segments + j, nxt * segments + i))
    # Closed hub so the wheel is not see-through.
    for dy in (-half * 0.55, half * 0.55):
        start = len(verts)
        verts += [
            (x + WHEEL_RADIUS * 0.62 * math.cos(2 * math.pi * i / segments), y + dy,
             WHEEL_RADIUS + WHEEL_RADIUS * 0.62 * math.sin(2 * math.pi * i / segments))
            for i in range(segments)
        ]
        faces.append(tuple(range(start, start + segments)))
    return link(name, verts, faces, rubber)


for label, x in (("F", AXLES[0]), ("R", AXLES[1])):
    for side, y in (("L", 0.80), ("R", -0.80)):
        wheel(f"Wheel_{label}{side}", x, y)

sill = [(-0.95, 0.24), (0.98, 0.24), (0.98, 0.36), (-0.95, 0.36)]
prism("Trim", sill, 0.915, trim, bevel=0.02)

bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "sedan_blockout.blend"))
bpy.ops.wm.usd_export(
    filepath=str(OUT / "sedan_blockout.usdz"),
    convert_orientation=True,
    export_global_forward_selection="NEGATIVE_Z",
    export_global_up_selection="Y",
    triangulate_meshes=True,
    root_prim_path="/Sedan",
    export_lights=False,
    export_cameras=False,
    convert_world_material=False,
)

# Review render (not part of the exported asset).
camera = bpy.data.cameras.new("Camera")
camera.lens = 70
eye = bpy.data.objects.new("Camera", camera)
scene.collection.objects.link(eye)
eye.location = (6.8, -8.2, 2.9)
target = bpy.data.objects.new("Target", None)
scene.collection.objects.link(target)
target.location = (0, 0, 0.65)
track = eye.constraints.new("TRACK_TO")
track.target = target
scene.camera = eye
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.data.energy = 3.5
sun.rotation_euler = (math.radians(35), math.radians(15), 0)
scene.collection.objects.link(sun)
world = bpy.data.worlds.new("World")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.8, 0.8, 0.82, 1)
scene.world = world
floor = [(-30, -30, 0), (30, -30, 0), (30, 30, 0), (-30, 30, 0)]
link("Floor", floor, [(0, 1, 2, 3)], material("Floor_Mat", (0.6, 0.6, 0.58), 0.9))
scene.render.engine = "CYCLES"
scene.cycles.samples = 32
scene.render.resolution_x = 1600
scene.render.resolution_y = 1000
scene.render.filepath = str(OUT / "sedan_blockout.png")
bpy.ops.render.render(write_still=True)
