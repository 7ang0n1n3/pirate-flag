# Test evidence

Recorded on 2026-09-13 (Asia/Tokyo) from the initial, uncommitted scaffold.

| Layer | Target | Result |
| --- | --- | --- |
| Generated test runner | `./tests/run` | Pass |
| Toolkit validator | `validate_plugin.py --json --security .` | Pass; no warnings or advisory findings |
| Installed validator | `omarchy plugin validate .` | Pass on Omarchy 4.0.3-1 |
| Preview render | ImageMagick conversion of `preview.svg` | Pass at 1280 x 720 |
| Hosted QML runtime | Quickshell 0.3.1 | Not run; no isolated second shell was launched |
| Live lifecycle | add, summon, Escape/click, reload, multi-monitor, remove | Not run; would alter the user's active shell configuration |

Fixture: `demo/fixtures/example.json` with motion disabled and speed `1.0`.

Static validation is not a security certification. The remaining live-shell
checks should be performed after installing the local checkout on a disposable
or explicitly approved active-shell setup.
