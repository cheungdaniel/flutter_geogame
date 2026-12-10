#!/usr/bin/env bash
set -euo pipefail
[ ! -d '/agent/repos/flutter_geogame' ] || cd '/agent/repos/flutter_geogame' || exit $?

export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export ANDROID_HOME=/opt/android-sdk
export ANDROID_SDK_ROOT=/opt/android-sdk
export PATH="$JAVA_HOME/bin:/opt/flutter/bin:${ANDROID_HOME}/platform-tools:$PATH"

if [ ! -f android/app/google-services.json ]; then
  cat > android/app/google-services.json << 'EOF'
{
  "project_info": {
    "project_number": "000000000000",
    "project_id": "geogame-local",
    "storage_bucket": "geogame-local.appspot.com"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:000000000000:android:0000000000000000000000",
        "android_client_info": {
          "package_name": "com.geogame.geogame"
        }
      },
      "oauth_client": [],
      "api_key": [
        { "current_key": "local-dev-placeholder" }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": []
        }
      }
    }
  ],
  "configuration_version": "1"
}
EOF
fi

flutter pub get
echo "install ok"
