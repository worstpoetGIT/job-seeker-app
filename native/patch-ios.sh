#!/usr/bin/env bash
# Run on the macOS build machine after `npx cap add ios`. Makes the iPhone app full screen and black.
set -euo pipefail
APP=ios/App/App
# SwiftUI shell: append our view controller + SwiftUI App to AppDelegate.swift (already in the Xcode target; a new file would not be compiled)
grep -v "^import" native/MainViewController.swift >> "$APP/AppDelegate.swift"
# SwiftUI @main replaces UIKit's @UIApplicationMain (AppDelegate stays, attached through UIApplicationDelegateAdaptor)
sed -i '' 's/^@UIApplicationMain//' "$APP/AppDelegate.swift"
{ echo "import SwiftUI"; cat "$APP/AppDelegate.swift"; } > "$APP/AppDelegate.tmp" && mv "$APP/AppDelegate.tmp" "$APP/AppDelegate.swift"
grep -q "struct JobSeekerApp" "$APP/AppDelegate.swift" || { echo "SwiftUI shell append FAILED"; exit 1; }
grep -q "UIApplicationMain" "$APP/AppDelegate.swift" && { echo "UIApplicationMain still present"; exit 1; }
# No storyboard entry point any more
/usr/libexec/PlistBuddy -c "Delete :UIMainStoryboardFile" "$APP/Info.plist" 2>/dev/null || true
# Hide the status bar from launch, and ask for dark launch background
/usr/libexec/PlistBuddy -c "Add :UIStatusBarHidden bool true" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :UIStatusBarHidden true" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Add :UIViewControllerBasedStatusBarAppearance bool true" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :UIViewControllerBasedStatusBarAppearance true" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Add :UIUserInterfaceStyle string Dark" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Set :UIUserInterfaceStyle Dark" "$APP/Info.plist"
# Portrait only on iPhone and iPad: the app never rotates
/usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations" "$APP/Info.plist" 2>/dev/null
/usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations array" -c "Add :UISupportedInterfaceOrientations:0 string UIInterfaceOrientationPortrait" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations~ipad" "$APP/Info.plist" 2>/dev/null
/usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations~ipad array" -c "Add :UISupportedInterfaceOrientations~ipad:0 string UIInterfaceOrientationPortrait" "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName jobSeeker" "$APP/Info.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string jobSeeker" "$APP/Info.plist"
# App icon (single 1024 px image, no transparency)
ICONSET="$APP/Assets.xcassets/AppIcon.appiconset"
cp native/AppIcon-1024.png "$ICONSET/AppIcon-512@2x.png"
ls "$ICONSET"
