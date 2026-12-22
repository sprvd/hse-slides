#!/usr/bin/env bash
set -euo pipefail

fail() { printf '%s\n' "$*" >&2; exit 1; }

main() {
    [[ $# -eq 0 || ( $# -eq 1 && $1 == update ) ]] || fail 'Использование: hse-slides update'
    for tool in typst curl tar; do
        command -v "$tool" >/dev/null || fail "Установите $tool и повторите команду."
    done
    local fonts packages root version spec dest pkg backup font
    local bin="$HOME/.local/bin/hse-slides"
    case "$(uname -s)" in
        Linux) fonts="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/hse-slides" ;;
        Darwin) fonts="$HOME/Library/Fonts" ;;
        *) fail 'Для этой системы используйте scripts/install.py из репозитория.' ;;
    esac

    # Ask the compiler for its actual path, including any XDG or CLI overrides.
    packages=${TYPST_PACKAGE_PATH:-}
    if [[ -z "$packages" ]]; then
        packages=$(typst info --format json --pretty | sed -n 's/^ *"package-path": "\(.*\)",*$/\1/p')
    fi
    [[ -n "$packages" ]] || fail 'Укажите каталог пакетов через TYPST_PACKAGE_PATH.'
    mkdir -p "$packages/local/hse-slides"
    root=$(cd "$packages/local/hse-slides" && pwd -P)
    if [[ -e "$bin" || -L "$bin" ]]; then
        [[ -L "$bin" && $(readlink "$bin") == "$root"/*/install.sh ]] ||
            fail "Путь $bin уже занят. Файл сохранён."
    fi

    # Stage on the destination filesystem. Test the download before replacing anything.
    stage=$(mktemp -d "$root/.install.XXXXXXXX")
    trap 'rm -rf -- "$stage"' EXIT
    curl -fsSL --retry 2 https://codeload.github.com/sprvd/hse-slides/tar.gz/refs/heads/main -o "$stage/main.tar.gz"
    tar -xzf "$stage/main.tar.gz" -C "$stage" --strip-components=1
    version=$(sed -n 's/^version = "\([0-9.]*\)"$/\1/p' "$stage/typst.toml")
    [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Не удалось определить версию пакета.'
    spec="@local/hse-slides:$version"
    dest="$root/$version"
    if [[ -L "$dest" || ( -e "$dest" && ! -f "$dest/.hse-slides-managed" ) ]]; then
        fail "В $dest уже есть ручная установка. Она оставлена без изменений."
    fi
    pkg="$stage/packages/local/hse-slides/$version"
    mkdir -p "$pkg"
    mv "$stage"/{typst.toml,lib.typ,src,static,assets,template,LICENSE,install.sh} "$pkg/"
    chmod +x "$pkg/install.sh"
    touch "$pkg/.hse-slides-managed"
    typst init --package-path "$stage/packages" "$spec" "$stage/check" >/dev/null 2>&1 ||
        fail "Проверьте версию Typst. Для $spec требуется Typst 0.15.1 или новее."
    typst compile --package-path "$stage/packages" --font-path "$pkg/static/fonts" "$stage/check/main.typ"

    if ! typst fonts | grep -Fx 'HSE Sans' >/dev/null; then
        mkdir -p "$fonts"
        for font in "$pkg"/static/fonts/HSE_Sans/*.otf; do
            [[ -e "$fonts/${font##*/}" || -L "$fonts/${font##*/}" ]] || cp "$font" "$fonts/"
        done
        if command -v fc-cache >/dev/null; then fc-cache "$fonts" || true; fi
    fi

    mkdir -p "$HOME/.local/bin"
    if [[ ! -d "$dest" ]]; then
        mv "$pkg" "$dest"
    elif ! diff -qr "$pkg" "$dest" >/dev/null; then
        backup=$(mktemp -d "$root/.previous.XXXXXXXX")
        mv "$dest" "$backup/$version"
        if ! mv "$pkg" "$dest"; then
            mv "$backup/$version" "$dest"
            fail 'Обновление не удалось. Восстановлена предыдущая версия.'
        fi
        printf 'Предыдущая копия сохранена в %s\n' "$backup/$version"
    fi
    ln -sfn "$dest/install.sh" "$bin"
    printf 'Готово. %s\n\ntypst init %s my-talk\n' "$spec" "$spec"
    if typst fonts | grep -Fx 'HSE Sans' >/dev/null; then
        echo 'typst compile my-talk/main.typ'
    else
        printf 'typst compile --font-path "%s/static/fonts" my-talk/main.typ\n' "$dest"
    fi
    case ":${PATH}:" in
        *":$HOME/.local/bin:"*) echo 'Обновление — hse-slides update' ;;
        *) echo 'Обновление — ~/.local/bin/hse-slides update' ;;
    esac
}

main "$@"
