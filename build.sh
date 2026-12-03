#!/bin/sh
# Builds "Chojema OptHan.app" (Apple silicon and Intel) and a zip for release into ./build.
set -eu
cd "$(dirname "$0")"

VERSION=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)
APP="build/Chojema OptHan.app"

mkdir -p .build
swiftc Sources/ChojemaOptHan/RightOptionTracker.swift Tests/main.swift -o .build/check
.build/check

for ARCH in arm64 x86_64; do
    swift build -c release --triple "$ARCH-apple-macosx13.0" --scratch-path ".build/$ARCH"
done

rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
lipo -create -output "$APP/Contents/MacOS/ChojemaOptHan" \
    .build/arm64/release/ChojemaOptHan .build/x86_64/release/ChojemaOptHan
cp Resources/Info.plist "$APP/Contents/"
cp -R Resources/AppIcon.icns Resources/*.lproj "$APP/Contents/Resources/"
codesign --force --sign - "$APP"
ditto -c -k --keepParent "$APP" "build/ChojemaOptHan-$VERSION.zip"
echo "build/ChojemaOptHan-$VERSION.zip"
