# AOSP Cloud Lab — Android 14

Изолированная лаборатория Android Emulator для Codespaces. Ничего не прошивает и не меняет на физическом TECNO POVA 5.

## Что устанавливается

- Android Emulator для Linux x86_64
- AOSP system image: Android 14 / API 34 / x86_64 (без Google APIs)
- AVD с виртуальными данными
- Xvfb + x11vnc + noVNC для просмотра экрана в браузере

> Важно: это виртуальное AOSP-устройство x86_64, а не копия MT6789/HiOS и не тестовая среда для непосредственной загрузки ядра POVA 5. Для ядра MT6789 понадобится отдельный этап подготовки точного device kernel tree и boot image.

## Требования

- Codespace Linux x86_64
- доступный и доступный на запись `/dev/kvm`
- желательно не менее 4 GB свободной RAM и 8 GB свободного диска

## Установка

Из корня репозитория:

```bash
bash aosp-cloud-lab/scripts/install.sh
```

## Запуск

```bash
bash aosp-cloud-lab/scripts/start.sh
```

После запуска открой в Codespaces вкладку **Ports**, найди порт **6080**, оставь Visibility = **Private**, затем открой forwarded address. В noVNC нажми **Connect**.

## ADB

В отдельном терминале:

```bash
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export PATH="$ANDROID_SDK_ROOT/platform-tools:$PATH"
adb devices
adb shell getprop ro.build.version.release
adb shell getprop ro.build.version.sdk
```

## Остановка

```bash
pkill -f 'emulator.*AOSP_API_34' || true
pkill -f 'x11vnc.*5900' || true
pkill -f 'websockify.*6080' || true
pkill -f 'Xvfb :1' || true
```

## Сброс виртуальных данных

Это удаляет только пользовательские данные AVD, не затрагивая репозиторий или телефон:

```bash
"$HOME/Android/Sdk/emulator/emulator" -avd AOSP_API_34 -wipe-data -no-window -no-audio
```

Останови текущий эмулятор перед сбросом.

## Ограничения

- Виртуальная разметка разделов AVD отличается от физического `super.img` телефона.
- Recovery/fastbootd зависят от типа и конфигурации образа; наличие AVD не гарантирует полный набор режимов физического устройства.
- Android Emulator использует собственное ядро виртуальной платформы. Он не эмулирует MediaTek MT6789.
- Не загружай в AVD образы разделов POVA 5: они не предназначены для x86_64 AVD.
