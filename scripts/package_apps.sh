#!/bin/zsh
# Run on Apple Silicon with an Xcode toolchain that includes Intel Swift support.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
zsh "$ROOT/scripts/build_apps.sh"
OUT="$ROOT/build"
SENDER="$OUT/Afterscreen.app"
RECEIVER="$OUT/Afterscreen Receiver.app"
check_arch() {
    lipo -archs "$1" | tr ' ' '\n' | grep -Fx "$2" >/dev/null
}
check_arch "$SENDER/Contents/MacOS/Afterscreen" arm64
check_arch "$RECEIVER/Contents/MacOS/Afterscreen Receiver" x86_64
check_arch "$RECEIVER/Contents/MacOS/Afterscreen Receiver" arm64
check_arch "$RECEIVER/Contents/Frameworks/libswift_Concurrency.dylib" x86_64
xcrun vtool -arch x86_64 -show-build "$RECEIVER/Contents/MacOS/Afterscreen Receiver" |
    awk '$1 == "minos" && $2 == "10.15" { found = 1 } END { exit !found }'
ditto -c -k --keepParent "$SENDER" "$OUT/Afterscreen-MacBook-Pro-Sender.zip"
ditto -c -k --keepParent "$RECEIVER" "$OUT/Afterscreen-Catalina-iMac-Receiver.zip"
print "  $OUT/Afterscreen-MacBook-Pro-Sender.zip"
print "  $OUT/Afterscreen-Catalina-iMac-Receiver.zip"
