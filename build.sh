#!/usr/bin/env bash
# ============================================================
#  SendProxy Manager - Linux build (x86 + x64, css/dods/hl2dm)
#
#  Dependency paths: SM_PATH, MMS_PATH (optional), HL2_ROOT env vars, or
#  deps/, ./, ../ search. Usage: ./build.sh [--no-archive]
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DO_ARCHIVE=1
[[ "${1:-}" == "--no-archive" ]] && DO_ARCHIVE=0
SDKS="${SENDPROXY_SDKS:-css,dods,hl2dm}"

if [[ -d "${SCRIPT_DIR}/deps/sourcemod" ]]; then
  SM_PATH="${SM_PATH:-${SCRIPT_DIR}/deps/sourcemod}"
elif [[ -d "${SCRIPT_DIR}/sourcemod" ]]; then
  SM_PATH="${SM_PATH:-${SCRIPT_DIR}/sourcemod}"
elif [[ -d "${SCRIPT_DIR}/../sourcemod" ]]; then
  SM_PATH="${SM_PATH:-${SCRIPT_DIR}/../sourcemod}"
fi
if [[ -d "${SCRIPT_DIR}/deps/mmsource" ]]; then
  MMS_PATH="${MMS_PATH:-${SCRIPT_DIR}/deps/mmsource}"
elif [[ -d "${SCRIPT_DIR}/mmsource" ]]; then
  MMS_PATH="${MMS_PATH:-${SCRIPT_DIR}/mmsource}"
elif [[ -d "${SCRIPT_DIR}/../mmsource" ]]; then
  MMS_PATH="${MMS_PATH:-${SCRIPT_DIR}/../mmsource}"
fi
if [[ -d "${SCRIPT_DIR}/deps/hl2sdk-css/public" ]]; then
  HL2_ROOT="${HL2_ROOT:-${SCRIPT_DIR}/deps}"
elif [[ -d "${SCRIPT_DIR}/hl2sdk-css/public" ]]; then
  HL2_ROOT="${HL2_ROOT:-${SCRIPT_DIR}}"
elif [[ -d "${SCRIPT_DIR}/../hl2sdk-css/public" ]]; then
  HL2_ROOT="${HL2_ROOT:-${SCRIPT_DIR}/..}"
fi

echo "  SourceMod : ${SM_PATH:-<not found>}"
echo "  Metamod   : ${MMS_PATH:-<not found, optional>}"
echo "  HL2SDK    : ${HL2_ROOT:-<not found>}"
echo "  SDKs      : ${SDKS}"

[[ -n "${SM_PATH:-}" && -f "${SM_PATH}/public/smsdk_ext.h" ]] || { echo "[ERROR] SourceMod not found." >&2; exit 1; }
[[ -n "${HL2_ROOT:-}" && -d "${HL2_ROOT}/hl2sdk-css/public" ]] || { echo "[ERROR] hl2sdk-css not found." >&2; exit 1; }

# Metamod:Source is optional: this extension is a plain SourceMod extension
# and does not link against Metamod. Only validate it when one was found.
if [[ -n "${MMS_PATH:-}" && ! -f "${MMS_PATH}/core/metamod_plugins.cpp" ]]; then
  echo "[WARN] MMS_PATH does not look like a Metamod:Source checkout; ignoring it."
  MMS_PATH=""
fi

if ! python3 -c "from ambuild2 import run" 2>/dev/null; then
  python3 -m pip install --user --upgrade pip setuptools wheel
  python3 -m pip install --user --upgrade git+https://github.com/alliedmodders/ambuild
fi

if [[ "$(uname -m)" == "x86_64" ]]; then
  if ! echo 'int main(){return 0;}' | gcc -m32 -x c - -o /tmp/_sp32 2>/dev/null; then
    if command -v apt-get >/dev/null 2>&1; then
      sudo apt-get update -qq && sudo apt-get install -y -qq gcc-multilib g++-multilib libstdc++6:i386 || \
        echo "[WARN] multilib install failed; 32-bit build may fail."
    fi
  fi
fi

build_one() {
  local arch="$1"
  local build_dir="${SCRIPT_DIR}/build_${arch}"
  echo "----------------------------------------"
  echo "  Building for ${arch}"
  echo "----------------------------------------"
  rm -rf "${build_dir}"
  mkdir -p "${build_dir}"
  local mms_args=()
  if [[ -n "${MMS_PATH:-}" ]]; then
    mms_args=(--mms-path "${MMS_PATH}")
  fi
  (
    cd "${build_dir}"
    python3 "${SCRIPT_DIR}/extension/configure.py" \
      --sm-path "${SM_PATH}" "${mms_args[@]+"${mms_args[@]}"}" \
      --hl2sdk-root "${HL2_ROOT}" --sdks="${SDKS}" \
      --enable-optimize --arch="${arch}"
    ambuild
  )
}

build_one x86
build_one x64

echo "[STAGE] Assembling release folder..."
DIST="${SCRIPT_DIR}/dist"
rm -rf "${DIST}"
mkdir -p "${DIST}/addons/sourcemod/extensions/x64" \
         "${DIST}/addons/sourcemod/scripting/include" \
         "${DIST}/addons/sourcemod/gamedata"

IFS=',' read -ra GAMES <<< "${SDKS}"
for g in "${GAMES[@]}"; do
  src32="${SCRIPT_DIR}/build_x86/package/addons/sourcemod/extensions/sendproxy.ext.2.${g}.so"
  src64="${SCRIPT_DIR}/build_x64/package/addons/sourcemod/extensions/x64/sendproxy.ext.2.${g}.so"
  [[ -f "${src32}" ]] || { echo "[ERROR] 32-bit binary for ${g} missing." >&2; exit 1; }
  [[ -f "${src64}" ]] || { echo "[ERROR] 64-bit binary for ${g} missing." >&2; exit 1; }
  cp -v "${src32}" "${DIST}/addons/sourcemod/extensions/"
  cp -v "${src64}" "${DIST}/addons/sourcemod/extensions/x64/"
done

[[ -f "${SCRIPT_DIR}/addons/sourcemod/scripting/include/sendproxy.inc" ]] && \
  cp -v "${SCRIPT_DIR}/addons/sourcemod/scripting/include/sendproxy.inc" \
        "${DIST}/addons/sourcemod/scripting/include/"
: > "${DIST}/addons/sourcemod/extensions/sendproxy.autoload"
if [[ -f "${SCRIPT_DIR}/gamedata/sendproxy.txt" ]]; then
  cp -v "${SCRIPT_DIR}/gamedata/sendproxy.txt" "${DIST}/addons/sourcemod/gamedata/"
fi

VERSION="$(grep -oP 'SMEXT_CONF_VERSION\s+"\K[^"]+' "${SCRIPT_DIR}/extension/sdk/smsdk_config.h" || echo 1.3.0)"
if [[ "${DO_ARCHIVE}" == "1" ]]; then
  tar -czf "${SCRIPT_DIR}/SendProxy-${VERSION}-all-linux.tar.gz" -C "${DIST}" addons
fi
echo "[OK] Built version ${VERSION}"
echo "  dist/ -> ${DIST}"
