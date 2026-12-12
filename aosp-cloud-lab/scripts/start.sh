#!/usr/bin/env bash
set -Eeuo pipefail

SDK_ROOT="${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}"
AVD="AOSP_API_34"
LOG_DIR="$HOME/aosp-cloud-lab-logs"
mkdir -p "$LOG_DIR"

EMULATOR="$SDK_ROOT/emulator/emulator"
ADB="$SDK_ROOT/platform-tools/adb"

if [[ ! -x "$EMULATOR" || ! -x "$ADB" ]]; then
  echo "Android SDK is not installed. Run: bash aosp-cloud-lab/scripts/install.sh" >&2
  exit 1
fi
if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
  echo "No read/write access to /dev/kvm; refusing slow or unsupported launch." >&2
  exit 1
fi

if pgrep -f 'Xvfb :1' >/dev/null; then
  echo "Xvfb :1 is already running."
else
  Xvfb :1 -screen 0 1080x1920x24 -ac +extension GLX +render -noreset \
    >"$LOG_DIR/xvfb.log" 2>&1 &
fi
sleep 2

if pgrep -f 'x11vnc.*5900' >/dev/null; then
  echo "x11vnc already running."
else
  x11vnc -display :1 -forever -shared -nopw -localhost -rfbport 5900 \
    >"$LOG_DIR/x11vnc.log" 2>&1 &
fi

if pgrep -f 'websockify.*6080' >/dev/null; then
  echo "websockify already running."
else
  websockify --web=/usr/share/novnc/ 6080 localhost:5900 \
    >"$LOG_DIR/websockify.log" 2>&1 &
fi

sleep 2
if pgrep -f 'emulator.*AOSP_API_34' >/dev/null; then
  echo "AOSP_API_34 emulator already appears to be running."
else
  DISPLAY=:1 "$EMULATOR" -avd "$AVD" -accel on \
    -gpu swiftshader_indirect -no-audio -no-boot-anim \
    -no-snapshot -cores 2 -memory 2048 \
    >"$LOG_DIR/emulator.log" 2>&1 &
fi

echo
echo "Services started."
echo "Open Codespaces Ports tab and open port 6080."
echo "Keep port 6080 Visibility = Private."
echo "noVNC page: /vnc.html?autoconnect=true&resize=remote"
echo "Logs: $LOG_DIR"
echo "ADB: $ADB devices"
