"""Fails when a vehicle USDZ breaks the launch budget (plan 7.3 and 7.5, iPhone 11 class).

Run: Blender --background --factory-startup --python-exit-code 1 --python Scripts/validate_usd.py -- <file.usdz>
Uses the pxr module bundled with Blender.
"""
import sys
from pathlib import Path

from pxr import Usd, UsdGeom, UsdShade

MAX_TRIANGLES = 40_000
MAX_MATERIALS = 4
MAX_TEXTURE = 1024
MAX_BYTES = 6 * 1024 * 1024
REQUIRED = ("Body_Paint", "Glass", "Trim")

path = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
stage = Usd.Stage.Open(str(path))
names, materials, textures, triangles = set(), set(), [], 0
for prim in stage.Traverse():
    names.add(prim.GetName())
    if prim.IsA(UsdGeom.Mesh):
        counts = UsdGeom.Mesh(prim).GetFaceVertexCountsAttr().Get() or []
        triangles += sum(count - 2 for count in counts)
    if prim.IsA(UsdShade.Material):
        materials.add(prim.GetName())
    if prim.IsA(UsdShade.Shader):
        file_input = UsdShade.Shader(prim).GetInput("file")
        if file_input and file_input.Get():
            textures.append(file_input.Get().resolvedPath)

sizes = []
if textures:
    import bpy

    sizes = [max(bpy.data.images.load(t).size) for t in textures]

checks = {
    f"file size {path.stat().st_size} B <= {MAX_BYTES}": path.stat().st_size <= MAX_BYTES,
    f"triangles {triangles} <= {MAX_TRIANGLES}": 0 < triangles <= MAX_TRIANGLES,
    f"materials {sorted(materials)} <= {MAX_MATERIALS}": len(materials) <= MAX_MATERIALS,
    f"textures {sizes} <= {MAX_TEXTURE} px": all(s <= MAX_TEXTURE for s in sizes),
    f"parts {REQUIRED} present": all(r in names for r in REQUIRED),
    f"wheels {sorted(n for n in names if n.startswith('Wheel_'))}": any(n.startswith("Wheel_") for n in names),
    f"upAxis {UsdGeom.GetStageUpAxis(stage)} == Y": UsdGeom.GetStageUpAxis(stage) == "Y",
    f"metersPerUnit {UsdGeom.GetStageMetersPerUnit(stage)} == 1": UsdGeom.GetStageMetersPerUnit(stage) == 1,
}
for label, ok in checks.items():
    print(("PASS " if ok else "FAIL ") + label)
sys.exit(0 if all(checks.values()) else 1)
