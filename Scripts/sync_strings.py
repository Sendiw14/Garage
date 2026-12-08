"""Fills App/Localizable.xcstrings from the strings the compiler extracted, and checks it (plan 15.2).

Every package resolves strings from the main bundle, so one catalog in the app covers them all.

Run: python3 Scripts/sync_strings.py <derived data> [--check]
--check changes nothing and fails if the catalog is out of date or a key has no translator comment.
"""
import json
import pathlib
import shutil
import subprocess
import sys
import tempfile

CATALOG = pathlib.Path(__file__).resolve().parent.parent / "App" / "Localizable.xcstrings"
MODULES = ("Garage", "GarageDesign", "GarageGraphics", "GarageFeatures")


def string_data(derived):
    files = [
        f
        for f in pathlib.Path(derived).glob("Build/Intermediates.noindex/*.build/*/*.build/Objects-normal/*/*.stringsdata")
        if f.parents[2].name.removesuffix(".build").removesuffix("-t") in MODULES
    ]
    if not files:
        sys.exit(f"no extracted strings under {derived}; build first")
    return files


def sync(catalog, derived):
    data = [arg for f in string_data(derived) for arg in ("--stringsdata", str(f))]
    subprocess.run(["xcrun", "xcstringstool", "sync", str(catalog), *data], check=True)
    return json.loads(catalog.read_text())["strings"]


def main():
    derived = sys.argv[1]
    if "--check" not in sys.argv:
        sync(CATALOG, derived)
        return
    with tempfile.TemporaryDirectory() as folder:
        copy = pathlib.Path(shutil.copy(CATALOG, folder))
        wanted = sync(copy, derived)
    have = json.loads(CATALOG.read_text())["strings"]
    stale = [k for k, v in wanted.items() if v.get("extractionState") == "stale"]
    problems = [f"missing from catalog: {k!r}" for k in wanted.keys() - have.keys()]
    problems += [f"no longer used: {k!r}" for k in stale]
    problems += [f"no translator comment: {k!r}" for k, v in have.items() if not v.get("comment")]
    if problems:
        sys.exit("\n".join(sorted(problems)))
    print(f"{len(have)} strings, all current and commented")


main()
