#!/usr/bin/env bash
set -euo pipefail

PROJECT=/home/z/my-project/android-app
BUILD=$PROJECT/build
ANDROID_HOME=/home/z/my-project/android-sdk
BT=$ANDROID_HOME/build-tools/35.0.0
PLATFORM_JAR=$ANDROID_HOME/platforms/android-34/android.jar
AAPT2=$BT/aapt2
D8=$BT/d8
ZIPALIGN=$BT/zipalign
APKSIGNER=$BT/apksigner

KEYSTORE=$PROJECT/zai-release.keystore
KEY_ALIAS=zai
KEY_PASS=zaiwebchat123
VERSION_CODE=4
VERSION_NAME=1.3
OUT_APK=/home/z/my-project/download/ZaiChat_v${VERSION_NAME}.apk
JAVAC=/home/z/my-project/jdk-21/bin/javac
KEYTOOL=/home/z/my-project/jdk-21/bin/keytool
JAR=/home/z/my-project/jdk-21/bin/jar

mkdir -p "$(dirname "$OUT_APK")"
rm -rf "$BUILD"
mkdir -p "$BUILD/compiled-res" "$BUILD/gen" "$BUILD/obj" "$BUILD/dex"

echo "==> [1/7] Compile resources"
for r in $(find "$PROJECT/res" -type f \( -name "*.xml" -o -name "*.png" \)); do
  "$AAPT2" compile --legacy "$r" -o "$BUILD/compiled-res"
done

echo "==> [2/7] Link resources"
"$AAPT2" link \
  -I "$PLATFORM_JAR" \
  --manifest "$PROJECT/AndroidManifest.xml" \
  --java "$BUILD/gen" \
  -o "$BUILD/base.apk" \
  --min-sdk-version 24 \
  --target-sdk-version 34 \
  --version-code $VERSION_CODE \
  --version-name $VERSION_NAME \
  --auto-add-overlay \
  "$BUILD"/compiled-res/*.flat

echo "==> [3/7] Compile Java"
find "$BUILD/gen" "$PROJECT/src" -name "*.java" > "$BUILD/sources.txt"
$JAVAC --release 11 -cp "$PLATFORM_JAR" -d "$BUILD/obj" @"$BUILD/sources.txt"

echo "==> [4/7] Dex"
$JAR cf "$BUILD/classes.jar" -C "$BUILD/obj" .
mkdir -p "$BUILD/dex"
$D8 --release --min-api 24 --lib "$PLATFORM_JAR" --output "$BUILD/dex" "$BUILD/classes.jar"

echo "==> [5/7] Assemble unsigned APK"
cp "$BUILD/base.apk" "$BUILD/unsigned.apk"
( cd "$BUILD" && zip -j -q unsigned.apk dex/classes.dex )

echo "==> [6/7] Zip-align"
"$ZIPALIGN" -f -p 4 "$BUILD/unsigned.apk" "$BUILD/aligned.apk"

echo "==> [7/7] Sign"
if [ ! -f "$KEYSTORE" ]; then
  $KEYTOOL -genkeypair -v \
    -keystore "$KEYSTORE" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA -keysize 2048 \
    -validity 10000 \
    -storepass "$KEY_PASS" \
    -keypass "$KEY_PASS" \
    -dname "CN=ZaiWebChat, OU=App, O=Z.ai, L=Beijing, ST=Beijing, C=CN"
fi

"$APKSIGNER" sign \
  --ks "$KEYSTORE" \
  --ks-key-alias "$KEY_ALIAS" \
  --ks-pass "pass:$KEY_PASS" \
  --key-pass "pass:$KEY_PASS" \
  --out "$OUT_APK" \
  "$BUILD/aligned.apk"

"$APKSIGNER" verify --verbose "$OUT_APK" | head -10

echo ""
echo "==> Done: $OUT_APK"
ls -lh "$OUT_APK"
