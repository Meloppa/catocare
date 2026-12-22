#!/bin/bash
# Run once from the project root (Git Bash). Adds internet + location permissions.
M=android/app/src/main/AndroidManifest.xml
if grep -q ACCESS_FINE_LOCATION "$M"; then echo "Already added"; exit 0; fi
sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>\n    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>\n    <application#' "$M"
grep -n "uses-permission" "$M"
