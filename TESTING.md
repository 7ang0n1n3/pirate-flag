# Test evidence

Recorded on 2026-09-13 (Asia/Tokyo) from the working tree.

| Layer | Target | Result |
| --- | --- | --- |
| Portable test runner | `./tests/run` | Pass |
| Bundled soundtrack | Standard MIDI header/chunk validator | Pass; format 1, 6 tracks, division 384 |
| Toolkit validator | `validate_plugin.py --json --security .` | Valid; no warnings/findings, with expected manual-review capabilities for documented package installation and QML process execution |
| Installed validator | `omarchy plugin validate .` | Pass on Omarchy 4.0.3-1 |
| Preview render | ImageMagick conversion of `preview.svg` | Pass at 1280 x 720 |
| QML parser | `qmllint Overlay.qml` | Not run; `qmllint` is unavailable on this machine |
| Hosted QML runtime | Quickshell 0.3.1 | Not run; no isolated second shell was launched |
| MIDI decoder | FFmpeg `libmodplug` to null output | Pass |
| Live FFplay audio | Overlay summon/close/loop | Not run; would interrupt the active desktop session |
| Live lifecycle | add, summon, Escape/click, reload, multi-monitor, remove | Not run; would alter the user's active shell configuration |

Fixture: `demo/fixtures/example.json` with motion disabled and speed `1.0`.

Static validation is not a security certification. The remaining live-shell
checks should be performed after installing the local checkout on a disposable
or explicitly approved active-shell setup.
