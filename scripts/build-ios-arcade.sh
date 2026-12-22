#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# One-command build of the Arcadeer ARCADE libretro core for iOS arm64.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=arcade-libretro-config.sh
source "${SCRIPT_DIR}/arcade-libretro-config.sh"

JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}"
INCREMENTAL=0
DO_STRIP=1
OUT_DIR="${REPO_ROOT}/dist/ios"

usage() {
  cat <<'EOF'
Usage: ./scripts/build-ios-arcade.sh [options]

Build the trimmed, ARCADE-only libretro MAME core for iOS arm64.
Requires macOS, Xcode command-line tools (iphoneos SDK), make, and python3.

Options:
  --jobs N        Parallel make jobs (default: CPU count)
  --out-dir DIR   Output directory (default: dist/ios)
  --incremental   Reuse build/ instead of removing it first. Only use after
                  an iOS build; MAME's libretro object directory is shared
                  between host platforms.
  --no-strip      Keep local symbols in the copied output dylib.
  -h, --help      Show this help.

Output:
  dist/ios/arcade_libretro_arcadeer.dylib
  dist/ios/build-ios.log
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --jobs)
      [[ $# -ge 2 ]] || { usage >&2; exit 2; }
      JOBS="$2"; shift 2 ;;
    --out-dir)
      [[ $# -ge 2 ]] || { usage >&2; exit 2; }
      OUT_DIR="$2"; shift 2 ;;
    --incremental)
      INCREMENTAL=1; shift ;;
    --no-strip)
      DO_STRIP=0; shift ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2 ;;
  esac
done

[[ "$(uname -s)" == "Darwin" ]] || { echo "iOS build requires macOS." >&2; exit 2; }
for tool in xcrun make python3; do
  command -v "${tool}" >/dev/null 2>&1 || { echo "Missing required tool: ${tool}" >&2; exit 2; }
done
xcrun --sdk iphoneos --show-sdk-path >/dev/null 2>&1 || {
  echo "Missing iPhoneOS SDK. Install Xcode and its command-line tools." >&2
  exit 2
}

cd "${REPO_ROOT}"
[[ -f "${ARCADE_SOURCEFILTER}" ]] || {
  echo "Missing SOURCEFILTER: ${ARCADE_SOURCEFILTER}" >&2
  exit 2
}

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/mame-arcade-ios.XXXXXX")"
trap 'rm -rf "${TMP_DIR}"' EXIT

# Verify the exact whitelist before spending time on a build. This is the
# same check as MAME's driverlist generation and is platform-independent.
if ! python3 scripts/build/makedep.py -r "${REPO_ROOT}" driverlist \
    "${REPO_ROOT}/src/mame/mame.lst" \
    -f "${REPO_ROOT}/${ARCADE_SOURCEFILTER}" \
    >"${TMP_DIR}/driverlist.cpp" 2>"${TMP_DIR}/makedep.err"; then
  cat "${TMP_DIR}/makedep.err" >&2
  echo "MAME driverlist generation failed." >&2
  exit 1
fi
DRIVER_LIST_ENTRIES="$(grep -c '^GAME_EXTERN(' "${TMP_DIR}/driverlist.cpp" || true)"
if [[ "${DRIVER_LIST_ENTRIES}" != "${ARCADE_EXPECTED_DRIVER_LIST_ENTRIES}" ]]; then
  echo "Unexpected ARCADE whitelist size: got ${DRIVER_LIST_ENTRIES}, expected ${ARCADE_EXPECTED_DRIVER_LIST_ENTRIES}." >&2
  echo "Check ${ARCADE_SOURCEFILTER} and the FBNeo Arcade DAT mapping." >&2
  exit 1
fi
echo "Whitelist verified: ${DRIVER_LIST_ENTRIES} driver-list entries (7,797 machines + ___empty)."

if [[ "${INCREMENTAL}" -eq 0 ]]; then
  echo "Removing build/ for a clean iOS build (MAME objects are shared across platforms)."
  rm -rf "${REPO_ROOT}/build"
  rm -f "${REPO_ROOT}/${ARCADE_SUBTARGET}_libretro_ios.dylib"
fi

echo "Building trimmed ARCADE libretro core for iOS arm64 (jobs=${JOBS})..."
set -o pipefail
make -f Makefile.libretro \
  platform=ios-arm64 \
  SUBTARGET="${ARCADE_SUBTARGET}" \
  SOURCEFILTER="${ARCADE_SOURCEFILTER}" \
  -j"${JOBS}" 2>&1 | tee "${TMP_DIR}/make.log"

RAW_CORE="${REPO_ROOT}/${ARCADE_SUBTARGET}_libretro_ios.dylib"
[[ -f "${RAW_CORE}" ]] || { echo "Build did not produce ${RAW_CORE}" >&2; exit 1; }

mkdir -p "${OUT_DIR}"
OUT_CORE="${OUT_DIR}/${ARCADE_CORE_BASENAME}.dylib"
cp "${RAW_CORE}" "${OUT_CORE}"
if [[ "${DO_STRIP}" -eq 1 ]]; then
  xcrun strip -x "${OUT_CORE}"
fi

FILE_OUTPUT="$(file "${OUT_CORE}")"
if [[ "${FILE_OUTPUT}" != *"Mach-O 64-bit dynamically linked shared library arm64"* ]]; then
  echo "Unexpected architecture in ${OUT_CORE}: ${FILE_OUTPUT}" >&2
  exit 1
fi

BUILD_INFO="$(xcrun vtool -show-build "${OUT_CORE}")"
if [[ "${BUILD_INFO}" != *"platform IOS"* || "${BUILD_INFO}" != *"minos 12.0"* ]]; then
  echo "Unexpected Mach-O build target in ${OUT_CORE}:" >&2
  printf '%s\n' "${BUILD_INFO}" >&2
  exit 1
fi

nm -gU "${OUT_CORE}" > "${TMP_DIR}/exports.txt"
for symbol in retro_init retro_load_game retro_run retro_cheat_set retro_cheat_reset; do
  if ! grep -q " _${symbol}$" "${TMP_DIR}/exports.txt"; then
    echo "Missing required libretro export: ${symbol}" >&2
    exit 1
  fi
done

cp "${TMP_DIR}/make.log" "${OUT_DIR}/build-ios.log"
{
  echo "target=ios-arm64"
  echo "subtarget=${ARCADE_SUBTARGET}"
  echo "sourcefilter=${ARCADE_SOURCEFILTER}"
  echo "driverlist_entries=${DRIVER_LIST_ENTRIES}"
  echo "source_commit=$(git rev-parse HEAD 2>/dev/null || echo unknown)"
  echo "dirty=$(if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then echo yes; else echo no; fi)"
  echo "sourcefilter_sha256=$(shasum -a 256 "${ARCADE_SOURCEFILTER}" | awk '{print $1}')"
  echo "output=${OUT_CORE}"
  echo "output_sha256=$(shasum -a 256 "${OUT_CORE}" | awk '{print $1}')"
} > "${OUT_DIR}/build-info.txt"

echo
echo "Built: ${OUT_CORE}"
echo "Info:  ${OUT_DIR}/build-info.txt"
