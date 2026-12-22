# Arcadeer

Arcadeer is an independent, ARCADE-only libretro build of MAME 0.289. It is
the arcade core used by the DuckyGaGa emulator and is intended for iOS and
Android.

> Arcadeer is not affiliated with or endorsed by the MAME project or its
> maintainers. MAME is a registered trademark of Gregory Ember; the name is
> used only to credit the upstream project.

## Scope

Arcadeer builds only the MAME machine set that exactly matches the FBNeo
Arcade-only DAT:

- FBNeo Arcade-only DAT: 8,925 names;
- exact matches in MAME 0.289's machine list: 7,797;
- FBNeo Arcade names without an exact MAME match: 1,128 (not included);
- libretro driver-list entries built: 7,798 (7,797 machines + `___empty`).

NES, GBA, Mega Drive and other non-arcade systems use their own emulator cores
and are not included in this core.

## Features

- MAME's libretro core API for the ARCADE driver set, built with
  `SUBTARGET=arcade`.
- The checked-in whitelist `src/mame/fbneo_arcade.flt` and its generator/coverage
  records.
- libretro cheat API support (`retro_cheat_set` / `retro_cheat_reset`).
- The internal `mame_view` core option for ARCADE display-size selection
  (`standard`, `cropped`, `stretched`, `auto`).

See [MODIFICATIONS.md](MODIFICATIONS.md) for the complete fork-specific change
list against upstream.

## Build

This repository has no GitHub Actions workflows. Arcadeer is built locally by
running the scripts below; there are no CI, release, or upload jobs.

### iOS arm64

Requirements: macOS, Xcode command-line tools with the iPhoneOS SDK, `make`,
and `python3`.

```bash
./scripts/build-ios-arcade.sh
```

The script validates the whitelist with MAME's `makedep.py`, performs a clean
build, checks the ARM64 / iOS 12.0 output and required libretro exports, and
writes:

- `dist/ios/arcade_libretro_arcadeer.dylib`
- `dist/ios/build-info.txt`
- `dist/ios/build-ios.log`

Options: `--jobs N`, `--out-dir DIR`, `--incremental`, `--no-strip`, `--help`.
Full details are in [ARCADE_LIBRETRO_BUILD.md](ARCADE_LIBRETRO_BUILD.md).

### Android

The Android build script is planned. It must source the same
`scripts/arcade-libretro-config.sh`, use the same `SUBTARGET=arcade` and
`SOURCEFILTER=src/mame/fbneo_arcade.flt`, and apply the same checks as iOS so
both platforms package the same driver set and features.

## Compatibility identifiers

The libretro loader filename `arcade_libretro_arcadeer` and the existing `mame_*`
libretro option keys are kept as technical compatibility identifiers for the
current application and for saved settings. They are not product branding.

## Licensing

Arcadeer as a whole is distributed under **GPL-2.0-or-later**.

- [LICENSE](LICENSE) — GPL version 2 text;
- [COPYING](COPYING) — upstream MAME's copyright, trademark and third-party
  notices (kept unchanged);
- [NOTICE.md](NOTICE.md) — Arcadeer's attribution and trademark notice;
- `docs/legal/` — the individual licenses (GPL-2.0, LGPL-2.1, BSD-2-Clause,
  BSD-3-Clause, MIT, BSL-1.0, CC0, Zlib) for components used by MAME.

Keep the original copyright headers in source files. Some files remain under
their original permissive licenses as stated in their headers and in
[COPYING](COPYING); do not remove those notices when redistributing.

## Upstream

- [libretro/MAME](https://github.com/libretro/MAME), upstream commit
  `cc989eb6a2682f4f49ed968cfe24176714c933bf` (MAME 0.289 plus libretro port);
- [MAME](https://www.mamedev.org/) and
  [MAME documentation](https://docs.mamedev.org/).
