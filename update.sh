#!/usr/bin/env bash
# Prepare a release from a versioned WordPress CDN URL. Never install or publish.
set -euo pipefail
cd "$(dirname "$0")"
if [[ ${1:-} == --check ]]; then
    url=$(curl --fail --silent --show-error --head --max-time 30 \
        --write-out '%{redirect_url}' --output /dev/null \
        https://appscdn.wordpress.com/downloads/wordpress-com-studio/linux-x64/latest/update)
else
    url=${1:?Pass the official versioned .deb URL or --check}
fi
pattern='^https://appscdn\.wordpress\.com/wp-content/uploads/([0-9]{4}/[0-9]{2})/studio-x64-v([0-9]+\.[0-9]+\.[0-9]+)\.deb$'
[[ $url =~ $pattern ]] || exit 1
month=${BASH_REMATCH[1]}
version=${BASH_REMATCH[2]}
if [[ $1 == --check ]]; then
    echo "$url"
    grep -Fxq "pkgver=$version" PKGBUILD || {
        echo "Studio version differs from PKGBUILD. Review the release." >&2
        exit 2
    }
    exit 0
fi
file=${url##*/}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp wordpress-studio-bin.install "$tmp/"
if [[ -f $file ]]; then
    cp "$file" "$tmp/$file"
else
    curl --proto '=https' --fail --show-error --location -C - -o "$file.part" "$url"
    cp "$file.part" "$tmp/$file"
fi
ar p "$tmp/$file" data.tar.xz | xz -t
ar p "$tmp/$file" control.tar.xz | bsdtar -xOf - ./control > "$tmp/control"
grep -Fx 'Package: studio' "$tmp/control"
grep -Fx "Version: $version" "$tmp/control"
grep -Fx 'Architecture: amd64' "$tmp/control"
hash=$(sha256sum "$tmp/$file" | cut -d' ' -f1)
if grep -Fxq "pkgver=$version" PKGBUILD && ! grep -q PENDING PKGBUILD; then
    grep -Fq "$hash" PKGBUILD || { echo "Checksum changed for $version" >&2; exit 1; }
fi
sed -E -e "s/^pkgver=.*/pkgver=$version/" -e 's/^pkgrel=.*/pkgrel=1/' \
    -e "s|uploads/[0-9]{4}/[0-9]{2}/|uploads/$month/|" \
    -e "s/^sha256sums=.*/sha256sums=('$hash')/" PKGBUILD > "$tmp/PKGBUILD"
(
    cd "$tmp"
    makepkg --verifysource
    makepkg --printsrcinfo > .SRCINFO
)
mv "$tmp/$file" "$tmp/PKGBUILD" "$tmp/.SRCINFO" .
rm -f "$file.part"
