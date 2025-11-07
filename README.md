# WineEnthusiast iOS App

WineEnthusiast is a personal take on the CellarTracker experience built entirely with SwiftUI. It helps you manage an at-home wine cellar, capture tasting impressions, and surface insights about what to open next.

## Features

- **Inventory tracking** – Add wines with producer, varietal, purchase details, and cellar locations.
- **Smart filtering** – Search across your collection and filter by custom tags.
- **Detailed records** – Maintain personal notes, drinking windows, and bottle quantities.
- **Tasting journal** – Log tasting notes with structured prompts covering appearance, aroma, palate, finish, mood, and pairings.
- **Cellar analytics** – Review ready-to-drink counts, total investment, and regional distribution charts.
- **Personal preferences** – Configure simple settings and placeholders for future notifications or data export.

## Project structure

The project is organised as a Swift Package for portability. Open the folder in Xcode 15 or later and create an iOS app target that depends on the `WineEnthusiastApp` library, or embed the `Sources/WineEnthusiastApp` files in a new SwiftUI app project.

```
WineEnthusiast/
├── Package.swift
├── README.md
├── Sources/
│   └── WineEnthusiastApp/
│       ├── Data/
│       ├── Models/
│       ├── Resources/
│       ├── Utilities/
│       ├── Views/
│       └── WineEnthusiastApp.swift
└── Tests/
    └── WineEnthusiastAppTests/
```

## Getting started

1. Open the project in Xcode and create an iOS App target that references the `WineEnthusiastApp` product.
2. Run the target on iOS 17 or newer.
3. The app loads with sample data; add or edit wines via the “+” button on the Cellar tab.
4. Use the Summary tab for insights and the Settings tab to tweak preferences.

Unit tests cover encoding/decoding for the wine model and can be executed with `swift test`.
