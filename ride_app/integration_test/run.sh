#!/bin/bash
# Runs one app's full-ride test on the connected Android emulator.
# Usage: run.sh rider|driver [host of the local Firebase; empty = the real one]
if [ "$1" = both ]; then # one after the other, so they don't take each other's rides
  "$0" rider "$2" && "$0" driver "$2"
  exit
fi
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
python3 integration_test/pictures.py &
pics=$!
timeout 900 flutter test integration_test/${app}_test.dart --flavor $app \
  --dart-define=EMULATOR=$2
code=$?
kill $loop $pics
exit $code
