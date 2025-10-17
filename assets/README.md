# Assets Folder

This folder contains static assets used in the Metro Mind application.

## Structure

```
assets/
├── images/          # App images and icons
│   └── google_logo.png
├── fonts/           # Custom fonts (if any)
└── README.md        # This file
```

## Current Assets

### Images
- **google_logo.png** - Google logo for authentication screens

## Adding New Assets

### Images
1. Place image files in `assets/images/`
2. Update `pubspec.yaml` to include the asset:
   ```yaml
   flutter:
     assets:
       - assets/images/your_image.png
   ```

### Fonts
1. Place font files in `assets/fonts/`
2. Update `pubspec.yaml`:
   ```yaml
   flutter:
     fonts:
       - family: YourFont
         fonts:
           - asset: assets/fonts/YourFont-Regular.ttf
           - asset: assets/fonts/YourFont-Bold.ttf
             weight: 700
   ```

## Best Practices

1. **Image Formats:**
   - Use PNG for images with transparency
   - Use JPG for photos
   - Use SVG for scalable graphics (requires flutter_svg package)

2. **Image Sizes:**
   - Provide multiple resolutions (1x, 2x, 3x) for better quality
   - Optimize images before adding (use tools like TinyPNG)

3. **Naming Convention:**
   - Use lowercase with underscores: `my_image.png`
   - Be descriptive: `profile_placeholder.png` not `img1.png`

4. **Organization:**
   - Group related assets in subfolders
   - Keep assets folder clean and organized
   - Remove unused assets

## Notes

- Assets are bundled with the app, so keep file sizes reasonable
- Large files increase app download size
- Consider using remote images for content that changes frequently
