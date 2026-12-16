# 8-Bit Pirate Flag

A fullscreen pixel-art pirate flag with a waving torn fly edge and a looping
rendition of `Hoist The Colours.mid`.

![Animated 8-bit pirate flag waving](docs/demo.gif)

Kinds: overlay

The flag is an original 8-bit Canvas composition: a standing skeletal pirate
with raised arms, flintlock and cutlass, red heart and blood marks, animated
cloth folds, and a jagged torn fly edge. It floats over the desktop on a
transparent fullscreen surface and does not bundle external artwork.

## Use

Summon the overlay through Omarchy's plugin launcher or from a binding that
targets `io.github.7ang0n1n3.pirate-flag`. Click anywhere or press Escape to
lower the flag. The music starts when the overlay opens, loops for as long as
the flag remains visible, and stops when the overlay closes.

The optional summon payload accepts two bounded presentation controls:

```json
{"motion": true, "speed": 1.0}
```

Set `motion` to `false` for a still frame. `speed` is clamped between `0.2` and
`2.5`; malformed and oversized payloads fall back safely.

## Requirements

- Omarchy 4 with Quattro shell-plugin support.
- `ffplay` from Arch's `ffmpeg` package, built with `libmodplug` support. This
  is included by the standard Omarchy FFmpeg installation.
- No authentication, network access, or privileged runtime setup is required.

## Installation

```bash
omarchy plugin add https://github.com/7ang0n1n3/pirate-flag.git --enable
```

For a local checkout:

```bash
omarchy plugin add "$(pwd)" --enable
```

## Validation and tests

```bash
./tests/run
omarchy plugin validate .
```

## Update

```bash
omarchy plugin update io.github.7ang0n1n3.pirate-flag
```

## Removal

```bash
omarchy plugin remove io.github.7ang0n1n3.pirate-flag
```

The plugin stores no data. Its FFplay child process is stopped whenever the
overlay closes and is also torn down with the plugin instance.

## Visual evidence

![Pirate flag still frame](docs/screenshot.png)

`docs/screenshot.png` (1280 x 720) and `docs/demo.gif` (640 x 360, 20 fps,
seamless ~4 s loop) are rendered from the `Canvas` block in `Overlay.qml`
itself. The block is copied into an offscreen Qt Quick harness, stepped
through the overlay's animation phase, and scaled with nearest-neighbour
filtering. The dark backdrop stands in for the desktop that shows through the
transparent overlay. These are not live-shell screenshots, and there is no
audio. Regenerate them after any change to the flag art:

```bash
python3 scripts/render_media.py   # needs qml6 (qt6-declarative) and ffmpeg
```

`preview.svg` and its rendered `preview.png` are the older handcrafted
representative frame used for plugin listings.

## Security

Omarchy plugins run as unsandboxed code inside `omarchy-shell`. Review this
repository and its dependencies before enabling it.

## License

MIT © 2026 7ANG0N1N3
