# Contributing to Arcadeer

Arcadeer is an independent, ARCADE-only libretro MAME fork. Contributions are
welcome via GitHub issues and pull requests.

- Keep changes small and focused; explain the problem and the test performed.
- Follow the [MAME coding guidelines](https://docs.mamedev.org/contributing/)
  where they apply.
- Preserve existing copyright and license headers. New source files should
  carry a clear license header; contributions are accepted under
  GPL-2.0-or-later unless explicitly stated otherwise.
- Do not add copyrighted ROMs, BIOS files, screenshots from licensed games, or
  other non-redistributable material.
- For iOS changes, run `./scripts/build-ios-arcade.sh` (or `--incremental`
  when appropriate) and report the resulting `dist/ios/build-info.txt`.
- Do not use the MAME name or logo as the name of this project or a
  derivative product; use it only to describe the upstream source.

For security reports, please read [SECURITY.md](SECURITY.md) first.
