#!/bin/bash

# Generate Android Keystore Script
# This script helps generate a keystore for signing Android release builds

set -e

echo "🔐 Android Keystore Generator"
echo "=============================="

# Check if keystore directory exists
KEYSTORE_DIR="android/keystore"
if [ ! -d "$KEYSTORE_DIR" ]; then
    mkdir -p "$KEYSTORE_DIR"
fi

KEYSTORE_PATH="$KEYSTORE_DIR/student-release-key.jks"

if [ -f "$KEYSTORE_PATH" ]; then
    echo "⚠️  Keystore already exists at $KEYSTORE_PATH"
    read -p "Do you want to replace it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Keeping existing keystore."
        exit 0
    fi
fi

echo "Creating Android keystore..."
echo "Please provide the following information:"

read -p "Key alias (default: student-app-key): " KEY_ALIAS
KEY_ALIAS=${KEY_ALIAS:-student-app-key}

read -s -p "Keystore password: " KEYSTORE_PASSWORD
echo
read -s -p "Key password: " KEY_PASSWORD
echo

echo "Generating keystore..."
keytool -genkey -v \
    -keystore "$KEYSTORE_PATH" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass "$KEYSTORE_PASSWORD" \
    -keypass "$KEY_PASSWORD"

echo ""
echo "✅ Keystore generated successfully!"
echo "📍 Location: $KEYSTORE_PATH"
echo ""
echo "🔧 Now updating key.properties file..."

# Update key.properties
cat > android/key.properties << EOF
storePassword=$KEYSTORE_PASSWORD
keyPassword=$KEY_PASSWORD
keyAlias=$KEY_ALIAS
storeFile=../keystore/student-release-key.jks
EOF

echo "✅ key.properties updated!"
echo ""
echo "⚠️  SECURITY WARNING:"
echo "1. Never commit key.properties or .jks files to version control"
echo "2. Keep your keystore and passwords secure"
echo "3. Make backups of your keystore file"
echo ""
echo "🚀 You can now build release APKs using: ./scripts/build_release.sh"