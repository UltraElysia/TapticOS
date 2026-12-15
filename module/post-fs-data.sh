#!/system/bin/sh
# TapticOS Unified：仅覆盖 /odm/firmware/0_click_P_RTP.bin 与 /odm/firmware/5_heavyClick_P_RTP.bin
# 回滚：ksud module disable taptic_os && reboot
MODDIR=${0%/*}
LOG=/data/local/tmp/taptic_os.log
exec >>"$LOG" 2>&1
echo "=== $(date) post-fs-data start"
bind_one() {
  id="$1"; SRC="$2"; DST="$3"; SIZE="$4"; SRC_SHA="$5"; DST_SHA="$6"
  echo "--- $id"
  if [ ! -f "$SRC" ]; then echo "ABORT $id src missing: $SRC"; return 0; fi
  if [ "$(stat -c %s "$SRC")" != "$SIZE" ]; then echo "ABORT $id src size mismatch"; return 0; fi
  s=$(sha256sum "$SRC" | cut -d' ' -f1)
  if [ "$s" != "$SRC_SHA" ]; then echo "ABORT $id src sha mismatch: $s"; return 0; fi
  if [ ! -f "$DST" ]; then echo "ABORT $id dst missing: $DST"; return 0; fi
  d=$(sha256sum "$DST" | cut -d' ' -f1)
  echo "$id dst sha256 before=$d"
  if [ "$d" = "$SRC_SHA" ]; then echo "$id already overridden, skip"; return 0; fi
  if [ "$d" != "$DST_SHA" ]; then echo "ABORT $id dst unexpected sha: $d"; return 0; fi
  chown 0:0 "$SRC"; chmod 0644 "$SRC"; chcon --reference="$DST" "$SRC"
  echo "$id src: $(ls -lZ "$SRC" 2>/dev/null)"
  mount --bind "$SRC" "$DST"; rc=$?
  echo "$id mount --bind rc=$rc"
  if [ "$rc" != "0" ]; then echo "RESULT $id FAIL mount rc=$rc — fallback to stock (no retry)"; return 0; fi
  a=$(sha256sum "$DST" | cut -d' ' -f1)
  echo "$id dst sha256 after=$a"
  if [ "$a" = "$SRC_SHA" ]; then echo "RESULT $id OK override visible in init mount namespace"; else echo "RESULT $id FAIL after=$a — fallback to stock (no retry)"; fi
  grep "$(basename "$DST")" /proc/1/mountinfo | head -1
  return 0
}
bind_one click0 "$MODDIR/files/0_click_P_RTP.bin" /odm/firmware/0_click_P_RTP.bin 312 58e3b13e4678226607ce058eb526f160ed45da0e4072c5b86efebced4e37a4e3 da5b69e2577e93fa06a93c220cab35ceb71d57bc3bd653ed4118a527f18e3cae
bind_one heavy5 "$MODDIR/files/5_heavyClick_P_RTP.bin" /odm/firmware/5_heavyClick_P_RTP.bin 324 554b8dfb291271401ddedab8f766e6a069edb1780eb65873d37d506c55957454 0f09917e1c64f4693a1f12a7af1f0046e998c191412ec3aeb6732a21e38416f7
exit 0
