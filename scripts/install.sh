#!/bin/zsh
# Builds Cars (Release) and installs it onto paired iPhone and/or iPad devices.
#
# Usage:
#   scripts/install.sh                     # build & install on Brian's iPhone and iPad (61)
#   scripts/install.sh "Brian's iPhone"    # install on a specific device by name or UDID
#   scripts/install.sh --debug             # build Debug configuration instead of Release
set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED="${CARS_DERIVED_DATA:-$HOME/Library/Developer/Xcode/DerivedData/Cars-install}"
CONFIG="Release"
TARGETS=()

for arg in "$@"; do
  case "$arg" in
    --debug) CONFIG="Debug" ;;
    --release) CONFIG="Release" ;;
    *) TARGETS+=("$arg") ;;
  esac
done

if (( ${#TARGETS[@]} == 0 )); then
  TARGETS=("Brian's iPhone" "iPad (61)")
fi

log() { print -r -- "[$(date '+%H:%M:%S')] $*"; }

cd "$REPO"
log "Generating Xcode project…"
xcodegen generate --quiet

log "Building Cars ($CONFIG) for iOS/iPadOS…"
xcodebuild \
  -project Cars.xcodeproj \
  -scheme Cars \
  -configuration "$CONFIG" \
  -destination "generic/platform=iOS" \
  -derivedDataPath "$DERIVED" \
  -allowProvisioningUpdates \
  build

APP_PATH="$DERIVED/Build/Products/${CONFIG}-iphoneos/Cars.app"
if [[ ! -d "$APP_PATH" ]]; then
  log "ERROR: Built app not found at $APP_PATH"
  exit 1
fi

PROFILE="$APP_PATH/embedded.mobileprovision"
if [[ -f "$PROFILE" ]]; then
  EXPIRY=$(security cms -D -i "$PROFILE" 2>/dev/null | plutil -extract ExpirationDate raw -o - - 2>/dev/null || echo "unknown")
  log "Provisioning profile expires: $EXPIRY"
fi

DEVICE_LIST=$(xcrun devicectl list devices 2>/dev/null)
INSTALLED=0
FAILED=0

for target in "${TARGETS[@]}"; do
  UDID=""
  if [[ "$target" =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{16}$ || "$target" =~ ^[0-9A-Fa-f]{40}$ || "$target" =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}- ]]; then
    UDID="$target"
  else
    UDID=$(print -r -- "$DEVICE_LIST" | awk -v name="$target" '
      index($0, name) == 1 {
        for (i = 1; i <= NF; i++) {
          if ($i ~ /^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{16}$/ || $i ~ /^[0-9a-f]{40}$/ || $i ~ /^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-/) {
            print $i
            exit
          }
        }
      }')
  fi

  if [[ -z "$UDID" ]]; then
    log "SKIP: Device \"$target\" not found in paired devices."
    FAILED=$((FAILED + 1))
    continue
  fi

  log "Installing on \"$target\" ($UDID)…"
  if xcrun devicectl device install app --device "$UDID" "$APP_PATH"; then
    log "Installed on \"$target\"."
    INSTALLED=$((INSTALLED + 1))
  else
    log "WARN: Failed to install on \"$target\" (make sure it is unlocked and reachable over Wi-Fi or USB)."
    FAILED=$((FAILED + 1))
  fi
done

log "Finished: $INSTALLED installed, $FAILED skipped/failed."
if (( INSTALLED == 0 )); then
  exit 1
fi
