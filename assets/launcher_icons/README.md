# Launcher Icons

This folder contains the app launcher icons that will be used to generate platform-specific app icons for Android, iOS, Web, Windows, and macOS.

## Required Images:

### Main Icon:
- `icon.png` - Main app icon (1024x1024 pixels, PNG format)
  - This will be used for iOS, Web, Windows, and macOS
  - Should be a square image with your app logo/icon
  - No padding or background - just the icon itself

### Android Adaptive Icons:
- `background.png` - Background layer for Android adaptive icons (1024x1024 pixels)
  - Solid color background or simple pattern
  - Should work well with your foreground icon
  
- `foreground.png` - Foreground layer for Android adaptive icons (1024x1024 pixels)
  - Your main app icon/logo
  - Should be centered and fit within the safe area (660x660 pixels from center)
  - Transparent background

## After Adding Images:
1. Place your images in this folder with the exact names above
2. Update the colors in pubspec.yaml if needed:
   - `background_color` and `theme_color` for web
   - `color` in flutter_native_splash section
3. Run the following command to generate all platform icons:
   ```bash
   dart run flutter_launcher_icons:main
   ```

## Design Guidelines:
- Use simple, recognizable designs that work at small sizes
- Ensure good contrast and visibility
- Avoid text in icons (it becomes unreadable at small sizes)
- Test on both light and dark device themes