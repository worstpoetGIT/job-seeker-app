#!/usr/bin/env bash
# Run on the macOS build machine after `npx cap add ios`. Makes the iPhone app full screen and black.
set -euo pipefail
APP=ios/App/App
# Append to AppDelegate.swift (already part of the Xcode target; a new file would not be compiled)
grep -v "^import" native/MainViewController.swift >> "$APP/AppDelegate.swift"
grep -q "class MainViewController" "$APP/AppDelegate.swift" || { echo "class append FAILED"; exit 1; }
# Use our view controller instead of Capacitor's default one
sed -i '' 's/customClass="CAPBridgeViewController" customModule="Capacitor"/customClass="MainViewController" customModule="App"/' "$APP/Base.lproj/Main.storyboard"
# Hide the status bar from launch, and ask for dark launch background
/usr/libexec/PlistBuddy -c "Add :UIStatusBarHidden bool true" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :UIStatusBarHidden true" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Add :UIViewControllerBasedStatusBarAppearance bool true" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :UIViewControllerBasedStatusBarAppearance true" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Add :UIUserInterfaceStyle string Dark" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :UIUserInterfaceStyle Dark" "$APP/Info.plist"
grep -q MainViewController "$APP/Base.lproj/Main.storyboard" && echo "storyboard patched" || { echo "storyboard patch FAILED"; exit 1; }
# Portrait only on iPhone and iPad: the app never rotates
/usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations" "$APP/Info.plist" 2>/dev/null
/usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations array" -c "Add :UISupportedInterfaceOrientations:0 string UIInterfaceOrientationPortrait" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations~ipad" "$APP/Info.plist" 2>/dev/null
/usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations~ipad array" -c "Add :UISupportedInterfaceOrientations~ipad:0 string UIInterfaceOrientationPortrait" "$APP/Info.plist"
# App icon (single 1024 px image, no transparency)
ICONSET="$APP/Assets.xcassets/AppIcon.appiconset"
cp native/AppIcon-1024.png "$ICONSET/AppIcon-512@2x.png"
ls "$ICONSET"
