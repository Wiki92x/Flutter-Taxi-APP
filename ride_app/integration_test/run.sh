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
# flutter test holds back its output, so pictures are simply taken all along.
( n=100; while true; do
    if adb shell dumpsys activity activities 2>/dev/null | grep -q "ResumedActivity.*com.ahmadtaxi"; then
      adb exec-out screencap -p > shots/$app-$n.png; n=$((n+1))
    fi
    sleep 2
  done ) &
pics=$!
flutter test integration_test/${app}_test.dart --flavor $app \
  --dart-define=EMULATOR=10.0.2.2
code=$?
kill $loop $pics
exit $code
