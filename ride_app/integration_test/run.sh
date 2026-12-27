#!/bin/bash
# Runs one app's full-ride test on the connected Android emulator.
# Usage: run.sh rider|driver
app=$1
mkdir -p shots
adb emu geo fix 44.3661 33.3152
( while true; do
    for p in ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION POST_NOTIFICATIONS; do
      adb shell pm grant com.ahmadtaxi.$app android.permission.$p >/dev/null 2>&1
    done
    adb emu geo fix 44.3661 33.3152 >/dev/null 2>&1
    sleep 2
  done ) &
loop=$!
flutter test integration_test/${app}_test.dart --flavor $app \
  --dart-define=EMULATOR=10.0.2.2 2>&1 | while IFS= read -r row; do
    echo "$row"
    case "$row" in *"SHOT "*) adb exec-out screencap -p > "shots/${row##*SHOT }.png" ;; esac
  done
code=${PIPESTATUS[0]}
kill $loop
exit $code
