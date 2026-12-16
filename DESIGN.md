# Plugin design

- ID: `io.github.7ang0n1n3.pirate-flag`
- User problem: summon an atmospheric, fullscreen 8-bit pirate flag without
  launching a separate application.
- Kinds and entry points: one `overlay` entry point in `Overlay.qml`.
- Per-instance state: one presentation window per monitor; keyboard focus and
  pointer dismissal belong to each window.
- Process-wide state: open/closed state, animation phase, motion toggle,
  bounded animation speed, and one soundtrack process live in the hosted root
  item. One process avoids duplicate audio on multi-monitor setups.
- Durable state and owner: none.
- External commands/packages: `ffplay` from the standard `ffmpeg` package
  renders the bundled MIDI through its `libmodplug` demuxer and applies a
  6-bit crusher audio filter.
- Credential source: none.
- Network endpoints: none.
- IPC target and methods: none; the standard plugin summon/hide lifecycle is
  sufficient.
- Failure states: malformed or oversized summon payloads are ignored and safe
  defaults are used. Missing or incompatible FFplay exits without rapid
  retries; a later summon attempts playback again. The visual remains usable
  without audio.
- Enable/update/remove behavior: enabling registers the overlay; removal leaves
  no files or processes outside Omarchy's normal plugin configuration.
- Static/unit/live tests: portable manifest and fixture checks, authoritative
  `omarchy plugin validate`, then summon/hide/Escape and multi-monitor smoke
  checks in a live shell.
- Demo fixture and screenshot state: deterministic motion settings are in
  `demo/fixtures/example.json`; `preview.svg` is a handcrafted representative
  frame rather than claimed live-shell evidence.
- Deferred scope: durable settings, bar launcher, volume controls, dependency
  installation, and external artwork.

The flag art is drawn locally in a deliberately low-resolution Canvas. It is
an original composition informed by the supplied pirate-flag reference; the
watermarked source image is not bundled or traced.
