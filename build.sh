#!/usr/bin/env bash
# Сборка APK игры «РОНИН: долина». Запускать из этой папки.
set -e
echo "==> 1/6 Установка зависимостей"
npm install
echo "==> 2/6 Создание Android-проекта"
[ -d android ] || npx cap add android
echo "==> 3/6 Иконки и заставка"
npx capacitor-assets generate --android --assetPath assets
echo "==> 4/6 Полный экран и альбомная ориентация"
MAN=android/app/src/main/AndroidManifest.xml
grep -q sensorLandscape "$MAN" || sed -i '0,/<activity/s//<activity android:screenOrientation="sensorLandscape"/' "$MAN"
cp native/MainActivity.java android/app/src/main/java/com/panelkagames/ronin/MainActivity.java
echo "==> 5/6 Копирование игры"
npx cap sync android
cd android
if [ -n "$KEYSTORE_FILE" ] && [ -f "$KEYSTORE_FILE" ]; then
  echo "==> 6/6 Сборка ПОДПИСАННОГО релиза (APK и AAB)"
  python3 ../native/sign_patch.py app/build.gradle
  ./gradlew assembleRelease bundleRelease
  echo
  echo "ГОТОВО (подписано вашим ключом):"
  echo "  APK: android/app/build/outputs/apk/release/app-release.apk"
  echo "  AAB для Google Play: android/app/build/outputs/bundle/release/app-release.aab"
else
  echo "==> 6/6 Сборка тестового APK (ключ подписи не задан)"
  ./gradlew assembleDebug
  echo
  echo "ГОТОВО: android/app/build/outputs/apk/debug/app-debug.apk"
fi
