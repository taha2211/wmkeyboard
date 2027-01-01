#!/usr/bin/env bash
set -euo pipefail

# Environment setup script for WM Keyboard (JDK 17+ and Android SDK with compileSdk 37)
UA="Mozilla/5.0 (compatible; Google-Agent; +https://developers.google.com/crawling/docs/crawlers-fetchers/google-agent)"
SDK_ROOT="${ANDROID_SDK_ROOT:-$HOME/android-sdk}"
REPO_DIR="${1:-$(pwd)}"

echo "==> Checking JDK 17+..."
if command -v java >/dev/null 2>&1; then
    JAVA_VER=$(java -version 2>&1 | head -n 1)
    echo "Found Java: $JAVA_VER"
else
    echo "JDK not found; installing openjdk-17-jdk..."
    sudo apt-get update -qq
    sudo apt-get install -y -qq openjdk-17-jdk unzip curl
fi

# Ensure Java has a valid user-local truststore if system cacerts is empty
USER_CACERTS="$HOME/.android-cacerts.p12"
TRUST_OPTS=""
if [ ! -s /etc/ssl/certs/java/cacerts ] || [ "$(wc -c < /etc/ssl/certs/java/cacerts 2>/dev/null || echo 0)" -lt 1000 ]; then
    if [ ! -s "$USER_CACERTS" ] && [ -f /etc/ssl/certs/ca-certificates.crt ]; then
        echo "==> Building user-local Java truststore at $USER_CACERTS..."
        python3 - "$USER_CACERTS" << 'PYEOF'
import sys, os, tempfile, subprocess
out_store = sys.argv[1]
with open('/etc/ssl/certs/ca-certificates.crt') as f:
    pem = f.read()
certs = [c.strip() + '\n-----END CERTIFICATE-----\n' for c in pem.split('-----END CERTIFICATE-----') if '-----BEGIN CERTIFICATE-----' in c]
with tempfile.TemporaryDirectory() as td:
    for i, c in enumerate(certs):
        p = os.path.join(td, f'c{i}.pem')
        with open(p, 'w') as cf:
            cf.write(c)
        subprocess.run(
            ['keytool', '-importcert', '-noprompt', '-storetype', 'PKCS12',
             '-keystore', out_store, '-storepass', 'changeit',
             '-alias', f'ca-{i}', '-file', p],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )
print(f"Imported {len(certs)} CA certs into {out_store}")
PYEOF
    fi
    if [ -s "$USER_CACERTS" ]; then
        TRUST_OPTS="-Djavax.net.ssl.trustStore=$USER_CACERTS -Djavax.net.ssl.trustStorePassword=changeit -Djavax.net.ssl.trustStoreType=PKCS12"
    fi
fi

echo "==> Setting up Android SDK at $SDK_ROOT..."
mkdir -p "$SDK_ROOT/cmdline-tools"

if [ ! -x "$SDK_ROOT/cmdline-tools/latest/bin/sdkmanager" ]; then
    CMDLINE_ZIP="/tmp/cmdline-tools.zip"
    CMDLINE_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
    echo "Downloading Android cmdline-tools..."
    curl -fsSL -A "$UA" -o "$CMDLINE_ZIP" "$CMDLINE_URL"
    rm -rf /tmp/cmdline-extract "$SDK_ROOT/cmdline-tools/latest"
    unzip -q "$CMDLINE_ZIP" -d /tmp/cmdline-extract
    mv /tmp/cmdline-extract/cmdline-tools "$SDK_ROOT/cmdline-tools/latest"
    rm -rf /tmp/cmdline-extract "$CMDLINE_ZIP"
fi

export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="$SDK_ROOT"
export PATH="$SDK_ROOT/cmdline-tools/latest/bin:$SDK_ROOT/platform-tools:$PATH"
export JAVA_OPTS="${JAVA_OPTS:-} $TRUST_OPTS"

echo "==> Accepting Android SDK licenses..."
yes | sdkmanager --sdk_root="$SDK_ROOT" --licenses >/dev/null 2>&1 || true

echo "==> Installing platform-tools, build-tools 37.0.0, and platforms;android-37.0..."
sdkmanager --sdk_root="$SDK_ROOT" --install \
    "platform-tools" \
    "platforms;android-37.0" \
    "build-tools;37.0.0"

if [ -d "$REPO_DIR" ] && [ -f "$REPO_DIR/settings.gradle.kts" ]; then
    echo "sdk.dir=$SDK_ROOT" > "$REPO_DIR/local.properties"
    echo "==> Wrote $REPO_DIR/local.properties"
fi

echo "==> Environment setup complete!"
echo "ANDROID_HOME=$ANDROID_HOME"
java -version
