#!/usr/bin/env bash
# =====================================================================
#  make_manifest.sh
#  Linux/macOS equivalent of Make_Manifest.bat.
#  Run this in the patch folder AFTER changing any DLL or bumping
#  VERSION.txt, then commit manifest.txt alongside the files.
#
#  manifest.txt format (space delimited, # = comment):
#      <scope> <sha256> <filename>
#  scope game = installed into the game folder
#  scope tool = package only (scripts, docs)
# =====================================================================

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$SCRIPT_DIR/manifest.txt"
TMPFILE="$SCRIPT_DIR/manifest.txt.tmp"

TOOL_FILES=(
    "Patch_OIS.bat"
    "OIS_Health_Check.bat"
    "Make_Manifest.bat"
    "make_manifest.sh"
    "VERSION.txt"
    "SECURITY.md"
    "README.md"
    "obsolete.txt"
)

PATCH_VERSION="unknown"
if [[ -f "$SCRIPT_DIR/VERSION.txt" ]]; then
    first_line="$(head -n 1 "$SCRIPT_DIR/VERSION.txt" | tr -d '\r')"
    if [[ -n "$first_line" ]]; then
        PATCH_VERSION="$first_line"
    fi
fi

# Pick sha256sum (Linux) or shasum -a 256 (macOS)
if command -v sha256sum >/dev/null 2>&1; then
    hash_file() { sha256sum -- "$1" | awk '{print tolower($1)}'; }
elif command -v shasum >/dev/null 2>&1; then
    hash_file() { shasum -a 256 -- "$1" | awk '{print tolower($1)}'; }
else
    echo "[ERROR] Neither sha256sum nor shasum found." >&2
    exit 1
fi

echo "==================================================="
echo "  Building manifest for version $PATCH_VERSION"
echo "  Folder: \"$SCRIPT_DIR\""
echo "==================================================="
echo

GAME_COUNT=0
TOOL_COUNT=0
FAIL_COUNT=0

cleanup() {
    rm -f -- "$TMPFILE"
}
trap cleanup EXIT

# Emit CRLF line endings and Original\*.dll paths to match Make_Manifest.bat
{
    printf '# OIS Community Patch manifest\r\n'
    printf '# Version=%s\r\n' "$PATCH_VERSION"
    printf '# Generated=%s\r\n' "$(date '+%a %m/%d/%Y %H:%M:%S')"
    printf '# Format: <scope> <sha256> <filename>\r\n'
    printf '#   game = copied into the game folder\r\n'
    printf '#   tool = package only (scripts and docs)\r\n'
} > "$TMPFILE"

emit() {
    local scope="$1"
    local rel_path="$2"
    local full_path="$3"
    local digest=""
    local note=""

    # If git-lfs isn't installed, tracked files are ~130-byte pointer files;
    # emit the real LFS object's sha256 so downloaders fetch the actual binary
    # instead of accepting the pointer text as valid.
    local fsize
    fsize="$(wc -c < "$full_path" | tr -d ' ')"
    if [[ "$fsize" -le 1024 ]] && head -n 1 "$full_path" | tr -d '\r' | grep -qx 'version https://git-lfs.github.com/spec/v1'; then
        digest="$(awk -F: '/^oid sha256:/{gsub(/\r/,"",$2); print tolower($2); exit}' "$full_path")"
        note=" (LFS oid)"
    fi

    if [[ -z "$digest" ]]; then
        if ! digest="$(hash_file "$full_path")"; then
            echo "[ERROR] Could not hash: $rel_path" >&2
            FAIL_COUNT=$((FAIL_COUNT + 1))
            return 0
        fi
    fi
    if [[ -z "$digest" ]]; then
        echo "[ERROR] Empty hash for: $rel_path" >&2
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return 0
    fi

    printf '%s %s %s\r\n' "$scope" "$digest" "$rel_path" >> "$TMPFILE"
    if [[ "$scope" == "game" ]]; then
        GAME_COUNT=$((GAME_COUNT + 1))
    else
        TOOL_COUNT=$((TOOL_COUNT + 1))
    fi
    printf '  %-4s  %s...  %s%s\n' "$scope" "${digest:0:16}" "$rel_path" "$note"
}

shopt -s nullglob

# Game DLLs (sorted case-insensitively like Windows dir order)
while IFS= read -r -d '' f; do
    name="$(basename -- "$f")"
    emit game "$name" "$f"
done < <(find "$SCRIPT_DIR" -maxdepth 1 -type f -name '*.dll' -print0 | LC_ALL=C sort -zf)

# Original backup DLLs
if [[ -d "$SCRIPT_DIR/Original" ]]; then
    while IFS= read -r -d '' f; do
        name="$(basename -- "$f")"
        emit tool "Original\\$name" "$f"
    done < <(find "$SCRIPT_DIR/Original" -maxdepth 1 -type f -name '*.dll' -print0 | LC_ALL=C sort -zf)
fi

# Package/tool files
for name in "${TOOL_FILES[@]}"; do
    if [[ -f "$SCRIPT_DIR/$name" ]]; then
        emit tool "$name" "$SCRIPT_DIR/$name"
    fi
done

if [[ "$GAME_COUNT" -eq 0 ]]; then
    echo "[ERROR] No .dll files found. Run this from inside the patch folder." >&2
    exit 1
fi
if [[ "$FAIL_COUNT" -gt 0 ]]; then
    echo >&2
    echo "[ERROR] $FAIL_COUNT file(s) could not be hashed. Manifest not written." >&2
    exit 1
fi

mv -f -- "$TMPFILE" "$MANIFEST"
echo
echo "Wrote \"$MANIFEST\""
echo "  game files: $GAME_COUNT"
echo "  tool files: $TOOL_COUNT"
echo
echo "Commit manifest.txt with your changed files."
