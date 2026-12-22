#!/usr/bin/env bash
# Test the documented pipe and update command with the current tree as a GitHub archive.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/test user" XDG_DATA_HOME="$tmp/test user/data" XDG_CACHE_HOME="$tmp/cache"
export PATH="$tmp/bin:$HOME/.local/bin:$PATH"
unset TYPST_PACKAGE_PATH TYPST_FONT_PATHS
mkdir -p "$tmp/bin" "$tmp/hse-slides-main" "$HOME"
cp -R "$root"/{src,static,assets,template,typst.toml,lib.typ,LICENSE,install.sh} "$tmp/hse-slides-main/"
export ARCHIVE="$tmp/main.tar.gz"
tar -czf "$ARCHIVE" -C "$tmp" hse-slides-main
cat > "$tmp/bin/curl" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ "$4" == https://codeload.github.com/sprvd/hse-slides/tar.gz/refs/heads/main && "$5" == -o ]]
cp "$ARCHIVE" "$6"
STUB
chmod +x "$tmp/bin/curl"
cd "$HOME"
bash < "$root/install.sh"
spec=$(sed -n 's/^#import "\(@local\/hse-slides:[0-9.]*\)".*/\1/p' "$root/template/main.typ")
typst init "$spec" talk
typst compile talk/main.typ 2>log
[[ -s talk/main.pdf && ! -s log ]] || { cat log >&2; exit 1; }
pkg=$(dirname "$(readlink "$HOME/.local/bin/hse-slides")")
hse-slides update
[[ -z "$(find "$(dirname "$pkg")" -name '.previous.*' -print)" ]]
echo 'local edits' > "$pkg/sentinel"
hse-slides update
[[ ! -e "$pkg/sentinel" ]]
grep -Fx 'local edits' "$(dirname "$pkg")"/.previous.*/*/sentinel
echo broken > "$ARCHIVE"
if hse-slides update 2>log; then exit 1; fi
typst compile talk/main.typ
[[ -z "$(find "$(dirname "$pkg")" -name '.install.*' -print)" ]]

# A manual installation must never get replaced.
export HOME="$tmp/other" TYPST_PACKAGE_PATH="$tmp/custom path"
mkdir -p "$TYPST_PACKAGE_PATH/local/hse-slides" "$HOME"
ln -s "$root" "$TYPST_PACKAGE_PATH/local/hse-slides/${spec##*:}"
tar -czf "$ARCHIVE" -C "$tmp" hse-slides-main
if bash "$root/install.sh" 2>log; then exit 1; fi
grep -F 'ручная установка' log
[[ -L "$TYPST_PACKAGE_PATH/local/hse-slides/${spec##*:}" ]]
