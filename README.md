# Kestrel Linux

Arch underneath, Debian packages when you need them, and a quiet little awesomeWM desktop on top.

Website: https://kestrel.imzire.space

## What's different from plain Arch

- **kes** replaces pacman for day-to-day use. `kes install foo` checks the Arch repos, then the AUR, then Debian, and takes the first hit (Arch wins if both have it). Debian packages live in their own small Debian system under `/var/lib/kestrel/debian` and show up in your menu and `$PATH` like anything else.
- Boot splash, login screen and wallpaper all use the kestrel braille art.
- Default desktop is awesomeWM with a flat top bar and square windows. Super+S shows every shortcut.
- OS updates ship through `kes update`, same as everything else.

## Installing

Grab the ISO from the releases page (or build it, see below), write it to a USB stick and boot it. Then:

```
kestrel-install
```

It can take a whole disk, install next to Windows or another Linux in free space, shrink an existing NTFS/ext4/btrfs partition to make room, reuse a partition, or let you partition by hand. Dual-boot installs get a GRUB menu that lists your other systems.

Already on Arch? `./convert.sh` turns that install into Kestrel without wiping anything. It backs up any config it replaces.

## kes

```
kes install firefox         repo -> AUR -> Debian
kes install --deb foo       force a source (--arch, --aur, --deb)
kes install ./thing.deb     local .deb or .pkg.tar.zst
kes remove foo
kes update                  Arch + AUR + Debian + Kestrel itself
kes search foo
kes where foo               which sources have it
kes owns /usr/bin/foo
kes firmware                device firmware via fwupd
```

Typing `pacman` points you at the right kes command. The real one is still there as `kes pacman ...` if you really need it.

## Building

```
./build-iso.sh          # needs archiso, ends up in out/
```

## How updates work

Everything Kestrel-specific is one package, `kestrel-base` (see `pkg/` and `src/`). Pushing a change under `src/` or `pkg/` to `main` makes GitHub Actions build a new version and publish it to the `repo` release, which every install has as a pacman repo. Users get it on their next `kes update`.

## Layout

```
src/        files the kestrel-base package installs
pkg/        PKGBUILD
iso/        live ISO additions (the installer lives here)
tools/      scripts that generate the logo images
```

## Credits

The logo is traced from Unsplash photos by Doncoombez and iuliu illes.
