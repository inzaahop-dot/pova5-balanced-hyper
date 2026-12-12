#!/usr/bin/env bash
set -Eeuo pipefail

SDK_ROOT="${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}"
CMDLINE_TOOLS_VERSION="11076708"
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip"
IMAGE="system-images;android-34;default;x86_64"
AVD="AOSP_API_34"

echo "== AOSP Cloud Lab: prerequisites =="
if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "ERROR: expected x86_64, got $(uname -m)" >&2
  exit 1
fi

if [[ ! -e /dev/kvm ]]; then
  echo "ERROR: /dev/kvm is absent. This Codespace cannot use hardware-accelerated Android Emulator." >&2
  exit 1
fi
if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
  echo "ERROR: /dev/kvm exists but current user cannot read/write it." >&2
  echo "Check: id; ls -l /dev/kvm" >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "ERROR: sudo is required to install system packages." >&2
  exit 1
fi

echo "== Install desktop and Java dependencies =="
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk unzip curl wget xvfb x11vnc novnc websockify

mkdir -p "$SDK_ROOT/cmdline-tools"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "== Download Android command-line tools =="
curl -fL "$CMDLINE_TOOLS_URL" -o "$TMP_DIR/commandlinetools.zip"
unzip -q "$TMP_DIR/commandlinetools.zip" -d "$TMP_DIR"
rm -rf "$SDK_ROOT/cmdline-tools/latest"
mkdir -p "$SDK_ROOT/cmdline-tools/latest"
mv "$TMP_DIR/cmdline-tools/"* "$SDK_ROOT/cmdline-tools/latest/"

SDKMANAGER="$SDK_ROOT/cmdline-tools/latest/bin/sdkmanager"
AVDMANAGER="$SDK_ROOT/cmdline-tools/latest/bin/avdmanager"

echo "== Accept SDK licenses =="
yes | "$SDKMANAGER" --sdk_root="$SDK_ROOT" --licenses >/dev/null || true

echo "== Install emulator and AOSP Android 14 image =="
"$SDKMANAGER" --sdk_root="$SDK_ROOT" --install \
  "platform-tools" \
  "emulator" \
  "$IMAGE"

echo "== Create AVD =="
if "$AVDMANAGER" list avd | grep -q "Name: $AVD"; then
  echo "AVD $AVD already exists; keeping it."
else
  printf 'no\n' | "$AVDMANAGER" create avd \
    --name "$AVD" \
    --package "$IMAGE" \
    --force
fi

AVD_CONFIG="$HOME/.android/avd/$AVD.avd/config.ini"
if [[ -f "$AVD_CONFIG" ]]; then
  cat >> "$AVD_CONFIG" <<'EOF'
hw.ramSize=2048
hw.cpu.ncore=2
hw.lcd.width=1080
hw.lcd.height=1920
hw.lcd.density=420
showDeviceFrame=no
EOF
fi

echo
echo "INSTALL COMPLETE"
echo "SDK: $SDK_ROOT"
echo "AVD: $AVD"
echo "Next: bash aosp-cloud-lab/scripts/start.sh"
