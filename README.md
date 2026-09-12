# 8-Bit Pirate Flag

A fullscreen pixel-art pirate flag with a waving torn fly edge.

Kinds: overlay

The flag is an original 8-bit Canvas composition: a standing skeletal pirate
with raised arms, flintlock and cutlass, red heart and blood marks, animated
cloth folds, and a jagged torn fly edge. It floats over the desktop on a
transparent fullscreen surface and does not bundle external artwork.

## Use

Summon the overlay through Omarchy's plugin launcher or from a binding that
targets `io.github.7ang0n1n3.pirate-flag`. Click anywhere or press Escape to
lower the flag.

The optional summon payload accepts two bounded presentation controls:

```json
{"motion": true, "speed": 1.0}
```

Set `motion` to `false` for a still frame. `speed` is clamped between `0.2` and
`2.5`; malformed and oversized payloads fall back safely.

## Requirements

- Omarchy 4 with Quattro shell-plugin support.
- No additional package, authentication, network access, or privileged setup is
  required.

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

The plugin stores no data and leaves no process or file behind after removal.

## Visual evidence

`preview.svg` and its rendered `preview.png` are a deterministic representative
frame, not a live-shell screenshot. A release should replace them with verified
live-shell evidence from the target Omarchy revision.

## Security

Omarchy plugins run as unsandboxed code inside `omarchy-shell`. Review this
repository and its dependencies before enabling it.

## License

MIT © 2026 7ANG0N1N3
