#!/bin/bash

# Student Mobile App - Android Release Build Script
# This script builds release version for Android

set -e

# Function to increment version code in build.gradle
increment_version_code() {
    echo "📈 Incrementing version code..."
    # Get current version code
    CURRENT_VERSION=$(grep "def flutterVersionCode =" android/app/build.gradle | awk '{print $4}')
    NEW_VERSION=$((CURRENT_VERSION + 1))
    
    # Use sed to replace the version code
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS version of sed requires backup extension
        sed -i '' "s/def flutterVersionCode = $CURRENT_VERSION/def flutterVersionCode = $NEW_VERSION/" android/app/build.gradle
    else
        # Linux version of sed
        sed -i "s/def flutterVersionCode = $CURRENT_VERSION/def flutterVersionCode = $NEW_VERSION/" android/app/build.gradle
    fi
    
    echo "✅ Version code updated from $CURRENT_VERSION to $NEW_VERSION"
}

# Function to set API to live mode
set_api_to_live() {
    echo "🌐 Setting API to live mode..."
    API_CONSTANTS_FILE="lib/constants/api_constants.dart"
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS version of sed requires backup extension
        sed -i '' 's/static const bool isLive = false;/static const bool isLive = true;/' "$API_CONSTANTS_FILE"
    else
        # Linux version of sed
        sed -i 's/static const bool isLive = false;/static const bool isLive = true;/' "$API_CONSTANTS_FILE"
    fi
    
    echo "✅ API set to live mode"
}

echo "🚀 Building Student Mobile App Release Versions"
echo "================================================="

# Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: Please run this script from the root of your Flutter project"
    exit 1
fi

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean
flutter pub get

# Increment version code
increment_version_code

# Set API to live mode
set_api_to_live

# Build Android Release
echo "📱 Building Android Release..."
if [ ! -f "android/key.properties" ]; then
    echo "⚠️  Warning: android/key.properties not found. Please set up your keystore first."
    echo "Run: keytool -genkey -v -keystore android/keystore/student-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias student-app-key"
    echo "Then update android/key.properties with your keystore details."
    read -p "Do you want to continue with debug signing? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Create Android release builds
echo "Building Android APK..."
flutter build apk --release --split-per-abi

echo "Building Android App Bundle..."
flutter build appbundle --release

echo "✅ Build completed successfully!"
echo ""
echo "📦 Output files:"
echo "Android APKs: build/app/outputs/flutter-apk/"
echo "Android Bundle: build/app/outputs/bundle/release/"
echo ""
echo "📝 Next steps:"
echo "1. Test the release builds thoroughly"
echo "2. Upload the app bundle to Google Play Console"