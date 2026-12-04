# Tarot Reference

**Offline Tarot reference for Android · Автономный справочник Таро для Android**

[English](#english) | [Русский](#русский)

---

## English

Tarot Reference is a simple offline reference app for exploring Tarot cards and spreads. It is designed to keep the reference material available on the device without requiring an internet connection.

### Features

- **79 cards:** the 78 cards of the standard Tarot deck plus the Blank Card.
- **Card meanings:** upright and reversed interpretations.
- **Card illustrations:** included in the app; no remote image links are required.
- **Spreads:** browse and manage Tarot spreads, including creating your own.
- **Language switch:** Russian and English for the app interface and card meanings. Spread text remains as provided.
- **Light and dark themes.**
- **Offline-first:** no account or internet connection is needed for normal use.

### Privacy

The app is intended to work locally on the device. It does not require registration, an account, or a network connection to view the bundled reference content.

### Install

1. Download the latest Android APK from the project's **GitHub Releases** page.
2. Open the APK on your Android device.
3. If Android asks, allow installation from the app you used to open the APK.
4. Complete the installation.

Only install APK files from a source you trust.

### Build from source

The project is built with Flutter.

1. Install the Flutter SDK and the Android SDK.
2. Clone this repository:
   ```bash
   git clone <REPOSITORY_URL>
   cd <REPOSITORY_FOLDER>
   ```
3. Fetch dependencies:
   ```bash
   flutter pub get
   ```
4. Build the release APK:
   ```bash
   flutter build apk --release --dart-define=BUILD_DATE=$(date +%Y-%m-%d)
   ```
5. Find the APK at:
   `build/app/outputs/flutter-apk/app-release.apk`

The exact SDK versions may need to match the versions configured by the project.

### Project contents

The repository should contain the Flutter source code, the required card data and image assets (provided you have the right to redistribute them), Android project configuration, dependency manifests, and this README.

Generated build folders and local machine configuration files should not be committed.

### Feedback and contributions

Bug reports, corrections, and suggestions are welcome. When reporting a problem, include your Android version, app version, steps to reproduce it, and screenshots or logs where useful. Do not include private information.

### License and content rights

A license has not yet been declared for this repository. Until a license is added, do not assume that the source code or bundled card images and text may be reused, modified, or redistributed.

Before publishing the repository publicly, make sure you have permission to redistribute every included image, text, font, and other asset. Add a `LICENSE` file only after choosing a license that you have the right to apply to all relevant parts of the project. Third-party assets may require separate notices or licenses.

---

## Русский

**Tarot Reference** — простой автономный справочник по картам и раскладам Таро. Основные материалы находятся внутри приложения, поэтому для обычного использования подключение к интернету не требуется.

### Возможности

- **79 карт:** стандартная колода из 78 карт и карта «Бланка».
- **Значения карт:** трактовки прямого и перевёрнутого положения.
- **Иллюстрации:** входят в приложение; загрузка изображений из интернета не требуется.
- **Расклады:** просмотр и управление раскладами, в том числе создание собственных.
- **Переключение языка:** русский и английский для интерфейса и значений карт. Текст раскладов остаётся без перевода.
- **Светлая и тёмная темы.**
- **Автономная работа:** для обычного использования не нужны аккаунт и подключение к интернету.

### Конфиденциальность

Приложение рассчитано на локальную работу на устройстве. Для просмотра встроенных материалов не требуются регистрация, учётная запись или подключение к сети.

### Установка

1. Скачайте актуальный APK со страницы **GitHub Releases** проекта.
2. Откройте APK на Android-устройстве.
3. Если Android запросит разрешение, разрешите установку приложений из источника, с помощью которого вы открыли APK.
4. Завершите установку.

Устанавливайте APK только из источников, которым доверяете.

### Сборка из исходного кода

Проект создан с использованием Flutter.

1. Установите Flutter SDK и Android SDK.
2. Клонируйте репозиторий:
   ```bash
   git clone <URL_РЕПОЗИТОРИЯ>
   cd <ПАПКА_РЕПОЗИТОРИЯ>
   ```
3. Загрузите зависимости:
   ```bash
   flutter pub get
   ```
4. Соберите APK:
   ```bash
   flutter build apk --release --dart-define=BUILD_DATE=$(date +%Y-%m-%d)
   ```
5. Готовый файл будет находиться здесь:
   `build/app/outputs/flutter-apk/app-release.apk`

Версии SDK могут потребовать соответствия настройкам, указанным в проекте.

### Содержимое репозитория

В репозитории следует хранить исходный код Flutter, необходимые данные карт и изображения (если у вас есть право распространять их), настройки Android-проекта, файлы зависимостей и этот README.

Папки с результатами сборки и локальные настройки конкретного компьютера в репозиторий добавлять не нужно.

### Обратная связь и участие

Можно сообщать об ошибках, предлагать исправления и улучшения. В сообщении об ошибке укажите версию Android, версию приложения и шаги для воспроизведения проблемы. При необходимости приложите скриншот или журнал ошибки, предварительно удалив из него личные данные.

### Лицензия и права на материалы

Лицензия этого репозитория пока не указана. Пока файл лицензии не добавлен, не следует считать, что исходный код, изображения и тексты можно свободно использовать, изменять или распространять.

Перед открытой публикацией репозитория убедитесь, что у вас есть право распространять все включённые изображения, тексты, шрифты и прочие материалы. Добавляйте файл `LICENSE` только после выбора лицензии, которую вы вправе применить ко всем соответствующим частям проекта. Для сторонних материалов могут потребоваться отдельные уведомления и лицензии.
