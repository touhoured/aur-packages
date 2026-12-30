#!/usr/bin/env bash
set -e

pacman -Syu --noconfirm --needed devtools nvchecker
useradd -m -u "$(stat -c %u packages)" builder

runuser -u builder -- bash -e <<'BASH'
mkdir -p ~/.config/nvchecker
printf '[keys]\n"github.com" = "%s"\n' "$GH_TOKEN" > ~/.config/nvchecker/keyfile.toml
configs=(packages/*/.nvchecker.toml)
TERM=xterm pkgctl version upgrade --verbose "${configs[@]%/*}"
for dir in packages/*/; do
  (cd "$dir" && makepkg --printsrcinfo > .SRCINFO)
done
BASH
