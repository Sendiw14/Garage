"""Fails when a module imports something above its layer (plan 11.2)."""
import re
import sys
from pathlib import Path

GARAGE = {"GarageDomain", "GarageData", "GarageDesign", "GarageMotion", "GarageGraphics", "GarageFeatures"}
ALLOWED = {
    "GarageDomain": set(),
    "GarageData": {"GarageDomain"},
    "GarageDesign": set(),
    "GarageMotion": {"GarageDesign"},
    "GarageGraphics": {"GarageDomain", "GarageDesign", "GarageMotion"},
    "GarageFeatures": {"GarageDomain", "GarageDesign", "GarageMotion", "GarageGraphics", "GarageData"},
}
# The domain core stays free of UI and storage frameworks (see docs/DECISIONS.md D-03).
DOMAIN_FRAMEWORKS = {"Foundation", "CryptoKit"}

root = Path(__file__).resolve().parent.parent
problems = []
for module, allowed in ALLOWED.items():
    for file in sorted((root / "Packages" / module / "Sources").rglob("*.swift")):
        for name in re.findall(r"^\s*(?:@\w+\s+)*import\s+(\w+)", file.read_text(), re.M):
            upward = name in GARAGE and name not in allowed and name != module
            impure = module == "GarageDomain" and name not in DOMAIN_FRAMEWORKS
            if upward or impure:
                problems.append(f"{file.relative_to(root)}: {module} may not import {name}")
print("\n".join(problems) or "imports OK")
sys.exit(1 if problems else 0)
