#!/system/bin/sh
# Clover (Mi Pad 4) root-dd unlock payload.
# Backs up xbl/xblbak/abl/ablbak, writes patched images, verifies read-back.
# unlock.bin is NOT written to flash: it is a fastboot-stage token
# consumed by 'fastboot oem unlock' from RAM.
export PATH=/system/bin:/system/xbin:/sbin:$PATH

DIR=/data/local/tmp/cul
BK=/sdcard/cul_backup
BY=/dev/block/bootdevice/by-name

say() { echo "[PAYLOAD] $*"; }

[ "$(id -u)" = "0" ] || { say "ERR not root (uid=$(id -u))"; exit 10; }

EXP_XBL=f0f51f7b9fc8e0b6825310fa231ad53c
EXP_ABL=069063552616dfb1f86a7109fc94416b
EXP_TOK=3ee15de5946aeb3783a55b464fa86470

# pure-shell md5 extraction (no awk: minimal su environments lack it)
md5f() { h=$(md5sum "$1" 2>/dev/null); echo "${h%% *}"; }

for f in xbl.elf abl.elf unlock.bin unlock_payload.sh; do
  [ -f "$DIR/$f" ] || { say "ERR missing $DIR/$f"; exit 11; }
done

G_XBL=$(md5f "$DIR/xbl.elf")
G_ABL=$(md5f "$DIR/abl.elf")
G_TOK=$(md5f "$DIR/unlock.bin")
say "md5 xbl=$G_XBL abl=$G_ABL token=$G_TOK"
[ "$G_XBL" = "$EXP_XBL" ] || { say "ERR xbl.elf md5 mismatch"; exit 12; }
[ "$G_ABL" = "$EXP_ABL" ] || { say "ERR abl.elf md5 mismatch"; exit 13; }
[ "$G_TOK" = "$EXP_TOK" ] || { say "ERR unlock.bin md5 mismatch"; exit 14; }

for p in xbl xblbak abl ablbak; do
  [ -e "$BY/$p" ] || { say "ERR missing partition $BY/$p"; exit 15; }
done
say "partitions found: $BY/{xbl,xblbak,abl,ablbak}"

mkdir -p "$BK"
say "backup originals to $BK"
dd if="$BY/xbl"    of="$BK/xbl_orig.img"    bs=4096 || exit 16
dd if="$BY/xblbak" of="$BK/xblbak_orig.img" bs=4096 || exit 16
dd if="$BY/abl"    of="$BK/abl_orig.img"    bs=4096 || exit 16
dd if="$BY/ablbak" of="$BK/ablbak_orig.img" bs=4096 || exit 16
sync

say "write patched xbl (xbl + xblbak)"
dd if="$DIR/xbl.elf" of="$BY/xbl"    bs=4096 || exit 17
dd if="$DIR/xbl.elf" of="$BY/xblbak" bs=4096 || exit 17
say "write patched abl (abl + ablbak)"
dd if="$DIR/abl.elf" of="$BY/abl"    bs=4096 || exit 18
dd if="$DIR/abl.elf" of="$BY/ablbak" bs=4096 || exit 18
blockdev --flushbufs "$BY/xbl" "$BY/xblbak" "$BY/abl" "$BY/ablbak" 2>/dev/null
sync

say "verify read-back"
dd if="$BY/xbl" of="$DIR/.chk_xbl" bs=2571065 count=1 2>/dev/null
dd if="$BY/abl" of="$DIR/.chk_abl" bs=110592  count=1 2>/dev/null
[ "$(md5f "$DIR/.chk_xbl")" = "$EXP_XBL" ] || { say "ERR xbl read-back mismatch"; exit 19; }
[ "$(md5f "$DIR/.chk_abl")" = "$EXP_ABL" ] || { say "ERR abl read-back mismatch"; exit 20; }
rm -f "$DIR/.chk_xbl" "$DIR/.chk_abl"

say "NOTE: unlock.bin is a fastboot-stage token; it is consumed by"
say "      'fastboot oem unlock' from RAM and never lands on flash."
say "PAYLOAD_DONE"
exit 0
