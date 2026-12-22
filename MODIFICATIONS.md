# Modifications relative to upstream

Base: libretro/MAME commit
`cc989eb6a2682f4f49ed968cfe24176714c933bf` (MAME 0.289 plus the libretro
port), imported as the initial commit of this repository.

The following fork-specific changes are present as of 2026-12-22:

## ARCADE scope

- `src/mame/fbneo_arcade.flt` — new MAME `SOURCEFILTER` whitelist containing
  the 7,797 machine names that exactly match the FBNeo Arcade-only DAT; MAME
  adds `___empty` automatically (7,798 driver-list entries).
- `src/mame/neogeo_fbneo.flt` — the earlier NeoGeo-only experimental filter,
  retained for reference.

## libretro cheat API

- `src/frontend/mame/cheat.cpp`
- `src/frontend/mame/cheat.h`
- `src/frontend/mame/mame.h`

Added runtime cheat API support used by the libretro wrapper: set/reset cheat
entries by address and update the running MAME cheat state.

## Display view option

- `src/osd/libretro/libretro-internal/libretro.cpp`
- `src/osd/libretro/libretro-internal/libretro_shared.h`
- `src/osd/libretro/libretro-internal/retro_init.cpp`

Added the internal `mame_view` core option and passing of the selected
view (`standard`, `cropped`, `stretched`, or `auto`) to MAME's screen view
machinery.

## Product identity

- `src/osd/libretro/libretro-internal/libretro.cpp` — the libretro
  `library_name` is `Arcadeer`, and the startup log line uses the Arcadeer
  name. Internal compatibility identifiers such as the `mame_view` option,
  other `mame_*` option keys, and the loader filename
  `arcade_libretro_mame` are intentionally unchanged for the application.

## Build tooling and documentation

- `scripts/arcade-libretro-config.sh` — shared platform configuration
  (`SUBTARGET=arcade`, `SOURCEFILTER=src/mame/fbneo_arcade.flt`, expected
  driver-list count).
- `scripts/build-ios-arcade.sh` — one-command iOS arm64 build, with whitelist
  validation, clean build, export check and artifact metadata.
- `ARCADE_LIBRETRO_BUILD.md`, `README.md` — build and project documentation.
- `LICENSE`, `NOTICE.md`, `MODIFICATIONS.md`, `CONTRIBUTING.md`,
  `SECURITY.md` — licensing and project metadata.
- `.github/workflows/validate-arcadeer.yml` — small whitelist/license check.
  The inherited upstream libretro workflows were removed because they build
  MAME's own subtargets and do not validate this fork's ARCADE whitelist.

## Unchanged upstream material

`COPYING` and `docs/legal/` are kept from upstream. No MAME source files were
removed or excluded from the source tree; the ARCADE scope is implemented by
`SOURCEFILTER` only, so MAME's dependency generation includes the required
CPU, sound, video and device modules.
