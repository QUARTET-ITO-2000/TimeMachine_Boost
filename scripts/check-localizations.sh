#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
RESOURCE_DIR="$PROJECT_DIR/App/Resources"
TEMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/TimeMachineBoost-l10n.XXXXXX")
trap 'rm -rf "$TEMP_DIR"' EXIT HUP INT TERM

for LOCALE in en zh-Hans es; do
    if [ ! -f "$RESOURCE_DIR/$LOCALE.lproj/Localizable.strings" ]; then
        echo "Missing localization: $LOCALE" >&2
        exit 1
    fi
done

REFERENCE_KEYS=
REFERENCE_LOCALE=
LOCALE_COUNT=0

for FILE in "$RESOURCE_DIR"/*.lproj/Localizable.strings; do
    [ -f "$FILE" ] || continue

    LOCALE=$(basename "$(dirname "$FILE")" .lproj)
    RAW_KEYS="$TEMP_DIR/$LOCALE.raw"
    KEYS="$TEMP_DIR/$LOCALE.keys"

    plutil -lint "$FILE" >/dev/null
    sed -n 's/^[[:space:]]*"\([^"]*\)"[[:space:]]*=.*/\1/p' "$FILE" \
        | LC_ALL=C sort > "$RAW_KEYS"

    DUPLICATES=$(LC_ALL=C uniq -d "$RAW_KEYS")
    if [ -n "$DUPLICATES" ]; then
        echo "Duplicate localization keys in $FILE:" >&2
        echo "$DUPLICATES" >&2
        exit 1
    fi

    LC_ALL=C sort -u "$RAW_KEYS" > "$KEYS"
    COUNT=$(wc -l < "$KEYS" | tr -d ' ')
    if [ "$COUNT" -eq 0 ]; then
        echo "No localization keys found in $FILE" >&2
        exit 1
    fi

    echo "$LOCALE: $COUNT keys"
    LOCALE_COUNT=$((LOCALE_COUNT + 1))

    if [ -z "$REFERENCE_KEYS" ]; then
        REFERENCE_KEYS=$KEYS
        REFERENCE_LOCALE=$LOCALE
    elif ! diff -u "$REFERENCE_KEYS" "$KEYS" >&2; then
        echo "Localization keys differ: $REFERENCE_LOCALE vs $LOCALE" >&2
        exit 1
    fi
done

if [ "$LOCALE_COUNT" -eq 0 ]; then
    echo "No Localizable.strings files found under $RESOURCE_DIR" >&2
    exit 1
fi

echo "Localization keys match across $LOCALE_COUNT locales."
