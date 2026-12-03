#!/bin/bash
set -e

# Sony Hub — One-Command Installer
APP_NAME="Sony Hub"
INSTALL_PATH="/Applications/$APP_NAME.app"
REPO="gst537/SonyHub"

echo "🎧 Setting up $APP_NAME for macOS..."

# Check if running inside local source repo with Xcode available
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
CAN_BUILD_LOCAL=false
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/Client/macos/SonyHeadphonesClient.xcodeproj/project.pbxproj" ] && command -v xcodebuild >/dev/null 2>&1; then
    CAN_BUILD_LOCAL=true
fi

# Mode 1: Local Source Build if inside the clone and requested/default
if [ "$CAN_BUILD_LOCAL" = true ] && [ "$1" != "--binary-only" ]; then
    echo "🔨 Building $APP_NAME from local source (Release configuration)..."
    cd "$SCRIPT_DIR"
    rm -rf "$SCRIPT_DIR/build"
    mkdir -p "$SCRIPT_DIR/build"
    touch "$SCRIPT_DIR/build/.metadata_never_index"

    xcodebuild -project Client/macos/SonyHeadphonesClient.xcodeproj \
               -scheme SonyHeadphonesClient \
               -configuration Release \
               CONFIGURATION_BUILD_DIR="$SCRIPT_DIR/build/Release" \
               build -quiet

    echo "📦 Packaging $APP_NAME.app..."
    rm -rf "$SCRIPT_DIR/build/Release/$APP_NAME.app"
    mv "$SCRIPT_DIR/build/Release/SonyHeadphonesClient.app" "$SCRIPT_DIR/build/Release/$APP_NAME.app"
    codesign --force --deep --sign - "$SCRIPT_DIR/build/Release/$APP_NAME.app" >/dev/null 2>&1

    echo "🚀 Installing to $INSTALL_PATH..."
    killall "SonyHeadphonesClient" 2>/dev/null || true
    killall "SonyBridge" 2>/dev/null || true
    killall "XM6 Hub" 2>/dev/null || true
    killall "$APP_NAME" 2>/dev/null || true
    sleep 0.5
    rm -rf "$INSTALL_PATH"
    rm -rf "/Applications/SonyBridge.app" 2>/dev/null || true
    rm -rf "/Applications/XM6 Hub.app" 2>/dev/null || true
    rm -rf "/Applications/SonyHeadphonesClient.app" 2>/dev/null || true
    cp -R "$SCRIPT_DIR/build/Release/$APP_NAME.app" "/Applications/"
    xattr -cr "$INSTALL_PATH"
    rm -rf "$SCRIPT_DIR/build"

    echo "✅ $APP_NAME successfully installed to /Applications!"
    echo "✨ Launching $APP_NAME..."
    open "$INSTALL_PATH"
    exit 0
fi

# Mode 2: Download latest pre-built Release archive (for curl | bash or users without Xcode)
echo "🌐 Fetching latest pre-built release from GitHub ($REPO)..."
LATEST_TAG=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" 2>/dev/null | awk -F/ '{print $NF}' || true)
LATEST_URL=""
if [ -n "$LATEST_TAG" ] && [ "$LATEST_TAG" != "latest" ]; then
    ZIP_PATH=$(curl -fsSL "https://github.com/$REPO/releases/expanded_assets/$LATEST_TAG" 2>/dev/null | grep -o "/$REPO/releases/download/[^\"]*\.zip" | head -n 1 || true)
    if [ -n "$ZIP_PATH" ]; then
        LATEST_URL="https://github.com$ZIP_PATH"
    fi
fi
if [ -z "$LATEST_URL" ]; then
    LATEST_URL=$(curl -s "https://api.github.com/repos/$REPO/releases/latest" | grep "browser_download_url.*zip" | cut -d '"' -f 4 | head -n 1 || true)
fi

if [ -n "$LATEST_URL" ]; then
    TMP_DIR=$(mktemp -d)
    echo "⬇️  Downloading $LATEST_URL..."
    if curl --http1.1 -fsSL --retry 2 "$LATEST_URL" -o "$TMP_DIR/app.zip" || curl -fsSL "$LATEST_URL" -o "$TMP_DIR/app.zip"; then
        echo "📦 Extracting application..."
        unzip -q -o "$TMP_DIR/app.zip" -d "$TMP_DIR"

        killall "SonyHeadphonesClient" 2>/dev/null || true
        killall "SonyBridge" 2>/dev/null || true
        killall "XM6 Hub" 2>/dev/null || true
        killall "$APP_NAME" 2>/dev/null || true
        sleep 0.5

        rm -rf "$INSTALL_PATH"
        rm -rf "/Applications/SonyBridge.app" 2>/dev/null || true
        rm -rf "/Applications/XM6 Hub.app" 2>/dev/null || true
        rm -rf "/Applications/SonyHeadphonesClient.app" 2>/dev/null || true
        if [ -d "$TMP_DIR/$APP_NAME.app" ]; then
            cp -R "$TMP_DIR/$APP_NAME.app" "/Applications/"
        elif [ -d "$TMP_DIR/SonyBridge.app" ]; then
            cp -R "$TMP_DIR/SonyBridge.app" "$INSTALL_PATH"
        elif [ -d "$TMP_DIR/XM6 Hub.app" ]; then
            cp -R "$TMP_DIR/XM6 Hub.app" "$INSTALL_PATH"
        fi
        xattr -cr "$INSTALL_PATH"
        rm -rf "$TMP_DIR"

        echo "✅ $APP_NAME successfully installed to /Applications!"
        echo "✨ Launching $APP_NAME..."
        open "$INSTALL_PATH"
        exit 0
    fi
    rm -rf "$TMP_DIR"
fi

# Fallback if no release zip exists yet: clone shallow and build
if command -v git >/dev/null 2>&1 && command -v xcodebuild >/dev/null 2>&1; then
    echo "📦 No pre-built release zip found. Building from source via git..."
    TMP_SRC=$(mktemp -d)
    git clone --depth 1 "https://github.com/$REPO.git" "$TMP_SRC"
    cd "$TMP_SRC"
    ./install.sh
    rm -rf "$TMP_SRC"
    exit 0
fi

echo "❌ Error: Could not find pre-built release binary and Xcode Command Line Tools are not installed."
echo "👉 Install Command Line Tools with 'xcode-select --install' and re-run this script."
exit 1
