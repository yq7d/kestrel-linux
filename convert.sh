#!/bin/bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
K=$PWD
STAMP=$(date +%Y%m%d-%H%M%S)

RUST=$'\e[38;2;200;100;42m'; B=$'\e[1m'; DIM=$'\e[2m'; R=$'\e[0m'
say()  { echo -e "${RUST}::${R} ${B}$*${R}"; }
info() { echo -e "   ${DIM}$*${R}"; }
yesno() { local a d=${2:-y}; read -rp "$(echo -e "   ${B}$1${R} ${DIM}[$( [[ $d == y ]] && echo Y/n || echo y/N )]${R}: ")" a; a=${a:-$d}; [[ ${a,,} == y* ]]; }

[[ $EUID -ne 0 ]] || { echo "run as your normal user (sudo is used where needed)"; exit 1; }
command -v pacman >/dev/null || { echo "this only works on Arch Linux"; exit 1; }

echo -en "$RUST"; cat src/usr/share/kestrel/logo-small.txt; echo -e "$R"
echo -e "   ${B}Convert this Arch install to Kestrel Linux${R}\n"

say "1/5  installing kestrel-base (kes, branding, splash theme, desktop packages)"
info "this pulls in awesome, lightdm, plymouth, kitty, rofi, pipewire and friends"
BUILD=$(mktemp -d)
( cd pkg/kestrel-base && PKGDEST=$BUILD BUILDDIR=$BUILD makepkg -f --noconfirm >/dev/null )
sudo /usr/bin/pacman -U --needed "$BUILD"/kestrel-base-*.pkg.tar.zst
rm -rf "$BUILD"

say "2/5  boot splash"
if yesno "enable the Kestrel boot splash (hides boot text, rebuilds initramfs)?" y; then
  sudo /usr/lib/kestrel/splash-setup
fi

say "3/5  login"
current_dm=$(readlink /etc/systemd/system/display-manager.service 2>/dev/null || true)
if [[ $current_dm == *lightdm* ]]; then
  info "LightDM already enabled"
else
  [[ -n $current_dm ]] && info "current login manager: $(basename "$current_dm")" || info "you currently log in on the console (startx or similar)"
  if yesno "switch to the Kestrel login screen (LightDM)?" y; then
    [[ -n $current_dm ]] && sudo systemctl disable "$(basename "$current_dm")"
    sudo systemctl enable lightdm
    if [[ -z $current_dm ]] && grep -qs 'startx' ~/.bash_profile ~/.zprofile ~/.profile 2>/dev/null; then
      info "note: your shell profile also runs startx; LightDM starts first so that line won't fire, but you can remove it"
    fi
  fi
fi

say "4/5  desktop config for $USER"
backup() { [[ -e $1 ]] && mv "$1" "$1.pre-kestrel-$STAMP" && info "backed up $1 -> $1.pre-kestrel-$STAMP"; return 0; }
if yesno "install the Kestrel awesome rice, kitty, rofi and fastfetch configs (yours get backed up)?" y; then
  for d in awesome kitty rofi fastfetch neofetch gtk-3.0/settings.ini; do
    backup "$HOME/.config/$d"
  done
  mkdir -p "$HOME/.config/gtk-3.0"
  cp -a /etc/skel/.config/{awesome,kitty,rofi,fastfetch,neofetch} "$HOME/.config/"
  cp -a /etc/skel/.config/gtk-3.0/settings.ini "$HOME/.config/gtk-3.0/"
  info "restore your old rice any time:  mv ~/.config/awesome.pre-kestrel-$STAMP ~/.config/awesome"
fi

say "5/5  Debian packages"
if yesno "set up the Debian layer now (~120 MB download)?" n; then
  kes debian init
else
  info "it sets itself up the first time you install a Debian-only package"
fi

if ! systemctl -q is-enabled NetworkManager iwd systemd-networkd dhcpcd connman 2>/dev/null; then
  sudo systemctl enable NetworkManager
fi
echo
say "done, this is now Kestrel Linux. Reboot to see the splash and login screen."
info "kes --help   |   Super+S in awesome for all shortcuts"
