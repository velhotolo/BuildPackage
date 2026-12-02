#!/usr/bin/env bash
set -euo pipefail

# =========================================================================
# BPACKAGE — Universal LÖVE Release Builder (Windows 64-bit & macOS)
# Author: Lucas Barbosa aka The Old Fool
# =========================================================================

# --- SOFTWARE CONFIGURATION (EDIT HERE) ---
APP_TITLE="My Awesome Software"
APP_NAME="MyAwesomeSoftware"            # No spaces (used for archives & binaries)
IDENTIFIER="com.oldfool.myawesomesoftware"
AUTHOR="Lucas Barbosa aka The Old Fool"
VERSION="1.0.0"
LOVE_VERSION="11.5"

# Optional icon files located in the project root
ICON_ICO="icon.ico"
ICON_ICNS="icon.icns"
# ------------------------------------------

DIST_DIR="dist"
CACHE_DIR=".bpackage_cache"
TEMP_DIR=".bpackage_tmp"

URL_WIN64="https://github.com/love2d/love/releases/download/${LOVE_VERSION}/love-${LOVE_VERSION}-win64.zip"
URL_MACOS="https://github.com/love2d/love/releases/download/${LOVE_VERSION}/love-${LOVE_VERSION}-macos.zip"

echo "=========================================================="
echo " BPACKAGE — Building ${APP_TITLE} v${VERSION}"
echo " Maintained by ${AUTHOR}"
echo "=========================================================="

for cmd in curl zip unzip; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "[ERROR] Missing required dependency: $cmd"
        exit 1
    fi
done

mkdir -p "${DIST_DIR}" "${CACHE_DIR}" "${TEMP_DIR}"

# 1. Universal .love archive
echo "[1/3] Packaging ${APP_NAME}.love..."
LOVE_FILE="${DIST_DIR}/${APP_NAME}.love"
rm -f "${LOVE_FILE}"

zip -9 -r -q "${LOVE_FILE}" . \
    -x "*.git*" \
    -x "${DIST_DIR}/*" \
    -x "${CACHE_DIR}/*" \
    -x "${TEMP_DIR}/*" \
    -x "build.sh" \
    -x "README.md" \
    -x "DOCUMENTATION.md" \
    -x "*.AppImage" \
    -x "*.tar.gz" \
    -x "*.zip" \
    -x ".gitignore"

cp "${LOVE_FILE}" "${DIST_DIR}/${APP_NAME}-v${VERSION}-universal.love"

# 2. Windows 64-bit package
echo "[2/3] Building Windows 64-bit package..."
WIN_CACHE="${CACHE_DIR}/love-${LOVE_VERSION}-win64.zip"
if [ ! -f "${WIN_CACHE}" ]; then
    echo "  -> Downloading Windows 64-bit runtime..."
    curl -sL "${URL_WIN64}" -o "${WIN_CACHE}"
fi

WIN_TMP="${TEMP_DIR}/win64"
rm -rf "${WIN_TMP}"
mkdir -p "${WIN_TMP}"
unzip -q "${WIN_CACHE}" -d "${TEMP_DIR}"
mv "${TEMP_DIR}/love-${LOVE_VERSION}-win64" "${WIN_TMP}/${APP_NAME}"

if [ -f "${ICON_ICO}" ]; then
    if command -v wrestool &> /dev/null; then
        echo "  -> Injecting ${ICON_ICO} into Windows executable..."
        wrestool -u -x -t 14 "${WIN_TMP}/${APP_NAME}/love.exe" > /dev/null 2>&1 || true
        wrestool -m -t 14 -n 101 -R -i "${ICON_ICO}" "${WIN_TMP}/${APP_NAME}/love.exe" -o "${WIN_TMP}/${APP_NAME}/love.exe" 2>/dev/null || true
    else
        echo "  [WARN] 'wrestool' not found (package: icoutils). Keeping default Windows icon."
    fi
fi

cat "${WIN_TMP}/${APP_NAME}/love.exe" "${LOVE_FILE}" > "${WIN_TMP}/${APP_NAME}/${APP_NAME}.exe"
rm -f "${WIN_TMP}/${APP_NAME}/love.exe" "${WIN_TMP}/${APP_NAME}/lovec.exe" "${WIN_TMP}/${APP_NAME}/readme.txt"

cat <<EOF > "${WIN_TMP}/${APP_NAME}/README.txt"
${APP_TITLE} v${VERSION}
Created by ${AUTHOR}
Packaged with BPackage (LÖVE ${LOVE_VERSION})
EOF

WIN_ZIP="${DIST_DIR}/${APP_NAME}-v${VERSION}-win64.zip"
rm -f "${WIN_ZIP}"
(cd "${WIN_TMP}" && zip -9 -r -q "../../${WIN_ZIP}" "${APP_NAME}")
echo "  -> ${WIN_ZIP} ready."

# 3. macOS bundle package
echo "[3/3] Building macOS package..."
MAC_CACHE="${CACHE_DIR}/love-${LOVE_VERSION}-macos.zip"
if [ ! -f "${MAC_CACHE}" ]; then
    echo "  -> Downloading macOS runtime..."
    curl -sL "${URL_MACOS}" -o "${MAC_CACHE}"
fi

MAC_TMP="${TEMP_DIR}/macos"
rm -rf "${MAC_TMP}"
mkdir -p "${MAC_TMP}"
unzip -q "${MAC_CACHE}" -d "${MAC_TMP}"

APP_BUNDLE="${MAC_TMP}/${APP_TITLE}.app"
mv "${MAC_TMP}/love.app" "${APP_BUNDLE}"
cp "${LOVE_FILE}" "${APP_BUNDLE}/Contents/Resources/${APP_NAME}.love"

if [ -f "${ICON_ICNS}" ]; then
    echo "  -> Injecting ${ICON_ICNS} into macOS bundle..."
    cp "${ICON_ICNS}" "${APP_BUNDLE}/Contents/Resources/OS X AppIcon.icns"
    cp "${ICON_ICNS}" "${APP_BUNDLE}/Contents/Resources/GameIcon.icns" 2>/dev/null || true
fi

PLIST="${APP_BUNDLE}/Contents/Info.plist"
if [ -f "${PLIST}" ]; then
    sed -i "s|<string>org.love2d.love</string>|<string>${IDENTIFIER}</string>|g" "${PLIST}"
    sed -i "s|<string>LÖVE</string>|<string>${APP_TITLE}</string>|g" "${PLIST}"
fi

MAC_ZIP="${DIST_DIR}/${APP_NAME}-v${VERSION}-macos.zip"
rm -f "${MAC_ZIP}"
(cd "${MAC_TMP}" && zip -9 -y -r -q "../../${MAC_ZIP}" "${APP_TITLE}.app")
echo "  -> ${MAC_ZIP} ready."

# Cleanup temporary working directory
rm -rf "${TEMP_DIR}"
echo ""
echo "=========================================================="
echo " BPACKAGE COMPLETE! Artifacts in '${DIST_DIR}/':"
ls -lh "${DIST_DIR}" | awk '{print "  " $9 " (" $5 ")"}'
echo "=========================================================="
