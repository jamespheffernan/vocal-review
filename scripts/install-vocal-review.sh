#!/usr/bin/env zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_PATH="$ROOT_DIR/VocalReview.xcodeproj"
SCHEME="VocalReview"
CONFIGURATION="Release"
DESTINATION="platform=macOS"
PRODUCT_NAME="VocalReview.app"
INSTALL_PATH="/Applications/Vocal Review.app"
BUNDLE_ID="com.jamesheffernan.VocalReview"

SIGN_IDENTITY="${VOCAL_REVIEW_CODE_SIGN_IDENTITY:-Apple Development: jamespheffernan@me.com (3MVGA7QVHM)}"
DEVELOPMENT_TEAM="${VOCAL_REVIEW_DEVELOPMENT_TEAM:-SA42CTY6NM}"

build_args=(
  -project "$PROJECT_PATH"
  -scheme "$SCHEME"
  -configuration "$CONFIGURATION"
  -destination "$DESTINATION"
)

signing_args=(
  CODE_SIGN_STYLE=Manual
  CODE_SIGN_IDENTITY="$SIGN_IDENTITY"
  DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM"
)

echo "Building signed $CONFIGURATION app..."
xcodebuild "${build_args[@]}" clean build "${signing_args[@]}"

build_settings="$(
  xcodebuild "${build_args[@]}" -showBuildSettings "${signing_args[@]}"
)"
built_products_dir="$(
  awk -F'= ' '/^[[:space:]]*BUILT_PRODUCTS_DIR = / { print $2; exit }' <<< "$build_settings"
)"
built_app="$built_products_dir/$PRODUCT_NAME"

if [[ ! -d "$built_app" ]]; then
  echo "Built app not found: $built_app" >&2
  exit 1
fi

echo "Verifying built app signature..."
codesign --verify --strict --deep --verbose=4 "$built_app"

signature_details="$(codesign -dv --verbose=4 "$built_app" 2>&1)"
designated_requirement="$(codesign -d -r- "$built_app" 2>&1)"

if ! grep -q "Identifier=$BUNDLE_ID" <<< "$signature_details"; then
  echo "Refusing install: bundle identifier is not $BUNDLE_ID." >&2
  exit 1
fi

if ! grep -q "Authority=Apple Development:" <<< "$signature_details"; then
  echo "Refusing install: app is not signed with an Apple Development certificate." >&2
  exit 1
fi

if ! grep -q "TeamIdentifier=$DEVELOPMENT_TEAM" <<< "$signature_details"; then
  echo "Refusing install: team id does not match $DEVELOPMENT_TEAM." >&2
  exit 1
fi

if ! grep -q "Info.plist entries=" <<< "$signature_details"; then
  echo "Refusing install: Info.plist is not bound into the signature." >&2
  exit 1
fi

if ! grep -q "Sealed Resources version=2" <<< "$signature_details"; then
  echo "Refusing install: resources are not sealed in the app signature." >&2
  exit 1
fi

if ! grep -q "identifier \"$BUNDLE_ID\"" <<< "$designated_requirement"; then
  echo "Refusing install: designated requirement does not contain the stable bundle id." >&2
  exit 1
fi

if ! grep -q "anchor apple generic" <<< "$designated_requirement"; then
  echo "Refusing install: designated requirement is not certificate-backed." >&2
  exit 1
fi

echo "Installing to $INSTALL_PATH..."
osascript -e "tell application id \"$BUNDLE_ID\" to quit" 2>/dev/null || true
sleep 1
pkill -x VocalReview 2>/dev/null || true
rm -rf "$INSTALL_PATH"
ditto "$built_app" "$INSTALL_PATH"

echo "Verifying installed app signature..."
codesign --verify --strict --deep --verbose=4 "$INSTALL_PATH"
codesign -d -r- "$INSTALL_PATH" >/dev/null

open "$INSTALL_PATH"
echo "Launched $INSTALL_PATH"
