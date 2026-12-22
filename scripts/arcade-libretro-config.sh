#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Shared settings for the Arcadeer ARCADE libretro core.
# Both the iOS and (future) Android build scripts must source this file so
# the same MAME subset and features are built on every platform.

# SUBTARGET must be "arcade": MAME's libretro build adds required Cave cv1k
# blit helpers only for this subtarget.
ARCADE_SUBTARGET="arcade"

# Exact-machine whitelist derived from the FBNeo Arcade only DAT.
# Keep this file and fbneo_arcade_coverage.json in sync when upgrading FBNeo.
ARCADE_SOURCEFILTER="src/mame/fbneo_arcade.flt"

# makedep.py reports 7,797 whitelist drivers plus MAME's required ___empty.
ARCADE_EXPECTED_DRIVER_LIST_ENTRIES=7798

# Basename used by the app's core loader/framework packaging.
ARCADE_CORE_BASENAME="${ARCADE_CORE_BASENAME:-arcade_libretro_arcadeer}"
