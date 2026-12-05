#!/system/bin/sh
# 重新触发 modprobe：内核 modprobe_path 仍指向 root.sh（本开机周期内有效）
export PATH=/system/bin:/system/xbin:$PATH
T=/data/local/tmp/trig
printf '\377\377\377\377' > "$T"
chmod 777 "$T"
"$T"
echo "trigger rc=$? (non-zero is fine, check root_sh.log)"
