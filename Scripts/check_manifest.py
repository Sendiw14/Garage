"""Every bundled or authored asset needs a provenance entry, and every entry a file (plan 7.8)."""
import json
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
listed = {entry["file"] for entry in json.loads((root / "Assets/manifest.json").read_text())["assets"]}
found = set()
for pattern in ("Assets/**/*.usdz", "Assets/icons/*.png", "App/Assets.xcassets/**/*.png", "Packages/*/Sources/**/Resources/*"):
    found |= {str(p.relative_to(root)) for p in root.glob(pattern) if p.is_file()}
problems = [f"no manifest entry: {f}" for f in sorted(found - listed)]
problems += [f"manifest entry without a file: {f}" for f in sorted(listed) if not (root / f).exists()]
print("\n".join(problems) or f"manifest OK ({len(listed)} assets)")
sys.exit(1 if problems else 0)
