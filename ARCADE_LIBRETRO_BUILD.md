# Building Arcadeer

This source tree builds Arcadeer, the **ARCADE**-only libretro MAME core. The
whitelist is the exact-name intersection of the FBNeo Arcade only DAT and
MAME 0.289's machine list: 7,797 machines plus MAME's required `___empty`
driver-list entry.

Builds are local only: this repository intentionally has no GitHub Actions
workflows. Run the build script on a Mac with Xcode; do not add CI jobs.

## iOS build (one command)

Requirements: macOS with Xcode command-line tools (iPhoneOS SDK), `make`,
`python3`.

```bash
./scripts/build-ios-arcade.sh
```

The script:

1. verifies `src/mame/fbneo_arcade.flt` through MAME's own `makedep.py`
   (expects 7,797 whitelist machines);
2. removes `build/` for a clean build (use `--incremental` only after an iOS
   build; MAME's libretro object directory is shared across platforms);
3. runs:
   ```bash
   make -f Makefile.libretro platform=ios-arm64 \
     SUBTARGET=arcade SOURCEFILTER=src/mame/fbneo_arcade.flt
   ```
4. checks the output is arm64 / iOS minimum 12.0 and exports
   `retro_init`, `retro_load_game`, `retro_run`, `retro_cheat_set`,
   `retro_cheat_reset`;
5. writes `dist/ios/arcade_libretro_arcadeer.dylib` (stripped by default) and
   `dist/ios/build-info.txt`.

Other options: `--jobs N`, `--out-dir DIR`, `--no-strip`, `--help`.

## Platform consistency

All platform build scripts must source the same
`scripts/arcade-libretro-config.sh`:

- `SUBTARGET=arcade` (not only for naming: MAME's libretro build adds Cave
  cv1k blit helpers only for this subtarget);
- `SOURCEFILTER=src/mame/fbneo_arcade.flt`;
- the same MAME source revision and local patches (including the libretro
  cheat API and `mame_view` support);
- the same exported libretro symbols; `build-info.txt` records the filter
  checksum and output checksum for comparing artifacts.

An Android script (planned) should use `platform=android-arm64` and/or
`platform=android-arm` with this same config and filter, then run equivalent
ELF/export checks. Do not use a different SOURCEFILTER for Android.

## Scope and licensing

Arcadeer is based on MAME 0.289 / libretro MAME and is distributed under
GPL-2.0-or-later as a whole. See [LICENSE](LICENSE), [NOTICE.md](NOTICE.md),
upstream [COPYING](COPYING), and the third-party notices in `docs/legal/`.
Keep the original copyright and license notices when redistributing.

The "MAME" name is a registered trademark. Arcadeer is an independent fork and
is not affiliated with or endorsed by the MAME project; the MAME name is used
only to credit the upstream source.
