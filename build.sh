#!/bin/bash
# Builds ToothBravery.apk without Gradle, using the Android SDK tools directly.
set -euo pipefail
cd "$(dirname "$0")"

export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@17}"
export PATH="$JAVA_HOME/bin:$PATH"
SDK="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
BT="$SDK/build-tools/35.0.0"
JAR="$SDK/platforms/android-35/android.jar"
OUT=build
APK=ToothBravery.apk
KS=toothbravery-release.keystore   # KEEP THIS FILE: updates must be signed with the same key

rm -rf "$OUT" && mkdir -p "$OUT/gen" "$OUT/classes" "$OUT/dex"

"$BT/aapt2" compile --dir res -o "$OUT/res.zip"
"$BT/aapt2" link -I "$JAR" --manifest AndroidManifest.xml -A assets \
  --min-sdk-version 26 --target-sdk-version 35 --version-code 2 --version-name 1.1 \
  --java "$OUT/gen" -o "$OUT/unsigned.apk" "$OUT/res.zip"

javac --release 11 -classpath "$JAR" -d "$OUT/classes" $(find src "$OUT/gen" -name '*.java')
"$BT/d8" --release --lib "$JAR" --min-api 26 --output "$OUT/dex" $(find "$OUT/classes" -name '*.class')
(cd "$OUT/dex" && zip -q ../unsigned.apk classes.dex)

"$BT/zipalign" -f -p 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"

# Signing password lives in signing.env, which is NOT in git. A fresh clone makes its own
# keystore + random password on first build (that APK can't update one signed with another key).
if [ ! -f signing.env ]; then
  if [ -f "$KS" ]; then echo "signing.env is missing for the existing $KS" >&2; exit 1; fi
  printf 'KS_PASS=%s\n' "$(openssl rand -hex 16)" > signing.env
  chmod 600 signing.env
fi
set -a; source signing.env; set +a

if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -alias toothbravery -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$KS_PASS" -keypass "$KS_PASS" -dname "CN=Tooth Bravery, O=Family"
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass env:KS_PASS --key-pass env:KS_PASS \
  --out "$APK" "$OUT/aligned.apk"
"$BT/apksigner" verify "$APK"
echo "Built: $(pwd)/$APK ($(du -h "$APK" | cut -f1))"
