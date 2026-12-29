#!/usr/bin/env bash
# Prepare a release from a versioned WordPress CDN URL. Never install or publish.
set -euo pipefail
cd "$(dirname "$0")"
url=${1:?Pass the official versioned .deb URL}
pattern='^https://appscdn\.wordpress\.com/wp-content/uploads/([0-9]{4}/[0-9]{2})/studio-x64-v([0-9]+\.[0-9]+\.[0-9]+)\.deb$'
[[ $url =~ $pattern ]] || exit 1
month=${BASH_REMATCH[1]}
version=${BASH_REMATCH[2]}
file=${url##*/}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl --proto '=https' --fail --show-error --location -C - -o "$file.part" "$url"
ar p "$file.part" data.tar.xz | xz -t
mv "$file.part" "$tmp/$file"
ar p "$tmp/$file" control.tar.xz | bsdtar -xOf - ./control > "$tmp/control"
grep -Fx 'Package: studio' "$tmp/control"
grep -Fx "Version: $version" "$tmp/control"
grep -Fx 'Architecture: amd64' "$tmp/control"
hash=$(sha256sum "$tmp/$file" | cut -d' ' -f1)
sed -E -e "s/^pkgver=.*/pkgver=$version/" -e 's/^pkgrel=.*/pkgrel=1/' \
    -e "s|uploads/[0-9]{4}/[0-9]{2}/|uploads/$month/|" \
    -e "s/^sha256sums=.*/sha256sums=('$hash')/" PKGBUILD > "$tmp/PKGBUILD"
(
    cd "$tmp"
    makepkg --verifysource
    makepkg --printsrcinfo > .SRCINFO
)
mv "$tmp/$file" "$tmp/PKGBUILD" "$tmp/.SRCINFO" .
