"""Removes text and time chunks from PNG files (they can carry local paths).

Run: python3 Scripts/strip_png_metadata.py <file.png> ...
"""
import struct
import sys

DROP = {b"tEXt", b"zTXt", b"iTXt", b"tIME", b"eXIf"}

for path in sys.argv[1:]:
    data = open(path, "rb").read()
    kept, offset = [data[:8]], 8
    while offset < len(data):
        length = struct.unpack(">I", data[offset : offset + 4])[0]
        end = offset + 12 + length
        if data[offset + 4 : offset + 8] not in DROP:
            kept.append(data[offset:end])
        offset = end
    open(path, "wb").write(b"".join(kept))
