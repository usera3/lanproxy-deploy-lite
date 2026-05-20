#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_SERVER="${ROOT_DIR}/distribution/proxy-server-0.1"
SOURCE_INSTALL="${ROOT_DIR}/deploy/linux-lite/install.sh"
SOURCE_README="${ROOT_DIR}/deploy/linux-lite/README.md"
OUT_DIR="${ROOT_DIR}/deploy/out/lanproxy-server-bundle"

if [[ ! -d "${SOURCE_SERVER}" ]]; then
  echo "Missing built server distribution: ${SOURCE_SERVER}"
  exit 1
fi

rm -rf "${OUT_DIR}"
mkdir -p "${OUT_DIR}"

cp -a "${SOURCE_SERVER}" "${OUT_DIR}/proxy-server-0.1"
cp -a "${SOURCE_INSTALL}" "${OUT_DIR}/install.sh"
cp -a "${SOURCE_README}" "${OUT_DIR}/README.md"

echo "Bundle prepared at: ${OUT_DIR}"
echo "Upload the whole directory to your server, then run: chmod +x install.sh && ./install.sh"
