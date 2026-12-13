#!/usr/bin/env bash
# Создаёт ключ подписи для приложения. Запустите ОДИН раз и сохраните файл ronin-release.keystore и пароли в надёжном месте:
# потеряете ключ — не сможете обновлять приложение в Google Play.
set -e
keytool -genkeypair -v -keystore ronin-release.keystore -alias ronin -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Panelka Games, O=Panelka Games, C=RU"
# base64 для секрета GitHub (работает и на Mac, и на Linux)
python3 -c "import base64;print(base64.b64encode(open('ronin-release.keystore','rb').read()).decode())" > keystore.b64.txt
echo
echo "Готово. Файлы: ronin-release.keystore (сам ключ) и keystore.b64.txt (его текст для GitHub Secrets)."
echo "Алиас ключа: ronin. Пароль — тот, что вы только что ввели."
echo "НЕ загружайте эти файлы в репозиторий."
