# Dependencies

This directory deliberately separates **known requirements** from an **exact
device package lock**.

`termux-core.txt` and `debian-core.txt` are the commands/packages required by
the scripts and documented setup. They are not claimed to be a complete dump of
the current phone.

For an exact reproducible package state, run:

```bash
./tools/export-current-state.sh
```

from Termux while the Debian container is installed, then keep the generated
`package-state/` directory. This avoids guessing package versions.
