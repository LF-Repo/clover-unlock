#!/system/bin/sh
# root.sh — 内核 modprobe 以 uid 0 执行，环境是极简 PATH，
# 必须先自补 PATH（toybox 工具在 /system/bin）。
export PATH=/system/bin:/system/xbin:/sbin:$PATH
LOG=/data/local/tmp/ar/root_sh.log
AR=/data/local/tmp/ar
SYS=/system/xbin
{
echo "=== root.sh $(date) ==="
id
getenforce
cat /proc/sys/kernel/modprobe
echo "--- remount ---"
mount -o remount,rw /system && echo REMOUNT_SYSTEM_OK || echo REMOUNT_SYSTEM_FAIL
INSTALL=FAIL
if [ -d "$SYS" ] && [ -w "$SYS" ]; then
  cp $AR/supersu/daemonsu $SYS/daemonsu
  cp $AR/supersu/daemonsu $SYS/su
  cp $AR/supersu/sukernel $SYS/sukernel
  cp $AR/supersu/supolicy_wrapped $SYS/supolicy_wrapped
  cp $AR/supersu/libsupol.so $SYS/libsupol.so
  chown 0.0 $SYS/daemonsu $SYS/su $SYS/sukernel $SYS/supolicy_wrapped
  chmod 755 $SYS/daemonsu $SYS/sukernel $SYS/supolicy_wrapped
  chmod 6755 $SYS/su
  ln -sf $SYS/su /system/bin/su
  if [ -f /system/bin/install-recovery.sh ]; then
    grep -q daemonsu /system/bin/install-recovery.sh 2>/dev/null || echo "$SYS/daemonsu --daemon &" >> /system/bin/install-recovery.sh
  fi
  $SYS/daemonsu --daemon &
  INSTALL=SYSTEM
elif mount -o remount,rw / 2>/dev/null && [ -w /sbin ]; then
  cp $AR/supersu/daemonsu /sbin/su
  chmod 4755 /sbin/su
  INSTALL=SBIN
fi
echo "INSTALL=$INSTALL"
echo "--- su self test ---"
su -c id 2>&1 || /sbin/su -c id 2>&1
echo "--- payload ---"
[ -f /data/local/tmp/cul/unlock_payload.sh ] && sh /data/local/tmp/cul/unlock_payload.sh && echo "PAYLOAD_DONE"
echo "=== root.sh end ==="
sync
} > "$LOG" 2>&1
