# wordpress-studio-bin

Unofficial x86_64 Arch Linux and CachyOS package for
[WordPress Studio](https://wordpress.studio/). Pending AUR publication.

Tested on CachyOS by migrating from `studio` 2.6.0-1 to
`wordpress-studio-bin` 2.7.1-1. Both existing sites worked after migration.

## Local build

Review PKGBUILD and wordpress-studio-bin.install first. With base-devel
installed, run as a regular user in the repository:

```sh
makepkg --verifysource
makepkg -s
namcap PKGBUILD
namcap wordpress-studio-bin-*.pkg.tar.zst
```

### namcap findings for 2.7.1

The Java warning points to a macOS Mach-O executable bundled with
`trash`. Linux uses a separate implementation. The PHP warning points
to three PHAR files. WP-CLI, Blueprints and Reprint all reported their
versions using the bundled PHP executable with system PHP off PATH.

## Migration and testing

Close Studio, export your sites and back up your Studio settings before
installing. The package conflicts with studio, wordpress-studio and
wordpress-studio-git. Review pacman's replacement prompt carefully.
Install the exact archive printed by `makepkg --packagelist` with
`sudo pacman -U <archive>`.

Like the upstream Debian installer, the install and upgrade hooks grant
the bundled Node executable CAP_NET_BIND_SERVICE. Any local user able
to run this Node binary can use it to listen on privileged ports.

1. Check `getcap /usr/lib/studio/resources/bin/node` for cap_net_bind_service=ep.
2. Start Studio from the application menu and check the version and site list.
3. Start a test site, load its home page and WP Admin, and test a custom domain
   over HTTP and HTTPS. Stop and restart the site.
4. Repeat after an upgrade and confirm the site and settings persist.

## Maintaining releases

Run `./update.sh --check` to print the official Linux x64 redirect.
Exit code 2 means the version differs. The daily GitHub Actions check
also fails on network errors or unexpected URLs. Inspect the log before
preparing a release. The workflow never publishes packages.

For a new release, pass the reviewed versioned URL to `./update.sh 'URL'`.
Use a clean directory without another copy of that release. The script
resumes partial downloads, checks Debian metadata and the compressed
payload, then regenerates PKGBUILD and .SRCINFO. The SHA-256 digest
pins the downloaded bytes and provides no independent proof of origin.
Review the upstream postinst, dependencies and file layout for changes.
Build and test before publishing PKGBUILD, .SRCINFO and the install script
to the AUR. Keep downloaded binaries and build outputs out of Git.
