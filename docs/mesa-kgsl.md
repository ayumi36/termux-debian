# Mesa / KGSL / Freedreno

Known working path:
```text
Android KGSL device
  -> Debian 13 PRoot
  -> Mesa Freedreno
  -> FD512
  -> Termux:X11
```

The custom branch carries a legacy ION dma-buf fallback for older Android /
kernel combinations. The successful CI branch and exact artifact are locked in
`SOURCES.lock` and `ARTIFACTS.lock`.

Common tested environment variables:
```bash
MESA_LOADER_DRIVER_OVERRIDE=kgsl
GALLIUM_DRIVER=freedreno
FD_FORCE_KGSL=1
```

These are device-specific. Do not globally force them for every program.
