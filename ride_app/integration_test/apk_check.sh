#!/bin/bash
# Installs the finished APKs on a clean phone, opens each and signs up by touch.
mkdir -p shots
adb emu geo fix 44.3661 33.3152
digits=$(date +%s | tail -c 8)
tap() { adb shell input tap "$1" "$2"; sleep 1; }
write() { tap 540 "$1"; adb shell input text "$2"; sleep 1; adb shell input keyevent 4; sleep 1; }
pic() { adb exec-out screencap -p > "shots/$1.png"; }
for app in rider driver; do
  adb install -g "apk/app-$app-release.apk" || exit 1
  adb logcat -c
  adb shell am start -W -n com.ahmadtaxi.$app/com.ahmadtaxi.MainActivity
  sleep 15; adb shell getprop ro.product.cpu.abilist; pic $app-1-open
  tap 540 1388; pic $app-2-signup
  if [ $app = rider ]; then
    write 857 Testing; write 1041 "0772$digits"; write 1223 secret12
    pic $app-3-filled
    tap 540 1421; sleep 14; pic $app-4-inside
  fi
  adb logcat -d | grep -E "AndroidRuntime|flutter|DEBUG  " | head -60 | tee shots/$app-errors.txt
  adb shell pidof com.ahmadtaxi.$app || { echo "$app is not running"; exit 1; }
done
# checked against the all-processor build
