#!/system/bin/sh
# TapticOS V1.0：Effect0/2/4/5/7 单文件 bind；Effect1/3/6/8/9+ 原厂不动
# 回滚：ksud module disable taptic_os && reboot
MODDIR=${0%/*}
LOG=/data/local/tmp/taptic_os.log
exec >>"$LOG" 2>&1
echo "=== $(date) post-fs-data start"
bind_one() {
  id="$1"; SRC="$2"; DST="$3"; SIZE="$4"; SRC_SHA="$5"; DST_SHA="$6"
  echo "--- $id"
  if [ -f "$MODDIR/skip_$id" ]; then echo "SKIP $id (skip_$id marker) — keep stock"; return 0; fi
  if [ ! -f "$SRC" ]; then echo "ABORT $id src missing"; return 0; fi
  if [ "$(stat -c %s "$SRC")" != "$SIZE" ]; then echo "ABORT $id src size mismatch"; return 0; fi
  s=$(sha256sum "$SRC" | cut -d' ' -f1)
  if [ "$s" != "$SRC_SHA" ]; then echo "ABORT $id src sha mismatch: $s"; return 0; fi
  if [ ! -f "$DST" ]; then echo "ABORT $id dst missing"; return 0; fi
  d=$(sha256sum "$DST" | cut -d' ' -f1)
  echo "$id dst sha256 before=$d"
  if [ "$d" = "$SRC_SHA" ]; then echo "$id already overridden, skip"; return 0; fi
  if [ "$d" != "$DST_SHA" ]; then echo "ABORT $id dst unexpected sha: $d"; return 0; fi
  chown 0:0 "$SRC"; chmod 0644 "$SRC"; chcon --reference="$DST" "$SRC"
  mount --bind "$SRC" "$DST"; rc=$?
  echo "$id mount --bind rc=$rc"
  if [ "$rc" != "0" ]; then echo "RESULT $id FAIL mount rc=$rc — fallback to stock (no retry)"; return 0; fi
  a=$(sha256sum "$DST" | cut -d' ' -f1)
  echo "$id dst sha256 after=$a"
  if [ "$a" = "$SRC_SHA" ]; then echo "RESULT $id OK override visible in init mount namespace"; else echo "RESULT $id FAIL after=$a — fallback to stock (no retry)"; fi
  grep "$(basename "$DST")" /proc/1/mountinfo | head -1
  return 0
}
bind_one click0 "$MODDIR/files/0_click_P_RTP.bin" /odm/firmware/0_click_P_RTP.bin 312 1735b998b3d4aae63176b5a1b9127c0d02c806716b0e2eab91b101a3bb5703c8 da5b69e2577e93fa06a93c220cab35ceb71d57bc3bd653ed4118a527f18e3cae
bind_one tick2 "$MODDIR/files/2_tick_P_RTP.bin" /odm/firmware/2_tick_P_RTP.bin 272 094646671553b37f362b7ede2d120577a5b517f4b6cbbad06fa5f5c8408b9b04 ebf9baf75c42475cb34d7dc6cdeb07720b05fd11be2d8eaf9d9a7d37a3fc939c
bind_one pop4 "$MODDIR/files/4_pop_P_RTP.bin" /odm/firmware/4_pop_P_RTP.bin 511 eab52ca91ee37b68127a991ee5558de165835d3f99ddf96a20552fca318e62dd bb3fadef81e3407456042b63a0c0cf06782cad5164daa099dde57b1ae491b758
bind_one heavy5 "$MODDIR/files/5_heavyClick_P_RTP.bin" /odm/firmware/5_heavyClick_P_RTP.bin 324 df9e988365d0961569f010bb2423701deed57766871d073e8776ef808ca41de7 0f09917e1c64f4693a1f12a7af1f0046e998c191412ec3aeb6732a21e38416f7
bind_one kbd7 "$MODDIR/files/7_ringTone2_P_RTP.bin" /odm/firmware/7_ringTone2_P_RTP.bin 232 1b665bc5344a7f9a60b5c461e0a7f5bc227ae638af30a4a253760290ddd9c36e 461f7e42f835b025a82ae50d44689e372a2fd10744ad12720401800765d8491c
exit 0
