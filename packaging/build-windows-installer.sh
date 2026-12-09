#!/usr/bin/env bash
# Builds the Dotnetumentation Windows installer (artifacts/packages/dotnetumentation-<version>-win-x64-setup.exe) with NSIS.
# It installs the GUI (Start menu shortcut) and the dotnetumentation CLI (added to the user's PATH) into one folder.
#
# Runs on Linux (or macOS): the app is cross-published for win-x64 and makensis builds the setup.exe, no
# Windows machine needed. makensis: "nsis" on Debian/Ubuntu, "mingw32-nsis" on Fedora, "makensis" on Homebrew.
#
# Versioning: Nerdbank.GitVersioning, version.json holds "<year>.<month>" (e.g. 26.10) and the git
# height becomes the patch number (26.10.0, 26.10.1, ...). When the month changes, version.json is
# updated to the current year/month first (commit it so the next builds count from there).
#
# Usage: packaging/build-windows-installer.sh [--no-bump] [--skip-tests]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/artifacts/packages"
STAGE="$ROOT/artifacts/stage-win"

bump=true
tests=true
for arg in "$@"; do
    case "$arg" in
        --no-bump) bump=false ;;
        --skip-tests) tests=false ;;
        *) echo "Usage: $0 [--no-bump] [--skip-tests]" >&2; exit 2 ;;
    esac
done

makensis="$(command -v makensis || true)"
if [[ -z "$makensis" ]]; then
    echo "makensis not found: install NSIS 3 (apt install nsis / dnf install mingw32-nsis / brew install makensis)" >&2
    exit 1
fi

cd "$ROOT"
dotnet tool restore >/dev/null

# ── version ──
expected="$(date +%y).$(date +%-m)"
current="$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' version.json)"
if [[ "$current" != "$expected" ]]; then
    if $bump; then
        # Not "nbgv set-version": that rewrites version.json and drops the other settings.
        sed -i "s/^\( *\"version\": *\"\)[^\"]*\"/\1$expected\"/" version.json
        echo "version.json: $current -> $expected (commit this change)"
    else
        echo "warning: version.json is $current, current month would be $expected" >&2
    fi
fi

version="$(dotnet nbgv get-version -v SimpleVersion)"
suffix=""
if [[ "$(dotnet nbgv get-version -v PublicRelease)" != "True" ]]; then
    # Builds outside the main branch / release tags are marked with their commit.
    suffix="-g$(dotnet nbgv get-version -v GitCommitIdShort)"
fi
echo "Dotnetumentation version: $version$suffix"

# ── build ──
if $tests; then
    dotnet test "$ROOT/Dotnetumentation.slnx" -c Release
fi

rm -rf "$STAGE"
mkdir -p "$STAGE" "$OUT"
publish() {
    dotnet publish "$ROOT/$1" -c Release -r win-x64 --self-contained true -o "$2"
}
publish src/Dotnetumentation.App/Dotnetumentation.App.csproj "$STAGE/app"
publish src/Dotnetumentation.Cli/Dotnetumentation.Cli.csproj "$STAGE/cli"

# Both apps share one folder (runtime, Core, Roslyn). Files they have in common must be identical,
# otherwise one app would run with the other's version of a dependency.
(
    cd "$STAGE/cli"
    find . -type f | while read -r f; do
        if [[ -e "$STAGE/app/$f" ]] && ! cmp -s "$f" "$STAGE/app/$f"; then
            echo "error: $f differs between the GUI and CLI publish output" >&2
            exit 1
        fi
    done
)
cp -a --no-clobber "$STAGE/cli/." "$STAGE/app/"
rm -rf "$STAGE/cli"
find "$STAGE/app" -name '*.pdb' -delete
# License notices next to the executables, as in the Linux packages.
cp "$ROOT/LICENSE" "$ROOT/THIRD_PARTY_NOTICES.md" "$STAGE/app/"
cp -r "$ROOT/licenses" "$STAGE/app/licenses"
# The license page of the installer shows plain text, which needs CRLF line endings.
sed 's/\r$//; s/$/\r/' "$ROOT/LICENSE" > "$STAGE/LICENSE.txt"

# The uninstaller deletes exactly the files the installer copies (never "RMDir /r $INSTDIR": the user may have
# picked a folder with other content). -depth lists every directory after its contents.
(
    cd "$STAGE/app"
    find . -type f | sed 's|^\./||; s|/|\\|g; s|\$|$$|g; s|.*|Delete "$INSTDIR\\&"|'
    find . -mindepth 1 -depth -type d | sed 's|^\./||; s|/|\\|g; s|\$|$$|g; s|.*|RMDir "$INSTDIR\\&"|'
) > "$STAGE/uninstall-files.nsh"

# ── NSIS ──
rm -f "$OUT"/dotnetumentation-*-setup.exe
"$makensis" -V2 -INPUTCHARSET UTF8 \
    -DVERSION="$version$suffix" \
    -DVERSION4="$version.0" \
    -DSTAGE="$STAGE/app" \
    -DLICENSE_FILE="$STAGE/LICENSE.txt" \
    -DUNINSTALL_LIST="$STAGE/uninstall-files.nsh" \
    -DICON="$ROOT/src/Dotnetumentation.App/Assets/icon.ico" \
    -DOUTFILE="$OUT/dotnetumentation-$version$suffix-win-x64-setup.exe" \
    "$ROOT/packaging/dotnetumentation.nsi"
ls -1 "$OUT"/dotnetumentation-*-setup.exe
