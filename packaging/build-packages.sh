#!/usr/bin/env bash
# Builds the Dotnetumentation .deb and .rpm packages into artifacts/packages/.
# One package holds both apps, self-contained, in /usr/lib/dotnetumentation:
#   /usr/bin/dotnetumentation       CLI (src/Dotnetumentation.Cli)
#   /usr/bin/dotnetumentation-gui   GUI (src/Dotnetumentation.App), with a menu entry
#
# Versioning: Nerdbank.GitVersioning, version.json holds "<year>.<month>" (e.g. 26.10) and the git
# height becomes the patch number (26.10.0, 26.10.1, ...). When the month changes, version.json is
# updated to the current year/month first (commit it so the next builds count from there).
#
# Usage: packaging/build-packages.sh [--no-bump] [--skip-tests] [deb|rpm ...]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/artifacts/packages"
STAGE="$ROOT/artifacts/stage"
TOOLS="$ROOT/artifacts/tools"
NFPM_VERSION=2.49.0
NFPM_SHA256=2afaa5ffb5e3493402e31e7c67a5a1fb42133e3f66fc315ca0051934125561c7

bump=true
tests=true
formats=()
for arg in "$@"; do
    case "$arg" in
        --no-bump) bump=false ;;
        --skip-tests) tests=false ;;
        deb|rpm) formats+=("$arg") ;;
        *) echo "Usage: $0 [--no-bump] [--skip-tests] [deb|rpm ...]" >&2; exit 2 ;;
    esac
done
[[ ${#formats[@]} -gt 0 ]] || formats=(deb rpm)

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
prerelease=""
if [[ "$(dotnet nbgv get-version -v PublicRelease)" != "True" ]]; then
    # Builds outside the main branch / release tags sort before the release of the same version.
    prerelease="g$(dotnet nbgv get-version -v GitCommitIdShort)"
fi
echo "Dotnetumentation version: $version${prerelease:+~$prerelease}"

# ── build ──
if $tests; then
    dotnet test "$ROOT/Dotnetumentation.slnx" -c Release
fi

rm -rf "$STAGE"
mkdir -p "$STAGE" "$OUT"
publish() {
    dotnet publish "$ROOT/$1" -c Release -r linux-x64 --self-contained true -o "$2"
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

sed "s|@BIN@|/usr/bin/dotnetumentation-gui|" "$ROOT/packaging/dotnetumentation.desktop" > "$STAGE/dotnetumentation.desktop"
# A umask of 002 would otherwise ship group-writable files.
chmod -R go-w "$STAGE"

# ── nfpm (single static binary, builds both formats without dpkg/rpmbuild) ──
nfpm="$(command -v nfpm || true)"
if [[ -z "$nfpm" ]]; then
    nfpm="$TOOLS/nfpm-$NFPM_VERSION/nfpm"
    if [[ ! -x "$nfpm" ]]; then
        archive="$TOOLS/nfpm_${NFPM_VERSION}_Linux_x86_64.tar.gz"
        mkdir -p "$(dirname "$nfpm")"
        curl -fsSL -o "$archive" \
            "https://github.com/goreleaser/nfpm/releases/download/v$NFPM_VERSION/nfpm_${NFPM_VERSION}_Linux_x86_64.tar.gz"
        echo "$NFPM_SHA256  $archive" | sha256sum -c --quiet -
        tar -xzf "$archive" -C "$(dirname "$nfpm")" nfpm
        rm "$archive"
    fi
fi

export DOTNETUMENTATION_VERSION="$version" DOTNETUMENTATION_PRERELEASE="$prerelease"
for format in "${formats[@]}"; do
    rm -f "$OUT"/dotnetumentation*."$format"
    "$nfpm" package --config "$ROOT/packaging/nfpm.yaml" --packager "$format" --target "$OUT/"
done
ls -1 "$OUT"
