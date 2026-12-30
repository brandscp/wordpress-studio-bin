# Maintainer: brandscp
# Repackage the official WordPress Studio desktop release for Arch.
pkgname=wordpress-studio-bin
pkgver=2.7.1
pkgrel=1
pkgdesc="Desktop application for local WordPress development"
arch=('x86_64')
url="https://wordpress.studio/"
license=('GPL-2.0-or-later')
depends=(alsa-lib at-spi2-core ca-certificates cairo glib2 gtk3 hicolor-icon-theme
         libcap libcups libdrm libnotify libsecret libx11 libxcb libxcomposite
         libxdamage libxext libxfixes libxkbcommon libxrandr mesa nspr nss
         pango polkit xdg-utils)
optdepends=('gnome-keyring: store credentials in a Secret Service provider')
provides=("wordpress-studio=$pkgver")
conflicts=(studio wordpress-studio wordpress-studio-git)
options=('!strip' '!debug')
install=wordpress-studio-bin.install
source=("https://appscdn.wordpress.com/wp-content/uploads/2026/12/studio-x64-v$pkgver.deb")
sha256sums=('e1b8d12a5a1eb365c6be50d73eae3ec2c5952eeea922ff62d487adb025768d6d')

package() {
    bsdtar --no-same-owner --exclude="./usr/share/lintian" -xf "$srcdir/data.tar.xz" -C "$pkgdir" ./usr
    test -x "$pkgdir/usr/bin/studio" || return 1
    test -x "$pkgdir/usr/lib/studio/resources/bin/node" || return 1
    test -f "$pkgdir/usr/share/applications/studio.desktop" || return 1
}
