# Troubleshooting notes

## Firefox exits / channel error
Use `scripts/firefox-fd.sh` or the FIFO bridge configuration before adding GPU
experiments.

## XFCE has no audio
Confirm the Termux-side PulseAudio process is alive and Debian has:
`PULSE_SERVER=127.0.0.1`.

## X11 already running / black screen
Use `scripts/stop-debian.sh` to kill the existing `:1` Termux:X11 server and
clean its socket before relaunching.

## GPU falls back to llvmpipe
Check `glxinfo -B` and only then test the KGSL variables. The Mesa build is
device-specific.

## Exact dependency versions
Do not guess. Run `tools/export-current-state.sh` and archive its output.
