# РОНИН: долина — сборка APK (Panelka Games)

Папка `www/` — сама игра (index.html + models.js + world.js).
Папка `assets/` — иконка игры и заставка студии.
Остальное — обёртка Capacitor, которая превращает игру в приложение для Android на весь экран.

## Вариант 1. Через GitHub (рекомендуется)
В проект уже добавлен файл `.github/workflows/build-apk.yml`: GitHub сам соберёт APK на своих серверах.

1. Создайте на GitHub новый репозиторий (можно приватный).
2. Загрузите в него **всё содержимое этой папки** (включая скрытую папку `.github`). Проще всего через терминал:
```
git init
git add .
git commit -m "РОНИН: долина"
git branch -M main
git remote add origin https://github.com/ВАШ_ЛОГИН/ВАШ_РЕПОЗИТОРИЙ.git
git push -u origin main
```
   (Через сайт: Add file → Upload files; папку `.github` при перетаскивании нужно добавить тоже, иначе сборка не запустится.)
3. Откройте вкладку **Actions** в репозитории: сборка «Build APK» запустится сама после загрузки (или нажмите Run workflow). Займёт 5–10 минут.
4. Когда появится зелёная галочка, откройте запуск и внизу в разделе **Artifacts** скачайте `ronin-dolina-apk` (внутри `app-debug.apk`). Установите на телефон.
5. Хотите APK прямо в разделе Releases: создайте тег `v1.0` (`git tag v1.0 && git push origin v1.0`), и APK появится там для скачивания по ссылке.

Обновить игру: замените файлы в `www/` и сделайте новый `git push`, APK соберётся заново.


## Вариант 2. На своём компьютере
### Что нужно установить (один раз)
1. **Node.js 18 или новее** — https://nodejs.org
2. **JDK 17** — например, Temurin 17.
3. **Android Studio** — https://developer.android.com/studio. Откройте её один раз и установите Android SDK (она предложит сама). Задайте переменную `ANDROID_HOME` (путь к SDK) и убедитесь, что `java -version` показывает 17.

## Сборка (Mac / Linux, или Windows через Git Bash)
```
cd apk
./build.sh
```
Готовый файл: `android/app/build/outputs/apk/debug/app-debug.apk`. Скопируйте его на телефон и установите (разрешите установку из неизвестных источников).

## Сборка вручную (если скрипт не запускается, например в Windows)
```
npm install
npx cap add android
npx capacitor-assets generate --android --assetPath assets
```
Дальше вручную:
1. В `android/app/src/main/AndroidManifest.xml` в тег `<activity` добавьте `android:screenOrientation="sensorLandscape"`.
2. Файл `native/MainActivity.java` скопируйте поверх `android/app/src/main/java/com/panelkagames/ronin/MainActivity.java` (полный экран без кнопок навигации).
3. Затем:
```
npx cap sync android
cd android
gradlew.bat assembleDebug
```

## Через Android Studio
`npx cap open android` → меню Build → Build Bundle(s) / APK(s) → Build APK(s).

## Для публикации в Google Play
Нужен подписанный файл. В Android Studio: Build → Generate Signed Bundle / APK → создайте ключ (храните его!) → выберите AAB для Play или APK для прямой раздачи. Идентификатор приложения: `com.panelkagames.ronin` (меняется в `capacitor.config.json` и в пути к MainActivity).

## Обновление игры
Замените файлы в `www/` на новые версии (index.html, models.js, world.js), затем `npx cap sync android` и новая сборка.

## Примечания
- Прогресс сохраняется внутри приложения (localStorage). При удалении приложения он пропадает.
- Снимок в режиме фото открывает меню «Поделиться» Android (в браузере Claude он сохраняется как файл).
- Вырез камеры (notch): при желании добавьте в `android/app/src/main/res/values/styles.xml` в тему приложения строку `<item name="android:windowLayoutInDisplayCutoutMode">shortEdges</item>`.

---

## Подписанный релиз (для установки и Google Play)

Без ключа GitHub соберёт тестовый `app-debug.apk`. С ключом — подписанные `app-release.apk` и `app-release.aab` (AAB нужен для Google Play).

**1. Создайте ключ один раз** (на компьютере с Java):

    ./make-keystore.sh

Скрипт спросит пароль и создаст `ronin-release.keystore` и `keystore.b64.txt`. Алиас ключа: `ronin`.

**2. СОХРАНИТЕ `ronin-release.keystore` и пароль** в надёжном месте (облако, флешка). Потеряете — обновить приложение в Google Play будет нельзя. В репозиторий их не загружайте (.gitignore уже защищает).

**3. В репозитории GitHub:** Settings → Secrets and variables → Actions → New repository secret. Добавьте 4 секрета:

| Имя | Значение |
|---|---|
| `KEYSTORE_BASE64` | всё содержимое файла `keystore.b64.txt` |
| `KEYSTORE_PASSWORD` | пароль хранилища |
| `KEY_ALIAS` | `ronin` |
| `KEY_PASSWORD` | пароль ключа (тот же, если не вводили отдельный) |

**4.** Сделайте push или запустите Actions → Build APK → Run workflow. Файлы появятся в Artifacts, а при теге `v1.0.0` — ещё и в Releases.
