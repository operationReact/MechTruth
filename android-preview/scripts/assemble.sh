#!/usr/bin/env bash
set -euo pipefail
# The offline Java-only preview uses platform SDK tools, not Gradle/Maven dependencies.
APP=android-preview/app/src/main
SDK="${ANDROID_HOME:?Android SDK required}"
BT="$SDK/build-tools/35.0.0"
JAR="$SDK/platforms/android-35/android.jar"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/classes" "$work/dex" dist
python - "$APP/AndroidManifest.xml" "$work/AndroidManifest.xml" <<'PY'
import sys,xml.etree.ElementTree as E
ns='http://schemas.android.com/apk/res/android'
E.register_namespace('android',ns)
t=E.parse(sys.argv[1]); root=t.getroot()
root.set('package','in.mechtruth.preview')
root.find('application').set('{'+ns+'}debuggable','true')
t.write(sys.argv[2],encoding='utf-8',xml_declaration=True)
PY
"$BT/aapt2" compile --dir "$APP/res" -o "$work/res.zip"
"$BT/aapt2" link -I "$JAR" --manifest "$work/AndroidManifest.xml" --min-sdk-version 26 --target-sdk-version 34 --version-code 2 --version-name 0.1.1-mock -A "$APP/assets" -R "$work/res.zip" --auto-add-overlay -o "$work/unsigned.apk"
mapfile -d '' javafiles < <(find "$APP/java" -name '*.java' -print0)
javac -source 8 -target 8 -classpath "$JAR" -d "$work/classes" "${javafiles[@]}"
mapfile -d '' classfiles < <(find "$work/classes" -name '*.class' -print0)
"$BT/d8" --min-api 26 --lib "$JAR" --output "$work/dex" "${classfiles[@]}"
python - "$work/unsigned.apk" "$work/dex" <<'PY'
import sys
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
with ZipFile(sys.argv[1],'a',ZIP_DEFLATED) as z:
    for p in Path(sys.argv[2]).glob('*.dex'):z.write(p,p.name)
PY
"$BT/zipalign" -f 4 "$work/unsigned.apk" "$work/aligned.apk"
keytool -genkeypair -keystore "$work/debug.jks" -storepass android -keypass android -alias androiddebugkey -dname 'CN=Android Debug,O=Android,C=US' -keyalg RSA -keysize 2048 -validity 10000
"$BT/apksigner" sign --ks "$work/debug.jks" --ks-pass pass:android --key-pass pass:android --out dist/MechTruth-Mock-Preview.apk "$work/aligned.apk"
