#!/usr/bin/env bash
set -euo pipefail

BUILD_DIR="${1:-build-ios}"
DIST_DIR="${2:-dist}"
APP_NAME="PSBoxCloudGaming"
BUNDLE_DIR="${BUILD_DIR}/Payload/${APP_NAME}.app"

rm -rf "${BUILD_DIR}/Payload" "${DIST_DIR}"
mkdir -p "${BUNDLE_DIR}" "${DIST_DIR}"

BIN_PATH=$(find "${BUILD_DIR}" -maxdepth 3 -type f -name "psbox" | head -n 1)
if [ -z "${BIN_PATH}" ]; then
  echo "Error: psbox binary not found in ${BUILD_DIR}"
  exit 1
fi

cp "${BIN_PATH}" "${BUNDLE_DIR}/psbox"
chmod +x "${BUNDLE_DIR}/psbox"

if [ -d "assets" ]; then
  cp -R assets "${BUNDLE_DIR}/assets"
fi

cat > "${BUNDLE_DIR}/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>PSBox</string>
  <key>CFBundleExecutable</key>
  <string>psbox</string>
  <key>CFBundleIdentifier</key>
  <string>com.psbox.cloudgaming.ios</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>PSBox</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.9.8</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSRequiresIPhoneOS</key>
  <true/>
  <key>MinimumOSVersion</key>
  <string>15.0</string>
  <key>UIDeviceFamily</key>
  <array>
    <integer>1</integer>
    <integer>2</integer>
  </array>
  <key>UILaunchScreen</key>
  <dict/>
  <key>UIRequiredDeviceCapabilities</key>
  <array>
    <string>arm64</string>
  </array>
  <key>UIRequiresFullScreen</key>
  <true/>
  <key>UIStatusBarHidden</key>
  <true/>
  <key>UISupportedInterfaceOrientations</key>
  <array>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
  </array>
  <key>UIViewControllerBasedStatusBarAppearance</key>
  <false/>
</dict>
</plist>
EOF

IPA_PATH="${DIST_DIR}/${APP_NAME}[iOS].ipa"
(cd "${BUILD_DIR}" && zip -qry "../${IPA_PATH}" Payload)
shasum -a 256 "${IPA_PATH}" > "${IPA_PATH}.sha256"
echo "Packaged ${IPA_PATH}"
