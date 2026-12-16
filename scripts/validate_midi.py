#!/usr/bin/env python3
import struct
import sys
from pathlib import Path


path = Path(sys.argv[1])
data = path.read_bytes()

if len(data) < 14 or data[:4] != b"MThd":
    raise SystemExit(f"Not a Standard MIDI file: {path}")

header_size = struct.unpack(">I", data[4:8])[0]
if header_size != 6 or len(data) < 8 + header_size:
    raise SystemExit(f"Invalid MIDI header: {path}")

midi_format, track_count, division = struct.unpack(">HHH", data[8:14])
if midi_format not in (0, 1, 2) or track_count < 1 or division == 0:
    raise SystemExit(f"Invalid MIDI metadata: {path}")

offset = 8 + header_size
tracks = 0
while offset + 8 <= len(data):
    chunk_type = data[offset:offset + 4]
    chunk_size = struct.unpack(">I", data[offset + 4:offset + 8])[0]
    offset += 8
    if offset + chunk_size > len(data):
        raise SystemExit(f"Truncated MIDI chunk: {path}")
    if chunk_type == b"MTrk":
        tracks += 1
    offset += chunk_size

if offset != len(data) or tracks != track_count:
    raise SystemExit(f"MIDI track count or trailing data is invalid: {path}")

print(f"VALID MIDI: format {midi_format}, {track_count} tracks, division {division}")
