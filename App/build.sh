#!/bin/sh
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ $# -ge 1 ]; then
    OUTPUT_ROOT=$1
else
    OUTPUT_ROOT=$SCRIPT_DIR
fi
APP="$OUTPUT_ROOT/TimeMachineBoost.app"
ARCHS="${TMB_ARCHS:-$(uname -m)}"

for ARCH in $ARCHS; do
    case "$ARCH" in
        arm64|x86_64) ;;
        *)
            echo "Unsupported architecture in TMB_ARCHS: $ARCH" >&2
            exit 2
            ;;
    esac
done

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources/en.lproj"
mkdir -p "$APP/Contents/Resources/zh-Hans.lproj"
mkdir -p "$APP/Contents/Resources/es.lproj"

# Debug builds are opt-in so the default output stays identical to previous releases.
if [ "${TMB_BUILD_MODE:-release}" = "debug" ]; then
    SWIFT_OPTIMIZATION="-Onone -g"
else
    SWIFT_OPTIMIZATION="-O"
fi

# Keep the module cache out of the source tree and independent of the user's global cache.
MODULE_CACHE="${TMB_MODULE_CACHE:-${TMPDIR:-/tmp}/TimeMachineBoost-module-cache}"
mkdir -p "$MODULE_CACHE"

TEMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/TimeMachineBoost-build.XXXXXX")
trap 'rm -rf "$TEMP_DIR"' EXIT HUP INT TERM

# A NUL-delimited source list keeps paths with spaces or newlines intact.
find "$SCRIPT_DIR/Sources" -name '*.swift' -print0 | sort -z > "$TEMP_DIR/sources"

for ARCH in $ARCHS; do
    ARCH_CACHE="$MODULE_CACHE/$ARCH"
    mkdir -p "$ARCH_CACHE"
    xargs -0 xcrun swiftc \
        -swift-version 5 \
        -target "$ARCH-apple-macos13.0" \
        -module-cache-path "$ARCH_CACHE" \
        $SWIFT_OPTIMIZATION \
        -o "$TEMP_DIR/TimeMachineBoost-$ARCH" \
        < "$TEMP_DIR/sources"
done

set -- "$TEMP_DIR"/TimeMachineBoost-*
if [ "$#" -eq 1 ]; then
    cp "$1" "$APP/Contents/MacOS/TimeMachineBoost"
else
    /usr/bin/lipo -create "$@" -output "$APP/Contents/MacOS/TimeMachineBoost"
fi

cp "$SCRIPT_DIR/Info.plist" "$APP/Contents/Info.plist"
cp "$SCRIPT_DIR/Resources/en.lproj/Localizable.strings" "$APP/Contents/Resources/en.lproj/Localizable.strings"
cp "$SCRIPT_DIR/Resources/zh-Hans.lproj/Localizable.strings" "$APP/Contents/Resources/zh-Hans.lproj/Localizable.strings"
cp "$SCRIPT_DIR/Resources/es.lproj/Localizable.strings" "$APP/Contents/Resources/es.lproj/Localizable.strings"
cp "$SCRIPT_DIR/Resources/TimeMachineBoost.icns" "$APP/Contents/Resources/TimeMachineBoost.icns"

plutil -lint "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"

echo "Built: $APP"
echo "Architectures: $(/usr/bin/lipo -archs "$APP/Contents/MacOS/TimeMachineBoost")"
