#!/usr/bin/env python3
# /scripts/render_media.py
"""Render docs/screenshot.png and docs/demo.gif from Overlay.qml's own Canvas.

The flag's Canvas block is lifted verbatim from Overlay.qml into a tiny
offscreen Qt Quick harness, stepped through the same animation phase the
overlay uses, and the captured frames are scaled with nearest-neighbour
filtering by ffmpeg. No live shell, layer-shell surface, or audio is involved.

Requires: qml6 (qt6-declarative) and ffmpeg.
"""

from __future__ import annotations

import argparse
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OVERLAY = ROOT / "Overlay.qml"

CANVAS_W, CANVAS_H = 320, 180
TICK_MS = 50            # Overlay.qml animation timer interval
PHASE_STEP = 0.16       # phase increment per tick at speed 1.0
BACKDROP = "#1a1b26"    # neutral dark desktop stand-in behind the transparent overlay
STILL_PHASE = 1.2       # phase used for the screenshot

# Two full cycles of the dominant wave (sin(gx * k - phase)) keep the loop
# visually seamless; the slower secondary term (phase * 0.58) is close enough.
LOOP_CYCLES = 2


def extract_canvas(source: str) -> str:
    """Return the `Canvas { ... }` block from Overlay.qml, braces balanced."""
    match = re.search(r"^\s*Canvas\s*\{", source, re.MULTILINE)
    if not match:
        raise SystemExit("Canvas block not found in Overlay.qml")
    depth = 0
    for index in range(match.start(), len(source)):
        char = source[index]
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                block = source[match.start():index + 1]
                # Threaded rendering is unreliable offscreen; paint synchronously.
                return block.replace("Canvas.Threaded", "Canvas.Immediate")
    raise SystemExit("Unbalanced braces in Overlay.qml Canvas block")


def harness(canvas_block: str, phases: list[float], out_dir: Path) -> str:
    phase_list = ", ".join(f"{p:.6f}" for p in phases)
    return f"""import QtQuick
import QtQuick.Window

Window {{
  width: {CANVAS_W}
  height: {CANVAS_H}
  visible: true
  color: "{BACKDROP}"

  Item {{
    id: root
    anchors.fill: parent
    property bool opened: true
    property bool motionEnabled: true
    property real speed: 1.0
    property real phase: 0
    property var phases: [{phase_list}]
    property int frame: -1

    function next() {{
      frame += 1
      if (frame >= phases.length) {{
        Qt.quit()
        return
      }}
      phase = phases[frame]
      flag.requestPaint()
    }}

    Rectangle {{
      id: surface
      anchors.fill: parent
      color: "{BACKDROP}"

{canvas_block}
    }}

    Connections {{
      target: flag
      function onPainted() {{
        if (root.frame < 0) return
        var name = "{out_dir}/frame_" + ("0000" + root.frame).slice(-4) + ".png"
        surface.grabToImage(function(result) {{
          if (!result.saveToFile(name)) {{
            console.error("failed to save " + name)
            Qt.exit(1)
            return
          }}
          Qt.callLater(root.next)
        }})
      }}
    }}

    Timer {{
      interval: 200
      running: true
      onTriggered: root.next()
    }}
  }}
}}
"""


def run(cmd: list[str], env: dict[str, str] | None = None) -> None:
    result = subprocess.run(cmd, env=env, capture_output=True, text=True)
    if result.returncode != 0:
        sys.stderr.write(result.stdout + result.stderr)
        raise SystemExit(f"command failed ({result.returncode}): {cmd[0]}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=Path, default=ROOT / "docs")
    parser.add_argument("--still-scale", type=int, default=4, help="screenshot upscale factor")
    parser.add_argument("--gif-scale", type=int, default=2, help="GIF upscale factor")
    parser.add_argument("--fps", type=int, default=1000 // TICK_MS)
    args = parser.parse_args()

    for tool in ("qml6", "ffmpeg"):
        if not shutil.which(tool):
            raise SystemExit(f"missing dependency: {tool}")

    frames = round(LOOP_CYCLES * 2 * math.pi / PHASE_STEP)
    step = LOOP_CYCLES * 2 * math.pi / frames   # exact loop, ~PHASE_STEP per frame
    phases = [STILL_PHASE] + [i * step for i in range(frames)]

    canvas_block = extract_canvas(OVERLAY.read_text(encoding="utf-8"))
    args.out.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="pirate-flag-render-") as tmp:
        tmp_path = Path(tmp)
        frame_dir = tmp_path / "frames"
        frame_dir.mkdir()
        qml_file = tmp_path / "harness.qml"
        qml_file.write_text(harness(canvas_block, phases, frame_dir), encoding="utf-8")

        env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software")
        run(["qml6", str(qml_file)], env=env)

        captured = sorted(frame_dir.glob("frame_*.png"))
        if len(captured) != len(phases):
            raise SystemExit(f"expected {len(phases)} frames, captured {len(captured)}")

        screenshot = args.out / "screenshot.png"
        gif = args.out / "demo.gif"

        run([
            "ffmpeg", "-y", "-loglevel", "error", "-i", str(captured[0]),
            "-vf", f"scale=iw*{args.still_scale}:ih*{args.still_scale}:flags=neighbor",
            str(screenshot),
        ])
        run([
            "ffmpeg", "-y", "-loglevel", "error",
            "-framerate", str(args.fps), "-start_number", "1",
            "-i", str(frame_dir / "frame_%04d.png"),
            "-vf",
            f"scale=iw*{args.gif_scale}:ih*{args.gif_scale}:flags=neighbor,"
            "split[a][b];[a]palettegen=max_colors=32:stats_mode=full[p];"
            "[b][p]paletteuse=dither=none",
            "-loop", "0", str(gif),
        ])

    for path in (screenshot, gif):
        print(f"{path.relative_to(ROOT)}  {path.stat().st_size // 1024} KiB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
