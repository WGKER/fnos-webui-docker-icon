#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="${APP_DIR}/dist"
FNPACK="${FNPACK:-fnpack}"

APPNAME="$(awk -F= '/^appname=/{print $2}' "${APP_DIR}/manifest")"
VERSION="$(awk -F= '/^version=/{print $2}' "${APP_DIR}/manifest")"

if [[ -z "${APPNAME}" || -z "${VERSION}" ]]; then
  echo "appname or version is missing" >&2
  exit 1
fi

mkdir -p "${DIST_DIR}"
rm -f "${DIST_DIR}"/*.fpk "${DIST_DIR}/SHA256SUMS"

chmod +x "${APP_DIR}"/cmd/* 2>/dev/null || true

# fnpack 1.3.x 签名相关环境变量
if [[ "${SIGN_ENABLED:-false}" == "true" ]]; then
  export FNPACK_KEY="${FNPACK_KEY:-}"
  export FNPACK_CERT="${FNPACK_CERT:-}"
else
  export FNPACK_NOSIGN=1
fi

cd "${APP_DIR}"
"${FNPACK}" build --directory "${APP_DIR}"

FPK_FILE="${APP_DIR}/${APPNAME}.fpk"
if [[ ! -f "${FPK_FILE}" ]]; then
  echo "FPK not found: ${FPK_FILE}" >&2
  exit 1
fi

mv "${FPK_FILE}" "${DIST_DIR}/${APPNAME}-${VERSION}.fpk"
(
  cd "${DIST_DIR}"
  sha256sum "${APPNAME}-${VERSION}.fpk" > SHA256SUMS
)

echo "Built: ${DIST_DIR}/${APPNAME}-${VERSION}.fpk"
