#!/usr/bin/env bash
# Build, run, and package GDMENUCardManager's Avalonia UI for macOS.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ="$ROOT_DIR/src/GDMENUCardManager.AvaloniaUI/GDMENUCardManager.AvaloniaUI.csproj"
PROJ_DIR="$ROOT_DIR/src/GDMENUCardManager.AvaloniaUI"
DIST_DIR="$ROOT_DIR/dist"
APP_NAME="GDMENUCardManager"
BUNDLE_ID="com.sonik.gdmenucardmanager"

case "$(uname -m)" in
  arm64) RID="osx-arm64" ;;
  x86_64) RID="osx-x64" ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

version() {
  grep -E '\bVersion\s*=' "$ROOT_DIR/src/GDMENUCardManager.Core/Constants.cs" \
    | grep -oE '"[^"]+"' | tr -d '"' | sed 's/^v//'
}

cmd_build() {
  dotnet build "$PROJ" -c Release
}

cmd_run() {
  dotnet run --project "$PROJ" -c Release
}

cmd_bundle() {
  local app_version publish_dir app_bundle iconset icon_src icon_png icns_path

  app_version="$(version)"
  publish_dir="$PROJ_DIR/bin/Release/net8.0/$RID/publish"
  app_bundle="$DIST_DIR/$APP_NAME.app"

  echo "==> Publishing self-contained build for $RID"
  dotnet publish "$PROJ" -c Release -r "$RID" --self-contained true \
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true

  echo "==> Assembling $app_bundle"
  rm -rf "$app_bundle"
  mkdir -p "$app_bundle/Contents/MacOS" "$app_bundle/Contents/Resources"

  cp -R "$publish_dir/." "$app_bundle/Contents/MacOS/"
  chmod +x "$app_bundle/Contents/MacOS/$APP_NAME"

  echo "==> Generating app icon"
  icon_src="$PROJ_DIR/Assets/GDMENUCardManager.ico"
  work_dir="$(mktemp -d -t gdmenu_bundle)"
  icon_png="$work_dir/icon.png"
  iconset="$work_dir/icon.iconset"
  icns_path="$app_bundle/Contents/Resources/$APP_NAME.icns"
  mkdir -p "$iconset"

  sips -s format png "$icon_src" --out "$icon_png" >/dev/null

  for size in 16 32 128 256 512; do
    sips -z "$size" "$size" "$icon_png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z "$double" "$double" "$icon_png" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
  done

  iconutil -c icns "$iconset" -o "$icns_path"
  rm -rf "$work_dir"

  echo "==> Writing Info.plist"
  cat > "$app_bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>GD Menu Card Manager</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleVersion</key>
    <string>$app_version</string>
    <key>CFBundleShortVersionString</key>
    <string>$app_version</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>$APP_NAME.icns</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>GDMENUCardManager</string>
</dict>
</plist>
PLIST

  echo "==> Ad-hoc code signing (local use only)"
  codesign --force --deep --sign - "$app_bundle"

  echo "==> Done: $app_bundle"
}

cmd_clean() {
  rm -rf "$DIST_DIR"
  find "$ROOT_DIR/src" -type d -name bin -exec rm -rf {} + 2>/dev/null || true
  find "$ROOT_DIR/src" -type d -name obj -exec rm -rf {} + 2>/dev/null || true
}

usage() {
  cat <<EOF
Usage: $0 <command>

Commands:
  build    Build the macOS/Avalonia UI in Release configuration
  run      Build and run the macOS/Avalonia UI
  bundle   Publish a self-contained build and package it as dist/$APP_NAME.app
  clean    Remove build output (bin/, obj/, dist/)
EOF
}

case "${1:-}" in
  build) cmd_build ;;
  run) cmd_run ;;
  bundle) cmd_bundle ;;
  clean) cmd_clean ;;
  *) usage; exit 1 ;;
esac
