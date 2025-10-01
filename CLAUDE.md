# Bezorger - Package Tracking App

## Overview
Bezorger is a Flutter application for tracking incoming packages. It displays packages in a color-coded list sorted by delivery date, with support for an Android home screen widget.

**Package:** org.jeffreyd.bezorger
**Platform:** Android only (iOS explicitly excluded)

## Features

### Main App
- **Package List Screen**: Scrollable list of packages with color-coded cards by shipping company
- **Add/Edit Package Screen**: Form for adding and editing packages
- **Package Cards Display**:
  - Package label
  - Date added
  - Days until delivery in a colored box (green < 2 days, blue 2-5 days, red > 5 days)
  - Delete button
- **Sorting**: Packages sorted by days until delivery (ascending - soonest first)
- **Gestures**:
  - Tap: Edit package
  - Long press: Show menu with Edit and "View in Browser" (if tracking URL available)

### Android Home Screen Widget
- Scrollable list showing all packages
- Color-coded cards matching app design
- Clickable cards that open tracking URLs in browser
- Days until delivery displayed in colored box matching app

### Shipping Companies
Supports auto-detection and manual selection:
- UPS
- FedEx
- USPS
- DHL
- Amazon
- OnTrac
- Other

## Color Scheme

### Background Colors
- **UPS**: #351C15 (dark brown) - white text
- **FedEx**: #FF6600 (orange) - white text
- **USPS**: #004B87 (blue) - white text
- **DHL**: #D40511 (red) - white text
- **Amazon**: #FEBD69 (yellow) - black text
- **OnTrac**: #D22730 (red) - white text
- **Other**: #000000 (black) - white text

### Days Until Delivery Color Logic
Number displayed in a box with background (white if card text is black, black otherwise):
- **< 2 days**: Green (#4CAF50 / Colors.green)
- **2-5 days**: Blue (#2196F3 / Colors.blue)
- **> 5 days**: Red (#F44336 / Colors.red)

## Database

SQLite database with migration support:

**Version 1** (initial):
```sql
CREATE TABLE packages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  label TEXT NOT NULL,
  shippingCompany TEXT NOT NULL,
  dateAdded TEXT NOT NULL,
  expectedDaysUntilDelivery INTEGER NOT NULL
)
```

**Version 2** (current):
- Added `trackingNumber TEXT NOT NULL` field

## Key Implementation Details

### Tracking Number Auto-Detection
Located in `lib/utils/tracking_number_detector.dart`, uses regex patterns to detect:
- UPS: 1Z followed by 16 alphanumeric
- FedEx: 12 or 15 digits, or 20 digits
- USPS: 20-22 digits, or 13 digits starting with E/C and ending with US
- DHL: 10-11 digits
- Amazon: Starts with TBA
- OnTrac: Starts with C followed by 14 digits

Auto-detection only applies until user manually selects a shipping company from dropdown.

### Tracking URL Builder
Located in `lib/utils/tracking_url_builder.dart`:
- UPS: `https://www.ups.com/track?tracknum={number}`
- FedEx: `https://www.fedex.com/fedextrack/?tracknumbers={number}`
- USPS: `https://tools.usps.com/go/TrackConfirmAction?tLabels={number}`
- DHL: `https://www.dhl.com/en/express/tracking.html?AWB={number}`
- Amazon: `https://track.amazon.com/tracking/{number}`
- OnTrac: `https://www.ontrac.com/tracking/?number={number}`

### Android Widget Implementation

**Key Files:**
- `android/app/src/main/kotlin/org/jeffreyd/bezorger/BezorgerWidgetProvider.kt` - Widget provider
- `android/app/src/main/kotlin/org/jeffreyd/bezorger/BezorgerWidgetService.kt` - RemoteViewsService for list data
- `android/app/src/main/res/layout/bezorger_widget.xml` - Widget layout
- `android/app/src/main/res/layout/bezorger_widget_list_item.xml` - List item layout
- `lib/services/widget_service.dart` - Flutter service to update widget data

**Widget Click Handling:**
Uses PendingIntent template pattern to handle clicks on Android 14+:
- Template intent with FLAG_MUTABLE and FLAG_ALLOW_UNSAFE_IMPLICIT_INTENT set on ListView
- Fill-in intents set per item to override with actual tracking URLs
- This avoids crashes from FLAG_MUTABLE with implicit intent restrictions

**Data Flow:**
1. Flutter app saves package data to SharedPreferences via `home_widget` package
2. Data includes: label, days, background color, text color, tracking URL
3. Widget service loads data and creates RemoteViews for each package
4. Colors and formatting applied in RemoteViewsFactory

### App Icon
- Source: `bezorger-icon-fixed.svg`
- Generated using ImageMagick with transparent background, scaled to fill icon space
- Command: `magick bezorger-icon-fixed.svg -background none -resize 1400x1400 -gravity center -extent 1024x1024 assets/icon.png`

## Project Structure

```
lib/
├── models/
│   └── package.dart              # Package data model
├── database/
│   └── database_helper.dart      # SQLite database operations
├── screens/
│   ├── package_list_screen.dart  # Main screen with package list
│   └── add_edit_package_screen.dart  # Add/edit form
├── services/
│   └── widget_service.dart       # Widget update service
├── utils/
│   ├── shipping_company_colors.dart    # Color scheme
│   ├── tracking_number_detector.dart   # Auto-detection logic
│   └── tracking_url_builder.dart       # Tracking URL generation
└── main.dart

android/app/src/main/
├── kotlin/org/jeffreyd/bezorger/
│   ├── MainActivity.kt
│   ├── BezorgerWidgetProvider.kt
│   └── BezorgerWidgetService.kt
├── res/
│   ├── layout/
│   │   ├── bezorger_widget.xml
│   │   └── bezorger_widget_list_item.xml
│   ├── drawable/
│   │   ├── widget_background.xml
│   │   ├── package_card_background.xml
│   │   └── days_box_background.xml
│   └── xml/
│       └── bezorger_widget_info.xml
└── AndroidManifest.xml
```

## Dependencies

Key packages in `pubspec.yaml`:
- `sqflite` - SQLite database
- `path` - Path manipulation
- `url_launcher` - Open URLs in browser
- `home_widget` - Android/iOS widget communication
- `flutter_launcher_icons` - App icon generation

## Known Issues & Solutions

### Android 14+ Widget Click Issue
**Problem**: Android 14+ requires FLAG_IMMUTABLE for implicit intents, but ListView widgets need FLAG_MUTABLE with template pattern.

**Solution**: Use FLAG_MUTABLE with FLAG_ALLOW_UNSAFE_IMPLICIT_INTENT to explicitly allow implicit intents. The template intent has ACTION_VIEW which makes it sufficiently explicit for Android's security requirements.

## Future Considerations

- No automatic package tracking (intentionally manual-only)
- iOS support explicitly not planned
- Could add notification support for delivery reminders
- Could add ability to mark packages as delivered/archive them
