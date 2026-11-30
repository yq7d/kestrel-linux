#!/bin/bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
K=$PWD
WORK=$K/work
OUT=$K/out
RELENG=/usr/share/archiso/configs/releng

msg() { echo -e "\e[38;2;200;100;42m::\e[0m \e[1m$*\e[0m"; }

[[ $EUID -ne 0 ]] || { echo "run as your normal user (makepkg refuses root); sudo is used where needed"; exit 1; }
command -v mkarchiso >/dev/null || { msg "installing archiso"; sudo /usr/bin/pacman -S --needed --noconfirm archiso; }
[[ ${1:-} == --clean ]] && { msg "cleaning"; sudo rm -rf "$WORK"; }
mkdir -p "$WORK" "$OUT"

msg "building kestrel-base package"
rm -rf "$WORK/repo" "$WORK/pkgbuild"
mkdir -p "$WORK/repo" "$WORK/pkgbuild"
( cd pkg/kestrel-base && PKGDEST=$WORK/repo BUILDDIR=$WORK/pkgbuild makepkg -f --nodeps --noconfirm )
repo-add -q "$WORK/repo/kestrel.db.tar.gz" "$WORK"/repo/*.pkg.tar.zst

msg "preparing archiso profile"
rm -rf "$WORK/profile" 2>/dev/null || sudo rm -rf "$WORK/profile"
cp -r "$RELENG" "$WORK/profile"
P=$WORK/profile

sed -i -e 's/^iso_name=.*/iso_name="kestrel"/' \
       -e 's/^iso_label=.*/iso_label="KESTREL_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"/' \
       -e 's/^iso_publisher=.*/iso_publisher="Kestrel Linux"/' \
       -e 's/^iso_application=.*/iso_application="Kestrel Linux Live\/Install Medium"/' "$P/profiledef.sh"
echo 'file_permissions+=(["/usr/local/bin/kestrel-install"]="0:0:755")' >> "$P/profiledef.sh"

grep -rlI 'Arch Linux' "$P/efiboot" "$P/grub" "$P/syslinux" 2>/dev/null | xargs -r sed -i 's/Arch Linux/Kestrel Linux/g'

for p in $(grep -v '^#' iso/packages.extra); do grep -qx "$p" "$P/packages.x86_64" || echo "$p" >> "$P/packages.x86_64"; done

cp -a iso/airootfs/. "$P/airootfs/"
install -Dm644 src/usr/share/kestrel/logo-small.txt "$P/airootfs/usr/share/kestrel/logo-small.txt"
install -Dm644 src/usr/share/kestrel/logo-console.txt "$P/airootfs/usr/share/kestrel/logo-console.txt"
echo kestrel-live > "$P/airootfs/etc/hostname"
mkdir -p "$P/airootfs/opt/kestrel-repo" "$P/airootfs/etc/kestrel"
cp "$WORK"/repo/* "$P/airootfs/opt/kestrel-repo/"
cp "$P/pacman.conf" "$P/airootfs/etc/kestrel/pacman.conf"
cat >> "$P/airootfs/etc/kestrel/pacman.conf" <<CONF

[kestrel]
SigLevel = Optional TrustAll
Server = file:///opt/kestrel-repo
CONF
{
  echo -en '\e[38;5;166m'; cat src/usr/share/kestrel/logo-console.txt; echo -en '\e[0m'
  cat <<'MOTD'

  Kestrel Linux live medium

  To install, type:   kestrel-install

  Wi-Fi first?        iwctl  ->  station wlan0 connect <network>

MOTD
} > "$P/airootfs/etc/motd"

[[ ${PREP_ONLY:-0} == 1 ]] && { msg "profile ready at $P (PREP_ONLY, skipping mkarchiso)"; exit 0; }
msg "building ISO (needs sudo)"
# mkarchiso skips stages that have markers in its work dir; stale ones would ship an old airootfs
sudo rm -rf "$WORK/iso"
sudo mkarchiso -v -r -w "$WORK/iso" -o "$OUT" "$P"
msg "done:"
ls -lh "$OUT"/*.iso
