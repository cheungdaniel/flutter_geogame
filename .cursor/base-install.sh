#!/usr/bin/env bash
# Toolchain for flutter_geogame: Flutter 1.9.1+hotfix.2 (pinned by .metadata),
# JDK 8 (required by Gradle 4.10 / Android Gradle Plugin 3.3), and Android SDK 28.
set -euo pipefail
[ ! -d '/agent/repos/flutter_geogame' ] || cd '/agent/repos/flutter_geogame' || exit $?
export DEBIAN_FRONTEND=noninteractive

if ! dpkg -s openjdk-8-jdk >/dev/null 2>&1 || ! dpkg -s libglu1-mesa >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends openjdk-8-jdk libglu1-mesa curl unzip ca-certificates git xz-utils
fi

if [ ! -x /opt/flutter/bin/flutter ]; then
  curl -fL --retry 3 -o /tmp/flutter-sdk.tar.xz \
    https://storage.googleapis.com/flutter_infra/releases/stable/linux/flutter_linux_v1.9.1+hotfix.2-stable.tar.xz
  sudo tar -C /opt -xf /tmp/flutter-sdk.tar.xz
  sudo chown -R "$(id -u):$(id -g)" /opt/flutter
  rm -f /tmp/flutter-sdk.tar.xz
fi

sudo ln -sfn /opt/flutter/bin/flutter /usr/local/bin/flutter
sudo ln -sfn /opt/flutter/bin/dart /usr/local/bin/dart
sudo ln -sfn /usr/lib/jvm/java-8-openjdk-amd64/bin/java /usr/local/bin/java
sudo ln -sfn /usr/lib/jvm/java-8-openjdk-amd64/bin/javac /usr/local/bin/javac

if [ ! -x /opt/android-sdk/platform-tools/adb ]; then
  sudo mkdir -p /opt/android-sdk
  curl -fL --retry 3 -o /tmp/android-cmdtools.zip \
    https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  rm -rf /tmp/android-cmdtools
  unzip -q /tmp/android-cmdtools.zip -d /tmp/android-cmdtools
  sudo mkdir -p /opt/android-sdk/cmdline-tools
  sudo rm -rf /opt/android-sdk/cmdline-tools/latest
  sudo mv /tmp/android-cmdtools/cmdline-tools /opt/android-sdk/cmdline-tools/latest
  sudo chown -R "$(id -u):$(id -g)" /opt/android-sdk
  rm -rf /tmp/android-cmdtools /tmp/android-cmdtools.zip
  export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
  yes | /opt/android-sdk/cmdline-tools/latest/bin/sdkmanager --sdk_root=/opt/android-sdk --licenses >/tmp/android-licenses.log || true
  /opt/android-sdk/cmdline-tools/latest/bin/sdkmanager --sdk_root=/opt/android-sdk \
    "platform-tools" \
    "platforms;android-28" \
    "build-tools;28.0.3" \
    "emulator" \
    "system-images;android-28;google_apis;x86_64"
fi

sudo ln -sfn /opt/android-sdk/platform-tools/adb /usr/local/bin/adb
sudo ln -sfn /opt/android-sdk/emulator/emulator /usr/local/bin/emulator

sudo tee /etc/profile.d/geogame-dev.sh >/dev/null << 'EOF'
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export ANDROID_HOME=/opt/android-sdk
export ANDROID_SDK_ROOT=/opt/android-sdk
export PATH="$JAVA_HOME/bin:/opt/flutter/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${ANDROID_HOME}/emulator:$PATH"
EOF

# Mapbox 7.3.0 depends on relinker 1.3.1, which JCenter no longer serves.
mkdir -p "$HOME/.gradle"
cat > "$HOME/.gradle/init.gradle" << 'EOF'
allprojects {
    repositories {
        google()
        mavenCentral()
    }
    configurations.all {
        resolutionStrategy.eachDependency { details ->
            if (details.requested.group == 'com.getkeepsafe.relinker'
                && details.requested.name == 'relinker'
                && details.requested.version == '1.3.1') {
                details.useVersion '1.4.5'
                details.because 'relinker 1.3.1 is no longer on JCenter; 1.4.5 keeps the package Mapbox calls'
            }
        }
    }
}
EOF

/opt/flutter/bin/flutter config --no-analytics >/dev/null
/opt/flutter/bin/flutter config --android-sdk /opt/android-sdk
echo "base-install ok: $(/opt/flutter/bin/flutter --version | head -n 1)"
